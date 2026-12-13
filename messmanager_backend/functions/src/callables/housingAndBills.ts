import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import { readJournalBalances, writeJournalInTransaction } from '../services/accountingKernel';
import { distributeLargestRemainder } from '../services/mealRateEngine';
import { Accounts, baseCommandSchema, nonNegativePoishaSchema, positivePoishaSchema } from '../types/domain';
import { requireAuthUid, requireManager } from '../utils/auth';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

export const memberBreakdownItemSchema = z.object({
  uid: z.string().min(1),
  memberCode: z.string().trim().optional().default(''),
  memberName: z.string().trim().optional().default(''),
  seatRentPoisha: nonNegativePoishaSchema,
  gasPoisha: nonNegativePoishaSchema,
  internetPoisha: nonNegativePoishaSchema,
  electricityPoisha: nonNegativePoishaSchema,
  khalaBillPoisha: nonNegativePoishaSchema,
  previousDuePoisha: nonNegativePoishaSchema.optional().default(0),
});

export const createBillSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  title: z.string().min(2),
  servicePeriodLabel: z.string().min(2),
  totalAmountPoisha: positivePoishaSchema,
  dueDateIso: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  participantUids: z.array(z.string().min(1)).optional().default([]),
  memberBreakdown: z.array(memberBreakdownItemSchema).optional(),
}).superRefine((val, ctx) => {
  const hasBreakdown = (val.memberBreakdown?.length ?? 0) > 0;
  if (!hasBreakdown && val.participantUids.length === 0) {
    ctx.addIssue({
      code: z.ZodIssueCode.custom,
      path: ['participantUids'],
      message: 'Provide participantUids or itemized memberBreakdown.',
    });
  }
});

interface ComputedMemberShare {
  uid: string;
  memberCode: string;
  memberName: string;
  seatRentPoisha: number;
  gasPoisha: number;
  internetPoisha: number;
  electricityPoisha: number;
  utilityTotalPoisha: number;
  khalaBillPoisha: number;
  previousDuePoisha: number;
  shareAmountPoisha: number;
}

export const createHousingBill = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = createBillSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  const isItemized = (data.memberBreakdown?.length ?? 0) > 0;
  let computedShares: ComputedMemberShare[];

  if (isItemized && data.memberBreakdown) {
    computedShares = data.memberBreakdown.map((item) => {
      const utilityTotalPoisha = item.gasPoisha + item.internetPoisha + item.electricityPoisha;
      const previousDuePoisha = item.previousDuePoisha ?? 0;
      const shareAmountPoisha =
        item.seatRentPoisha + utilityTotalPoisha + item.khalaBillPoisha + previousDuePoisha;
      return {
        uid: item.uid,
        memberCode: item.memberCode ?? '',
        memberName: item.memberName ?? '',
        seatRentPoisha: item.seatRentPoisha,
        gasPoisha: item.gasPoisha,
        internetPoisha: item.internetPoisha,
        electricityPoisha: item.electricityPoisha,
        utilityTotalPoisha,
        khalaBillPoisha: item.khalaBillPoisha,
        previousDuePoisha,
        shareAmountPoisha,
      };
    });
    const breakdownSum = computedShares.reduce((sum, item) => sum + item.shareAmountPoisha, 0);
    if (breakdownSum !== data.totalAmountPoisha) {
      throw new HttpsError(
        'invalid-argument',
        `Itemized member shares (${breakdownSum}) must match totalAmountPoisha (${data.totalAmountPoisha}).`,
      );
    }
  } else {
    const shares = distributeLargestRemainder(
      data.totalAmountPoisha,
      data.participantUids.map((uid) => ({ uid, weight: 1 })),
    );
    computedShares = data.participantUids.map((uid, idx) => ({
      uid,
      memberCode: '',
      memberName: '',
      seatRentPoisha: 0,
      gasPoisha: 0,
      internetPoisha: 0,
      electricityPoisha: 0,
      utilityTotalPoisha: 0,
      khalaBillPoisha: 0,
      previousDuePoisha: 0,
      shareAmountPoisha: shares[idx],
    }));
  }

  return runIdempotent(db(), data.messId, 'createHousingBill', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);

    const positiveShares = computedShares.filter((s) => s.shareAmountPoisha > 0);
    if (positiveShares.length === 0) {
      throw new HttpsError('invalid-argument', 'At least one member must have a positive share.');
    }

    const lines = [
      ...positiveShares.map((s) => ({
        accountId: Accounts.housingFund(s.uid),
        fundScope: 'housing' as const,
        side: 'debit' as const,
        amountPoisha: s.shareAmountPoisha,
      })),
      {
        accountId: Accounts.housingCostClearing,
        fundScope: 'housing' as const,
        side: 'credit' as const,
        amountPoisha: data.totalAmountPoisha,
      },
    ];

    const mvRefs = computedShares.map((s) => db().doc(`messes/${data.messId}/memberViews/${s.uid}`));
    const [cycleSnap, balMap, ...mvSnaps] = await Promise.all([
      tx.get(db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`)),
      readJournalBalances(tx, db(), data.messId, lines),
      ...mvRefs.map((r) => tx.get(r)),
    ]);
    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Cycle must be open.');
    }

    const totalSeatRentPoisha = computedShares.reduce((s, m) => s + m.seatRentPoisha, 0);
    const totalGasPoisha = computedShares.reduce((s, m) => s + m.gasPoisha, 0);
    const totalInternetPoisha = computedShares.reduce((s, m) => s + m.internetPoisha, 0);
    const totalElectricityPoisha = computedShares.reduce((s, m) => s + m.electricityPoisha, 0);
    const totalUtilityPoisha = computedShares.reduce((s, m) => s + m.utilityTotalPoisha, 0);
    const totalKhalaBillPoisha = computedShares.reduce((s, m) => s + m.khalaBillPoisha, 0);

    const billRef = db().collection(`messes/${data.messId}/billingCycles/${data.cycleId}/bills`).doc();
    tx.set(billRef, {
      id: billRef.id,
      title: data.title,
      servicePeriodLabel: data.servicePeriodLabel,
      splitMode: isItemized ? 'itemized' : 'equal',
      totalAmountPoisha: data.totalAmountPoisha,
      totalSeatRentPoisha,
      totalGasPoisha,
      totalInternetPoisha,
      totalElectricityPoisha,
      totalUtilityPoisha,
      totalKhalaBillPoisha,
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

    computedShares.forEach((share, idx) => {
      const allocRef = db().doc(
        `messes/${data.messId}/billingCycles/${data.cycleId}/billAllocations/${billRef.id}_${share.uid}`,
      );
      tx.set(allocRef, {
        id: allocRef.id,
        messId: data.messId,
        cycleId: data.cycleId,
        uid: share.uid,
        billId: billRef.id,
        memberCode: share.memberCode,
        memberName: share.memberName,
        title: data.title,
        servicePeriodLabel: data.servicePeriodLabel,
        seatRentPoisha: share.seatRentPoisha,
        gasPoisha: share.gasPoisha,
        internetPoisha: share.internetPoisha,
        electricityPoisha: share.electricityPoisha,
        utilityTotalPoisha: share.utilityTotalPoisha,
        khalaBillPoisha: share.khalaBillPoisha,
        previousDuePoisha: share.previousDuePoisha,
        shareAmountPoisha: share.shareAmountPoisha,
        paidAmountPoisha: 0,
        dueDateIso: data.dueDateIso,
        isSettled: share.shareAmountPoisha === 0,
      });

      const prevDue = mvSnaps[idx].exists ? ((mvSnaps[idx].data()?.housingDuePoisha as number) ?? 0) : 0;
      tx.set(mvRefs[idx], { housingDuePoisha: prevDue + share.shareAmountPoisha }, { merge: true });
    });

    return { billId: billRef.id, splitMode: isItemized ? 'itemized' : 'equal' };
  });
});
