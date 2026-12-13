import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import { baseCommandSchema, nonNegativePoishaSchema } from '../types/domain';
import { requireActiveMember, requireAuthUid, requireSuperAdmin } from '../utils/auth';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

export const provisionMemberSchema = baseCommandSchema.extend({
  email: z.string().email(),
  password: z.string().min(6),
  displayName: z.string().min(2),
  phone: z.string().optional().default(''),
  memberCode: z.string().trim().optional().default(''),
  securityDepositPoisha: nonNegativePoishaSchema.optional().default(0),
  defaultSeatRentPoisha: nonNegativePoishaSchema.optional().default(0),
  foodMinimumPoisha: nonNegativePoishaSchema.optional().default(0),
  mealAdvancePoisha: z.number().int().optional().default(0),
  isResident: z.boolean().default(true),
  isMealEligible: z.boolean().default(true),
  isBillEligible: z.boolean().default(true),
  isManager: z.boolean().default(false),
  isTreasurer: z.boolean().default(false),
  isAuditor: z.boolean().default(false),
  isCookView: z.boolean().default(false),
});

export const updatePermissionsSchema = baseCommandSchema.extend({
  targetUid: z.string().min(1),
  memberCode: z.string().trim().optional(),
  securityDepositPoisha: nonNegativePoishaSchema.optional(),
  defaultSeatRentPoisha: nonNegativePoishaSchema.optional(),
  foodMinimumPoisha: nonNegativePoishaSchema.optional(),
  mealAdvancePoisha: z.number().int().optional(),
  exitStatus: z.enum(['active', 'exited']).optional(),
  isActive: z.boolean(),
  isResident: z.boolean(),
  isMealEligible: z.boolean(),
  isBillEligible: z.boolean(),
  isManager: z.boolean(),
  isTreasurer: z.boolean(),
  isAuditor: z.boolean(),
  isCookView: z.boolean(),
  reason: z.string().min(3),
});

export const createMessSchema = baseCommandSchema.extend({
  messName: z.string().min(2),
  initialCycleId: z.string().min(4),
  cycleLabel: z.string().min(2),
  startDateIso: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).or(z.literal('')).optional().default(''),
  endDateIso: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).or(z.literal('')).optional().default(''),
  carryOverBazarPoisha: z.number().int().optional().default(0),
});

export const createPolicySchema = baseCommandSchema.extend({
  effectiveFromIso: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  breakfastWeightUnits: z.number().int().positive(),
  lunchWeightUnits: z.number().int().positive(),
  dinnerWeightUnits: z.number().int().positive(),
  guestMode: z.enum(['equal', 'fixed', 'surcharge']),
  refundDeadlineDay: z.number().int().min(1).max(28),
});

const ackAlertSchema = baseCommandSchema.extend({
  alertId: z.string().min(1),
  note: z.string().optional().default(''),
});

export const provisionMemberAccount = onCall(async (request) => {
  const actorUid = await requireSuperAdmin(request, db());
  const parsed = provisionMemberSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  const email = data.email.trim().toLowerCase();
  let targetUser: admin.auth.UserRecord;
  try {
    targetUser = await admin.auth().getUserByEmail(email);
  } catch {
    targetUser = await admin.auth().createUser({
      email,
      password: data.password,
      displayName: data.displayName.trim(),
    });
  }

  return runIdempotent(db(), data.messId, 'provisionMemberAccount', actorUid, data.idempotencyKey, data, async (tx) => {
    const mvRef = db().doc(`messes/${data.messId}/memberViews/${targetUser.uid}`);
    const [messSnap, mvSnap] = await Promise.all([
      tx.get(db().doc(`messes/${data.messId}`)),
      tx.get(mvRef),
    ]);
    const activeCycleId = messSnap.exists ? (messSnap.data()?.activeCycleId as string) ?? '2026-12' : '2026-12';
    const nowIso = new Date().toISOString();

    tx.set(
      db().doc(`users/${targetUser.uid}`),
      {
        uid: targetUser.uid,
        email,
        displayName: data.displayName.trim(),
        phone: data.phone.trim(),
        updatedAtUtc: nowIso,
      },
      { merge: true },
    );

    tx.set(db().doc(`messes/${data.messId}/memberships/${targetUser.uid}`), {
      uid: targetUser.uid,
      messId: data.messId,
      displayName: data.displayName.trim(),
      email,
      phone: data.phone.trim(),
      memberCode: data.memberCode.trim(),
      securityDepositPoisha: data.securityDepositPoisha,
      defaultSeatRentPoisha: data.defaultSeatRentPoisha,
      foodMinimumPoisha: data.foodMinimumPoisha,
      mealAdvancePoisha: data.mealAdvancePoisha,
      exitStatus: 'active',
      isActive: true,
      isResident: data.isResident,
      isMealEligible: data.isMealEligible,
      isBillEligible: data.isBillEligible,
      isManager: data.isManager,
      isTreasurer: data.isTreasurer,
      isAuditor: data.isAuditor,
      isCookView: data.isCookView,
      provisionedBy: actorUid,
      createdAtUtc: nowIso,
    });

    if (!mvSnap.exists) {
      tx.set(mvRef, {
        messId: data.messId,
        cycleId: activeCycleId,
        cycleStatus: 'open',
        postedMealBalancePoisha: 0,
        estimatedMealLiabilityPoisha: 0,
        estimatedAvailableMealPoisha: 0,
        suggestedTopUpPoisha: 0,
        housingDuePoisha: 0,
        provisionalMealRatePoisha: 0,
      });
    }

    const auditRef = db().collection(`messes/${data.messId}/auditEvents`).doc();
    tx.set(auditRef, {
      actorUid,
      action: 'PROVISION_MEMBER_ACCOUNT',
      entity: `memberships/${targetUser.uid}`,
      reason: 'Super Admin account provisioning',
      createdAtUtc: nowIso,
    });

    return { uid: targetUser.uid, email, messId: data.messId };
  });
});

export const updateMembershipPermissions = onCall(async (request) => {
  const actorUid = await requireSuperAdmin(request, db());
  const parsed = updatePermissionsSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'updateMembershipPermissions', actorUid, data.idempotencyKey, data, async (tx) => {
    const memberRef = db().doc(`messes/${data.messId}/memberships/${data.targetUid}`);
    const snap = await tx.get(memberRef);
    if (!snap.exists) throw new HttpsError('not-found', 'Membership not found.');
    const before = snap.data()!;
    const nowIso = new Date().toISOString();

    const updatedFields: Record<string, unknown> = {
      isActive: data.isActive,
      isResident: data.isResident,
      isMealEligible: data.isMealEligible,
      isBillEligible: data.isBillEligible,
      isManager: data.isManager,
      isTreasurer: data.isTreasurer,
      isAuditor: data.isAuditor,
      isCookView: data.isCookView,
      updatedAtUtc: nowIso,
    };
    if (data.memberCode !== undefined) updatedFields.memberCode = data.memberCode;
    if (data.securityDepositPoisha !== undefined) updatedFields.securityDepositPoisha = data.securityDepositPoisha;
    if (data.defaultSeatRentPoisha !== undefined) updatedFields.defaultSeatRentPoisha = data.defaultSeatRentPoisha;
    if (data.foodMinimumPoisha !== undefined) updatedFields.foodMinimumPoisha = data.foodMinimumPoisha;
    if (data.mealAdvancePoisha !== undefined) updatedFields.mealAdvancePoisha = data.mealAdvancePoisha;
    if (data.exitStatus !== undefined) updatedFields.exitStatus = data.exitStatus;

    tx.set(memberRef, updatedFields, { merge: true });
    const auditRef = db().collection(`messes/${data.messId}/auditEvents`).doc();
    tx.set(auditRef, {
      actorUid,
      action: 'UPDATE_MEMBERSHIP_PERMISSIONS',
      entity: `memberships/${data.targetUid}`,
      before,
      after: updatedFields,
      reason: data.reason,
      createdAtUtc: nowIso,
    });
    return { targetUid: data.targetUid, updated: true };
  });
});

export const createMessAndCycle = onCall(async (request) => {
  const actorUid = await requireSuperAdmin(request, db());
  const parsed = createMessSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'createMessAndCycle', actorUid, data.idempotencyKey, data, async (tx) => {
    const nowIso = new Date().toISOString();
    tx.set(db().doc(`messes/${data.messId}`), {
      id: data.messId,
      name: data.messName.trim(),
      currency: 'BDT',
      timeZone: 'Asia/Dhaka',
      activeCycleId: data.initialCycleId,
      createdAtUtc: nowIso,
    });
    tx.set(db().doc(`messes/${data.messId}/billingCycles/${data.initialCycleId}`), {
      id: data.initialCycleId,
      messId: data.messId,
      status: 'open',
      label: data.cycleLabel.trim(),
      startDateIso: data.startDateIso,
      endDateIso: data.endDateIso,
      carryOverBazarPoisha: data.carryOverBazarPoisha,
      openedAtUtc: nowIso,
    });
    tx.set(db().doc(`messes/${data.messId}/billingCycles/${data.initialCycleId}/financialSummary/current`), {
      messId: data.messId,
      cycleId: data.initialCycleId,
      cycleStatus: 'open',
      approvedBazarExpensePoisha: 0,
      netCashCollectionPoisha: 0,
      personalBazarCreditsPoisha: 0,
      collectionGapPoisha: 0,
      reconciliationDiscrepancyPoisha: 0,
      outstandingAdvancesPoisha: 0,
      pendingSubmissionsCount: 0,
      monthlyTargetPoisha: 0,
    });
    return { messId: data.messId, cycleId: data.initialCycleId };
  });
});

export const createPolicyVersion = onCall(async (request) => {
  const actorUid = await requireSuperAdmin(request, db());
  const parsed = createPolicySchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'createPolicyVersion', actorUid, data.idempotencyKey, data, async (tx) => {
    const nowIso = new Date().toISOString();
    const policyRef = db().collection(`messes/${data.messId}/policyVersions`).doc();
    tx.set(policyRef, {
      id: policyRef.id,
      messId: data.messId,
      effectiveFromIso: data.effectiveFromIso,
      breakfastWeightUnits: data.breakfastWeightUnits,
      lunchWeightUnits: data.lunchWeightUnits,
      dinnerWeightUnits: data.dinnerWeightUnits,
      guestMode: data.guestMode,
      refundDeadlineDay: data.refundDeadlineDay,
      createdBy: actorUid,
      createdAtUtc: nowIso,
    });
    const auditRef = db().collection(`messes/${data.messId}/auditEvents`).doc();
    tx.set(auditRef, {
      actorUid,
      action: 'CREATE_POLICY_VERSION',
      entity: `policyVersions/${policyRef.id}`,
      reason: `Effective ${data.effectiveFromIso}`,
      createdAtUtc: nowIso,
    });
    return { policyId: policyRef.id };
  });
});

export const acknowledgeFinancialAlert = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = ackAlertSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  const isSuper =
    request.auth?.token?.superAdmin === true ||
    (await db().doc(`platformAdmins/${actorUid}`).get()).data()?.isSuperAdmin === true;

  return runIdempotent(db(), data.messId, 'acknowledgeFinancialAlert', actorUid, data.idempotencyKey, data, async (tx) => {
    if (!isSuper) {
      const member = await requireActiveMember(tx, db(), data.messId, actorUid);
      if (!member.isManager && !member.isAuditor) {
        throw new HttpsError('permission-denied', 'Manager, Auditor, or Super Admin required.');
      }
    }
    const alertRef = db().doc(`messes/${data.messId}/financialAlerts/${data.alertId}`);
    const alertSnap = await tx.get(alertRef);
    if (!alertSnap.exists) throw new HttpsError('not-found', 'Alert not found.');

    const nowIso = new Date().toISOString();
    tx.set(
      alertRef,
      {
        isAcknowledged: true,
        acknowledgedBy: actorUid,
        acknowledgedAtUtc: nowIso,
        acknowledgeNote: data.note,
      },
      { merge: true },
    );
    return { alertId: data.alertId, isAcknowledged: true };
  });
});
