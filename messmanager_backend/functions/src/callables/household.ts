import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import { baseCommandSchema, nonNegativePoishaSchema } from '../types/domain';
import { requireActiveMember, requireAuthUid, requireManager } from '../utils/auth';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

export const createNotice = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = baseCommandSchema
    .extend({ title: z.string().min(2), body: z.string().min(2) })
    .safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'createNotice', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const ref = db().collection(`messes/${data.messId}/notices`).doc();
    tx.set(ref, {
      id: ref.id,
      messId: data.messId,
      title: data.title,
      body: data.body,
      version: 1,
      publishedAtUtc: new Date().toISOString(),
    });
    return { noticeId: ref.id };
  });
});

export const createDispute = onCall(async (request) => {
  const uid = requireAuthUid(request);
  const parsed = baseCommandSchema
    .extend({ subject: z.string().min(2), description: z.string().min(4), referenceId: z.string().optional().default('') })
    .safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'createDispute', uid, data.idempotencyKey, data, async (tx) => {
    await requireActiveMember(tx, db(), data.messId, uid);
    const ref = db().collection(`messes/${data.messId}/disputes`).doc();
    tx.set(ref, {
      id: ref.id,
      messId: data.messId,
      uid,
      subject: data.subject,
      description: data.description,
      referenceId: data.referenceId,
      status: 'open',
      createdAtUtc: new Date().toISOString(),
    });
    return { disputeId: ref.id, status: 'open' };
  });
});

export const updateMonthlyTarget = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = baseCommandSchema
    .extend({ cycleId: z.string().min(1), targetPoisha: nonNegativePoishaSchema, basis: z.enum(['contributions', 'availableBalance']) })
    .safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'updateMonthlyTarget', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const verRef = db().collection(`messes/${data.messId}/billingCycles/${data.cycleId}/fundTargetVersions`).doc();
    const summaryRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}/financialSummary/current`);
    const nowIso = new Date().toISOString();
    tx.set(verRef, { id: verRef.id, targetPoisha: data.targetPoisha, basis: data.basis, actorUid, effectiveAtUtc: nowIso });
    tx.set(summaryRef, { monthlyTargetPoisha: data.targetPoisha }, { merge: true });
    return { versionId: verRef.id, targetPoisha: data.targetPoisha };
  });
});
