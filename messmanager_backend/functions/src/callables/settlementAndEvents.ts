import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import {
  CycleSettlementMatrixResult,
  computeCycleSettlementMatrix,
  computeMemberExitSettlement,
  SettlementBillAllocInput,
  SettlementMealOrderInput,
  SettlementMemberInput,
  SettlementSharedBazarInput,
  SettlementSubmissionInput,
  ExitSettlementInput,
  SpecialEventItemInput,
} from '../services/settlementMatrixEngine';
import { baseCommandSchema, nonNegativePoishaSchema, positivePoishaSchema } from '../types/domain';
import { requireActiveMember, requireAuthUid, requireManager, requireSuperAdmin } from '../utils/auth';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

const getMatrixSchema = z.object({
  messId: z.string().min(1),
  cycleId: z.string().optional(),
});

const exitSettlementSchema = baseCommandSchema.extend({
  targetUid: z.string().optional().default(''),
  displayName: z.string().min(2),
  securityDepositPoisha: nonNegativePoishaSchema,
  returnableDepositPoisha: nonNegativePoishaSchema,
  dueAuntBillPoisha: nonNegativePoishaSchema.optional().default(0),
  foodDuePoisha: nonNegativePoishaSchema.optional().default(0),
  othersDuePoisha: nonNegativePoishaSchema.optional().default(0),
  paidPoisha: nonNegativePoishaSchema.optional().default(0),
  notes: z.string().optional().default(''),
});

const createEventSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  title: z.string().min(2),
  eventDateIso: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  notes: z.string().optional().default(''),
});

const recordEventEntrySchema = baseCommandSchema.extend({
  eventId: z.string().min(1),
  entryType: z.enum(['contribution', 'expense']),
  memberName: z.string().optional().default(''),
  memberUid: z.string().optional().default(''),
  itemName: z.string().optional().default(''),
  buyerName: z.string().optional().default(''),
  amountPoisha: positivePoishaSchema,
  note: z.string().optional().default(''),
});

async function verifyMemberOrSuperAdmin(
  uid: string,
  messId: string,
  request: { auth?: { token?: Record<string, unknown> } },
): Promise<void> {
  if (request.auth?.token?.superAdmin === true) return;
  const adminSnap = await db().doc(`platformAdmins/${uid}`).get();
  if (adminSnap.exists && adminSnap.data()?.isSuperAdmin === true && adminSnap.data()?.isActive === true) {
    return;
  }
  const memberSnap = await db().doc(`messes/${messId}/memberships/${uid}`).get();
  if (!memberSnap.exists || memberSnap.data()?.isActive !== true) {
    throw new HttpsError('permission-denied', 'Active mess membership or Super Admin required.');
  }
}

async function verifyManagerOrSuperAdmin(
  tx: admin.firestore.Transaction,
  uid: string,
  messId: string,
  request: { auth?: { token?: Record<string, unknown> } },
): Promise<void> {
  if (request.auth?.token?.superAdmin === true) return;
  const adminSnap = await tx.get(db().doc(`platformAdmins/${uid}`));
  if (adminSnap.exists && adminSnap.data()?.isSuperAdmin === true && adminSnap.data()?.isActive === true) {
    return;
  }
  await requireManager(tx, db(), messId, uid);
}

export async function buildAndPersistCycleMatrix(
  messId: string,
  requestedCycleId?: string,
): Promise<CycleSettlementMatrixResult> {
  const messSnap = await db().doc(`messes/${messId}`).get();
  if (!messSnap.exists) {
    throw new HttpsError('not-found', `Mess ${messId} not found.`);
  }
  const cycleId = requestedCycleId?.trim() || (messSnap.data()?.activeCycleId as string) || '2026-12';

  const [cycleSnap, membersSnap, mealsSnap, subsSnap, bazarSnap, billsSnap, exitsSnap, eventsSnap] =
    await Promise.all([
      db().doc(`messes/${messId}/billingCycles/${cycleId}`).get(),
      db().collection(`messes/${messId}/memberships`).get(),
      db().collection(`messes/${messId}/billingCycles/${cycleId}/mealOrders`).get(),
      db().collection(`messes/${messId}/billingCycles/${cycleId}/submissions`).get(),
      db().collection(`messes/${messId}/sharedBazarViews`).get(),
      db().collection(`messes/${messId}/billingCycles/${cycleId}/billAllocations`).get(),
      db().collection(`messes/${messId}/memberExits`).get(),
      db().collection(`messes/${messId}/specialEvents`).get(),
    ]);

  const cycleData = cycleSnap.data() ?? {};
  const matrix = computeCycleSettlementMatrix({
    messId,
    cycleId,
    cycleLabel: (cycleData.label as string) ?? cycleId,
    startDateIso: (cycleData.startDateIso as string) ?? '',
    endDateIso: (cycleData.endDateIso as string) ?? '',
    carryOverBazarPoisha: (cycleData.carryOverBazarPoisha as number) ?? 0,
    members: membersSnap.docs.map((d) => ({ uid: d.id, ...(d.data() as Omit<SettlementMemberInput, 'uid'>) })),
    mealOrders: mealsSnap.docs.map((d) => d.data() as SettlementMealOrderInput),
    submissions: subsSnap.docs.map((d) => d.data() as SettlementSubmissionInput),
    sharedBazars: bazarSnap.docs.map((d) => ({ id: d.id, ...(d.data() as Omit<SettlementSharedBazarInput, 'id'>) })),
    billAllocations: billsSnap.docs.map((d) => d.data() as SettlementBillAllocInput),
    memberExits: exitsSnap.docs.map((d) => ({ id: d.id, ...(d.data() as Omit<ExitSettlementInput, 'id'>) })),
    specialEvents: eventsSnap.docs.map((d) => ({ id: d.id, ...(d.data() as Omit<SpecialEventItemInput, 'id'>) })),
  });

  await db().doc(`messes/${messId}/billingCycles/${cycleId}/settlementMatrix/current`).set(matrix);
  return matrix;
}

export const getCycleSettlementMatrix = onCall(async (request) => {
  const uid = requireAuthUid(request);
  const parsed = getMatrixSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  await verifyMemberOrSuperAdmin(uid, parsed.data.messId, request);
  return buildAndPersistCycleMatrix(parsed.data.messId, parsed.data.cycleId);
});

export const recordMemberExitSettlement = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = exitSettlementSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(
    db(),
    data.messId,
    'recordMemberExitSettlement',
    actorUid,
    data.idempotencyKey,
    data,
    async (tx) => {
      await verifyManagerOrSuperAdmin(tx, actorUid, data.messId, request);
      const nowIso = new Date().toISOString();
      const computed = computeMemberExitSettlement({
        uid: data.targetUid,
        displayName: data.displayName.trim(),
        securityDepositPoisha: data.securityDepositPoisha,
        returnableDepositPoisha: data.returnableDepositPoisha,
        dueAuntBillPoisha: data.dueAuntBillPoisha,
        foodDuePoisha: data.foodDuePoisha,
        othersDuePoisha: data.othersDuePoisha,
        paidPoisha: data.paidPoisha,
        notes: data.notes,
        settledAtUtc: nowIso,
      });

      const exitId = data.targetUid ? `exit_${data.targetUid}` : db().collection(`messes/${data.messId}/memberExits`).doc().id;
      const exitRef = db().doc(`messes/${data.messId}/memberExits/${exitId}`);
      tx.set(exitRef, {
        id: exitId,
        messId: data.messId,
        ...computed,
        recordedBy: actorUid,
      });

      if (data.targetUid) {
        const memRef = db().doc(`messes/${data.messId}/memberships/${data.targetUid}`);
        const memSnap = await tx.get(memRef);
        if (memSnap.exists) {
          tx.set(memRef, { isActive: false, exitStatus: 'exited', memberCode: 'X', updatedAtUtc: nowIso }, { merge: true });
        }
      }

      const auditRef = db().collection(`messes/${data.messId}/auditEvents`).doc();
      tx.set(auditRef, {
        actorUid,
        action: 'RECORD_MEMBER_EXIT_SETTLEMENT',
        entity: `memberExits/${exitId}`,
        reason: data.notes || `${data.displayName} exit settlement`,
        createdAtUtc: nowIso,
      });

      return { exitId, ...computed };
    },
  );
});

export const createSpecialEvent = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = createEventSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'createSpecialEvent', actorUid, data.idempotencyKey, data, async (tx) => {
    await verifyManagerOrSuperAdmin(tx, actorUid, data.messId, request);
    const nowIso = new Date().toISOString();
    const eventRef = db().collection(`messes/${data.messId}/specialEvents`).doc();
    const payload = {
      id: eventRef.id,
      messId: data.messId,
      cycleId: data.cycleId,
      title: data.title.trim(),
      eventDateIso: data.eventDateIso,
      notes: data.notes.trim(),
      contributions: [],
      expenses: [],
      totalCollectedPoisha: 0,
      totalExpensePoisha: 0,
      remainingBalancePoisha: 0,
      status: 'open',
      createdBy: actorUid,
      createdAtUtc: nowIso,
    };
    tx.set(eventRef, payload);

    const auditRef = db().collection(`messes/${data.messId}/auditEvents`).doc();
    tx.set(auditRef, {
      actorUid,
      action: 'CREATE_SPECIAL_EVENT',
      entity: `specialEvents/${eventRef.id}`,
      reason: data.title.trim(),
      createdAtUtc: nowIso,
    });

    return { eventId: eventRef.id };
  });
});

export const recordSpecialEventEntry = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = recordEventEntrySchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  if (data.entryType === 'contribution' && data.memberName.trim().length < 2) {
    throw new HttpsError('invalid-argument', 'memberName is required for contribution.');
  }
  if (data.entryType === 'expense' && data.itemName.trim().length < 2) {
    throw new HttpsError('invalid-argument', 'itemName is required for expense.');
  }

  return runIdempotent(
    db(),
    data.messId,
    'recordSpecialEventEntry',
    actorUid,
    data.idempotencyKey,
    data,
    async (tx) => {
      await verifyManagerOrSuperAdmin(tx, actorUid, data.messId, request);
      const eventRef = db().doc(`messes/${data.messId}/specialEvents/${data.eventId}`);
      const eventSnap = await tx.get(eventRef);
      if (!eventSnap.exists) throw new HttpsError('not-found', 'Special event not found.');
      const current = eventSnap.data()!;
      const nowIso = new Date().toISOString();

      const contributions = Array.isArray(current.contributions) ? [...current.contributions] : [];
      const expenses = Array.isArray(current.expenses) ? [...current.expenses] : [];

      if (data.entryType === 'contribution') {
        contributions.push({
          memberName: data.memberName.trim(),
          memberUid: data.memberUid.trim(),
          amountPoisha: data.amountPoisha,
          note: data.note.trim(),
          recordedAtUtc: nowIso,
        });
      } else {
        expenses.push({
          itemName: data.itemName.trim(),
          amountPoisha: data.amountPoisha,
          buyerName: data.buyerName.trim(),
          note: data.note.trim(),
          recordedAtUtc: nowIso,
        });
      }

      const totalCollectedPoisha = contributions.reduce((s, c) => s + ((c.amountPoisha as number) ?? 0), 0);
      const totalExpensePoisha = expenses.reduce((s, e) => s + ((e.amountPoisha as number) ?? 0), 0);
      const remainingBalancePoisha = totalCollectedPoisha - totalExpensePoisha;

      tx.set(
        eventRef,
        {
          contributions,
          expenses,
          totalCollectedPoisha,
          totalExpensePoisha,
          remainingBalancePoisha,
          updatedAtUtc: nowIso,
        },
        { merge: true },
      );

      const auditRef = db().collection(`messes/${data.messId}/auditEvents`).doc();
      tx.set(auditRef, {
        actorUid,
        action: 'RECORD_SPECIAL_EVENT_ENTRY',
        entity: `specialEvents/${data.eventId}`,
        reason: `${data.entryType}: ${data.entryType === 'contribution' ? data.memberName : data.itemName} (${data.amountPoisha})`,
        createdAtUtc: nowIso,
      });

      return { eventId: data.eventId, totalCollectedPoisha, totalExpensePoisha, remainingBalancePoisha };
    },
  );
});

// Keep imports used for SuperAdmin/Member verification consistent
export { requireActiveMember, requireSuperAdmin };
