import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import { baseCommandSchema } from '../types/domain';
import { requireActiveMember, requireAuthUid, requireManager } from '../utils/auth';
import { computeSlotCutoffUtc, isPastCutoff } from '../utils/dhakaTime';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

const scheduleSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  dateIso: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  slot: z.enum(['breakfast', 'lunch', 'dinner']),
  enabled: z.boolean(),
  guestCount: z.number().int().min(0).max(20).default(0),
});

const overrideSchema = scheduleSchema.extend({
  targetUid: z.string().min(1),
  reason: z.string().min(3),
});

const DEFAULT_SLOT_WEIGHTS = { breakfast: 50, lunch: 100, dinner: 100 } as const;

export const scheduleMeal = onCall(async (request) => {
  const uid = requireAuthUid(request);
  const parsed = scheduleSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'scheduleMeal', uid, data.idempotencyKey, data, async (tx) => {
    const member = await requireActiveMember(tx, db(), data.messId, uid);
    if (!member.isMealEligible) {
      throw new HttpsError('permission-denied', 'Member is not meal-eligible.');
    }

    const cycleSnap = await tx.get(db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`));
    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Billing cycle is not open.');
    }

    if (isPastCutoff(data.dateIso, data.slot)) {
      throw new HttpsError('failed-precondition', 'Meal cutoff has already passed.');
    }

    const orderId = `${uid}_${data.dateIso}_${data.slot}`;
    const orderRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}/mealOrders/${orderId}`);
    const cutoffUtc = computeSlotCutoffUtc(data.dateIso, data.slot).toISOString();

    tx.set(orderRef, {
      id: orderId,
      messId: data.messId,
      cycleId: data.cycleId,
      uid,
      dateIso: data.dateIso,
      slot: data.slot,
      weightUnits: data.enabled ? DEFAULT_SLOT_WEIGHTS[data.slot] : 0,
      guestCount: data.enabled ? data.guestCount : 0,
      status: data.enabled ? 'scheduled' : 'cancelled',
      cutoffUtc,
      updatedAtUtc: new Date().toISOString(),
    });

    return { orderId, status: data.enabled ? 'scheduled' : 'cancelled' };
  });
});

export const overrideMealPostCutoff = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = overrideSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'overrideMealPostCutoff', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);

    const cycleSnap = await tx.get(db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`));
    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Billing cycle is not open.');
    }

    const orderId = `${data.targetUid}_${data.dateIso}_${data.slot}`;
    const orderRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}/mealOrders/${orderId}`);
    const prevSnap = await tx.get(orderRef);
    const nowIso = new Date().toISOString();

    tx.set(
      orderRef,
      {
        id: orderId,
        messId: data.messId,
        cycleId: data.cycleId,
        uid: data.targetUid,
        dateIso: data.dateIso,
        slot: data.slot,
        weightUnits: data.enabled ? DEFAULT_SLOT_WEIGHTS[data.slot] : 0,
        guestCount: data.enabled ? data.guestCount : 0,
        status: data.enabled ? 'locked' : 'cancelled',
        overrideReason: data.reason,
        overrideActorUid: actorUid,
        updatedAtUtc: nowIso,
      },
      { merge: true },
    );

    const auditRef = db().collection(`messes/${data.messId}/auditEvents`).doc();
    tx.set(auditRef, {
      actorUid,
      action: 'overrideMealPostCutoff',
      entity: orderId,
      before: prevSnap.exists ? prevSnap.data() : null,
      reason: data.reason,
      createdAtUtc: nowIso,
    });

    return { orderId, overridden: true };
  });
});
