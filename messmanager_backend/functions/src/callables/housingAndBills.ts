import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import { readJournalBalances, writeJournalInTransaction } from '../services/accountingKernel';
import { distributeLargestRemainder } from '../services/mealRateEngine';
import { Accounts, baseCommandSchema, positivePoishaSchema } from '../types/domain';
import { requireAuthUid, requireManager } from '../utils/auth';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

const createBillSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  title: z.string().min(2),
  servicePeriodLabel: z.string().min(2),
  totalAmountPoisha: positivePoishaSchema,
  dueDateIso: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  participantUids: z.array(z.string().min(1)).min(1),
});

export const createHousingBill = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = createBillSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'createHousingBill', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const shares = distributeLargestRemainder(
      data.totalAmountPoisha,
      data.participantUids.map((uid) => ({ uid, weight: 1 })),
    );

    const lines = [
      ...data.participantUids.map((uid, idx) => ({
        accountId: Accounts.housingFund(uid),
        fundScope: 'housing' as const,
        side: 'debit' as const,
        amountPoisha: shares[idx],
      })),
      {
        accountId: Accounts.housingCostClearing,
        fundScope: 'housing' as const,
        side: 'credit' as const,
        amountPoisha: data.totalAmountPoisha,
      },
    ];

    const mvRefs = data.participantUids.map((uid) => db().doc(`messes/${data.messId}/memberViews/${uid}`));
    const [cycleSnap, balMap, ...mvSnaps] = await Promise.all([
      tx.get(db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`)),
      readJournalBalances(tx, db(), data.messId, lines),
      ...mvRefs.map((r) => tx.get(r)),
    ]);
    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Cycle must be open.');
    }

    const billRef = db().collection(`messes/${data.messId}/billingCycles/${data.cycleId}/bills`).doc();
    tx.set(billRef, {
      id: billRef.id,
      title: data.title,
      servicePeriodLabel: data.servicePeriodLabel,
      totalAmountPoisha: data.totalAmountPoisha,
      dueDateIso: data.dueDateIso,
      createdAtUtc: new Date().toISOString(),
    });

    writeJournalInTransaction(
      tx,
      db(),
      {
        messId: data.messId,
        cycleId: data.cycleId,
        sourceEvent: 'HOUSING_BILL_ALLOCATED',
        sourceRef: billRef.id,
        actorUid,
        lines,
      },
      balMap,
    );

    data.participantUids.forEach((uid, idx) => {
      const allocRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}/billAllocations/${billRef.id}_${uid}`);
      tx.set(allocRef, {
        id: allocRef.id,
        messId: data.messId,
        cycleId: data.cycleId,
        uid,
        billId: billRef.id,
        title: data.title,
        servicePeriodLabel: data.servicePeriodLabel,
        shareAmountPoisha: shares[idx],
        paidAmountPoisha: 0,
        dueDateIso: data.dueDateIso,
        isSettled: false,
      });

      const prevDue = mvSnaps[idx].exists ? ((mvSnaps[idx].data()?.housingDuePoisha as number) ?? 0) : 0;
      tx.set(mvRefs[idx], { housingDuePoisha: prevDue + shares[idx] }, { merge: true });
    });

    return { billId: billRef.id };
  });
});
