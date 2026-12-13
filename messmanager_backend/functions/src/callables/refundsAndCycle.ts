import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import {
  readCycleSummaryState,
  readJournalBalances,
  writeCycleSummaryAndGapAlert,
  writeJournalInTransaction,
} from '../services/accountingKernel';
import { allocateMealCosts } from '../services/mealRateEngine';
import { Accounts, baseCommandSchema, nonNegativePoishaSchema, positivePoishaSchema } from '../types/domain';
import { requireActiveMember, requireAuthUid, requireManager } from '../utils/auth';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

const refundSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  choice: z.enum(['carryForward', 'refund']),
  requestedAmountPoisha: nonNegativePoishaSchema.optional().default(0),
});

const reconciliationSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  custodianUid: z.string().min(1),
  countedCashPoisha: nonNegativePoishaSchema,
  notes: z.string().optional().default(''),
});

const handoverSchema = baseCommandSchema.extend({
  incomingCustodianUid: z.string().min(1),
  countedCashPoisha: nonNegativePoishaSchema,
  notes: z.string().optional().default(''),
});

const cycleTransitionSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  targetStatus: z.enum(['open', 'closing', 'closed']),
  reason: z.string().optional().default(''),
});

export const requestRefundOrCarryForward = onCall(async (request) => {
  const uid = requireAuthUid(request);
  const parsed = refundSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'requestRefundOrCarryForward', uid, data.idempotencyKey, data, async (tx) => {
    await requireActiveMember(tx, db(), data.messId, uid);
    const reqRef = db().doc(`messes/${data.messId}/refundRequests/${data.cycleId}_${uid}`);
    tx.set(reqRef, {
      id: reqRef.id,
      messId: data.messId,
      cycleId: data.cycleId,
      uid,
      choice: data.choice,
      requestedAmountPoisha: data.choice === 'refund' ? data.requestedAmountPoisha : 0,
      status: data.choice === 'carryForward' ? 'carryForwardSelected' : 'pending',
      updatedAtUtc: new Date().toISOString(),
    });
    return { requestId: reqRef.id, choice: data.choice };
  });
});

export const processRefundPayout = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = baseCommandSchema
    .extend({ cycleId: z.string().min(1), requestId: z.string().min(1), payoutAmountPoisha: positivePoishaSchema })
    .safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'processRefundPayout', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const reqRef = db().doc(`messes/${data.messId}/refundRequests/${data.requestId}`);
    const reqSnap = await tx.get(reqRef);
    if (!reqSnap.exists) throw new HttpsError('not-found', 'Refund request not found.');
    const reqData = reqSnap.data()!;
    if (reqData.status === 'paid') throw new HttpsError('failed-precondition', 'Refund already disbursed.');

    const mvRef = db().doc(`messes/${data.messId}/memberViews/${reqData.uid}`);
    const lines = [
      { accountId: Accounts.mealFund(reqData.uid), fundScope: 'meal' as const, side: 'debit' as const, amountPoisha: data.payoutAmountPoisha },
      { accountId: Accounts.cashCustodian(actorUid), fundScope: 'meal' as const, side: 'credit' as const, amountPoisha: data.payoutAmountPoisha },
    ];
    const [mvSnap, balMap] = await Promise.all([tx.get(mvRef), readJournalBalances(tx, db(), data.messId, lines)]);
    const postedBalance = mvSnap.exists ? ((mvSnap.data()?.postedMealBalancePoisha as number) ?? 0) : 0;
    if (data.payoutAmountPoisha > postedBalance) {
      throw new HttpsError('failed-precondition', 'Payout exceeds verified positive meal-fund balance.');
    }

    writeJournalInTransaction(
      tx,
      db(),
      {
        messId: data.messId,
        cycleId: data.cycleId,
        sourceEvent: 'MEMBER_REFUND_PAID',
        sourceRef: data.requestId,
        actorUid,
        lines,
      },
      balMap,
    );
    tx.set(reqRef, { status: 'paid', paidAmountPoisha: data.payoutAmountPoisha, paidBy: actorUid }, { merge: true });
    const prevAvail = mvSnap.exists ? ((mvSnap.data()?.estimatedAvailableMealPoisha as number) ?? 0) : 0;
    tx.set(
      mvRef,
      {
        postedMealBalancePoisha: postedBalance - data.payoutAmountPoisha,
        estimatedAvailableMealPoisha: prevAvail - data.payoutAmountPoisha,
      },
      { merge: true },
    );
    return { requestId: data.requestId, status: 'paid' };
  });
});

export const recordCashReconciliation = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = reconciliationSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'recordCashReconciliation', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const [cashAccSnap, summaryState] = await Promise.all([
      tx.get(db().doc(`messes/${data.messId}/accountBalances/${Accounts.cashCustodian(data.custodianUid)}`)),
      readCycleSummaryState(tx, db(), data.messId, data.cycleId),
    ]);
    const expectedCashPoisha = cashAccSnap.exists ? -((cashAccSnap.data()?.balancePoisha as number) ?? 0) : 0;
    const discrepancyPoisha = data.countedCashPoisha - expectedCashPoisha;

    const recRef = db().collection(`messes/${data.messId}/reconciliations`).doc();
    tx.set(recRef, {
      id: recRef.id,
      cycleId: data.cycleId,
      custodianUid: data.custodianUid,
      countedCashPoisha: data.countedCashPoisha,
      expectedCashPoisha,
      discrepancyPoisha,
      notes: data.notes,
      actorUid,
      createdAtUtc: new Date().toISOString(),
    });

    writeCycleSummaryAndGapAlert(
      tx,
      db(),
      { messId: data.messId, cycleId: data.cycleId, deltaDiscrepancyPoisha: discrepancyPoisha },
      summaryState,
    );

    return { reconciliationId: recRef.id, discrepancyPoisha };
  });
});

export const initiateHandover = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = handoverSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'initiateHandover', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const handoverRef = db().collection(`messes/${data.messId}/handovers`).doc();
    tx.set(handoverRef, {
      id: handoverRef.id,
      outgoingCustodianUid: actorUid,
      incomingCustodianUid: data.incomingCustodianUid,
      countedCashPoisha: data.countedCashPoisha,
      notes: data.notes,
      status: 'pendingIncomingConfirmation',
      createdAtUtc: new Date().toISOString(),
    });
    return { handoverId: handoverRef.id, status: 'pendingIncomingConfirmation' };
  });
});

export const transitionBillingCycle = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = cycleTransitionSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'transitionBillingCycle', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const cycleRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`);
    const summaryRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}/financialSummary/current`);
    const ordersQuery = db().collection(`messes/${data.messId}/billingCycles/${data.cycleId}/mealOrders`);

    const [cycleSnap, summarySnap, ordersSnap] = await Promise.all([
      tx.get(cycleRef),
      tx.get(summaryRef),
      data.targetStatus === 'closed' ? tx.get(ordersQuery) : Promise.resolve(null),
    ]);
    if (!cycleSnap.exists) throw new HttpsError('not-found', 'Cycle not found.');

    const currentStatus = cycleSnap.data()?.status as string;
    if (currentStatus === 'closed') {
      throw new HttpsError('failed-precondition', 'Closed cycles are immutable.');
    }
    if (currentStatus === 'closing' && data.targetStatus === 'open' && data.reason.trim().length < 3) {
      throw new HttpsError('invalid-argument', 'Reopening from closing requires an explicit reason.');
    }

    const totalExpense = summarySnap.exists ? ((summarySnap.data()?.approvedBazarExpensePoisha as number) ?? 0) : 0;
    const discrepancy = summarySnap.exists ? ((summarySnap.data()?.reconciliationDiscrepancyPoisha as number) ?? 0) : 0;

    if (data.targetStatus === 'closed') {
      if (currentStatus !== 'closing') {
        throw new HttpsError('failed-precondition', 'Cycle must enter closing state before final close.');
      }
      if (discrepancy !== 0 && data.reason.trim().length < 3) {
        throw new HttpsError('failed-precondition', 'Unresolved cash discrepancy requires explicit documented reason.');
      }

      const memberWeights = new Map<string, { resident: number; guest: number }>();
      if (ordersSnap) {
        for (const doc of ordersSnap.docs) {
          const o = doc.data();
          if (o.status === 'cancelled') continue;
          const uid = o.uid as string;
          const entry = memberWeights.get(uid) ?? { resident: 0, guest: 0 };
          const weight = (o.weightUnits as number) ?? 0;
          const guests = (o.guestCount as number) ?? 0;
          entry.resident += weight;
          entry.guest += guests * 100;
          memberWeights.set(uid, entry);
        }
      }

      const allocation = allocateMealCosts({
        totalExpensePoisha: totalExpense,
        guestMode: 'equal',
        members: Array.from(memberWeights.entries()).map(([uid, w]) => ({
          uid,
          residentWeightUnits: w.resident,
          guestWeightUnits: w.guest,
        })),
      });

      const positiveAllocations = allocation.allocations.filter((a) => a.chargePoisha > 0);
      const totalAllocated = positiveAllocations.reduce((s, a) => s + a.chargePoisha, 0);
      const settlementLines =
        totalAllocated > 0
          ? [
              ...positiveAllocations.map((a) => ({
                accountId: Accounts.mealFund(a.uid),
                fundScope: 'meal' as const,
                side: 'debit' as const,
                amountPoisha: a.chargePoisha,
              })),
              {
                accountId: Accounts.mealCostClearing,
                fundScope: 'meal' as const,
                side: 'credit' as const,
                amountPoisha: totalAllocated,
              },
            ]
          : [];

      const balMap =
        settlementLines.length >= 2 ? await readJournalBalances(tx, db(), data.messId, settlementLines) : null;

      if (balMap && settlementLines.length >= 2) {
        writeJournalInTransaction(
          tx,
          db(),
          {
            messId: data.messId,
            cycleId: data.cycleId,
            sourceEvent: 'FINAL_MEAL_SETTLEMENT',
            sourceRef: data.cycleId,
            actorUid,
            reason: data.reason,
            lines: settlementLines,
          },
          balMap,
        );
      }

      const nowIso = new Date().toISOString();
      for (const item of allocation.allocations) {
        const w = memberWeights.get(item.uid)!;
        tx.set(db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}/memberStatements/${item.uid}`), {
          uid: item.uid,
          cycleId: data.cycleId,
          residentWeightUnits: w.resident,
          guestWeightUnits: w.guest,
          finalMealChargePoisha: item.chargePoisha,
          provisionalRatePerUnitPoisha: allocation.provisionalRatePerUnitPoisha,
          closedAtUtc: nowIso,
        });
      }
    }

    const nowIso = new Date().toISOString();
    tx.set(cycleRef, { status: data.targetStatus, updatedAtUtc: nowIso }, { merge: true });
    tx.set(summaryRef, { cycleStatus: data.targetStatus, updatedAtUtc: nowIso }, { merge: true });
    return { cycleId: data.cycleId, status: data.targetStatus };
  });
});
