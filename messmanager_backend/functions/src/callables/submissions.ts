import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import {
  readCycleSummaryState,
  readJournalBalances,
  writeCycleSummaryAndGapAlert,
  writeJournalInTransaction,
} from '../services/accountingKernel';
import { Accounts, baseCommandSchema, nonNegativePoishaSchema, positivePoishaSchema } from '../types/domain';
import { requireActiveMember, requireAuthUid, requireManager } from '../utils/auth';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

const depositSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  amountPoisha: positivePoishaSchema,
  paymentMethod: z.string().min(2),
  transferReference: z.string().optional().default(''),
});

const housingPaymentSchema = depositSchema.extend({
  billId: z.string().optional().default(''),
});

const bazarSubmitSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  title: z.string().min(2),
  originalAmountPoisha: positivePoishaSchema,
  fundingSource: z.enum(['personal', 'advance', 'mixed']),
  advanceId: z.string().nullable().optional(),
  advanceAllocatedPoisha: nonNegativePoishaSchema.optional().default(0),
  personalCreditPoisha: nonNegativePoishaSchema.optional().default(0),
  purchaseDateIso: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  coBuyers: z.array(z.string().trim().min(1)).optional().default([]),
  notes: z.string().optional().default(''),
});

const bazarReviewSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  submissionId: z.string().min(1),
  decision: z.enum(['approve', 'adjustApprove', 'clarify', 'reject']),
  approvedAmountPoisha: nonNegativePoishaSchema.optional(),
  advanceAllocatedPoisha: nonNegativePoishaSchema.optional(),
  personalCreditPoisha: nonNegativePoishaSchema.optional(),
  reason: z.string().optional().default(''),
});

const reviewSimpleSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  submissionId: z.string().min(1),
  decision: z.enum(['approve', 'reject', 'clarify']),
  reason: z.string().optional().default(''),
});

export const submitDepositTopup = onCall(async (request) => {
  const uid = requireAuthUid(request);
  const parsed = depositSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'submitDepositTopup', uid, data.idempotencyKey, data, async (tx) => {
    const member = await requireActiveMember(tx, db(), data.messId, uid);
    const [cycleSnap, summaryState] = await Promise.all([
      tx.get(db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`)),
      readCycleSummaryState(tx, db(), data.messId, data.cycleId),
    ]);
    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Cycle must be open.');
    }

    const subRef = db().collection(`messes/${data.messId}/billingCycles/${data.cycleId}/submissions`).doc();
    tx.set(subRef, {
      id: subRef.id,
      messId: data.messId,
      cycleId: data.cycleId,
      uid,
      memberName: member.displayName,
      type: 'depositTopup',
      fundType: 'meal',
      status: 'pending',
      originalAmountPoisha: data.amountPoisha,
      paymentMethod: data.paymentMethod,
      transferReference: data.transferReference,
      submittedAtUtc: new Date().toISOString(),
    });
    writeCycleSummaryAndGapAlert(
      tx,
      db(),
      { messId: data.messId, cycleId: data.cycleId, deltaPendingCount: 1 },
      summaryState,
    );
    return { submissionId: subRef.id, status: 'pending' };
  });
});

export const submitHousingPayment = onCall(async (request) => {
  const uid = requireAuthUid(request);
  const parsed = housingPaymentSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'submitHousingPayment', uid, data.idempotencyKey, data, async (tx) => {
    const member = await requireActiveMember(tx, db(), data.messId, uid);
    const [cycleSnap, summaryState] = await Promise.all([
      tx.get(db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`)),
      readCycleSummaryState(tx, db(), data.messId, data.cycleId),
    ]);
    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Cycle must be open.');
    }

    const subRef = db().collection(`messes/${data.messId}/billingCycles/${data.cycleId}/submissions`).doc();
    tx.set(subRef, {
      id: subRef.id,
      messId: data.messId,
      cycleId: data.cycleId,
      uid,
      memberName: member.displayName,
      type: 'housingPayment',
      fundType: 'housing',
      status: 'pending',
      originalAmountPoisha: data.amountPoisha,
      paymentMethod: data.paymentMethod,
      transferReference: data.transferReference,
      billId: data.billId,
      submittedAtUtc: new Date().toISOString(),
    });
    writeCycleSummaryAndGapAlert(
      tx,
      db(),
      { messId: data.messId, cycleId: data.cycleId, deltaPendingCount: 1 },
      summaryState,
    );
    return { submissionId: subRef.id, status: 'pending' };
  });
});

export const submitBazarInvoice = onCall(async (request) => {
  const uid = requireAuthUid(request);
  const parsed = bazarSubmitSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  const computedAdv =
    data.fundingSource === 'personal'
      ? 0
      : data.fundingSource === 'advance' && data.advanceAllocatedPoisha === 0
        ? data.originalAmountPoisha
        : data.advanceAllocatedPoisha;
  const computedPer =
    data.fundingSource === 'advance'
      ? 0
      : data.fundingSource === 'personal' && data.personalCreditPoisha === 0
        ? data.originalAmountPoisha
        : data.personalCreditPoisha;

  if (computedAdv + computedPer !== data.originalAmountPoisha) {
    throw new HttpsError('invalid-argument', 'Advance and personal split must sum to original total.');
  }
  if (computedAdv > 0 && !data.advanceId) {
    throw new HttpsError('invalid-argument', 'Advance ID is required when advance allocation > 0.');
  }

  return runIdempotent(db(), data.messId, 'submitBazarInvoice', uid, data.idempotencyKey, data, async (tx) => {
    const member = await requireActiveMember(tx, db(), data.messId, uid);
    const [cycleSnap, summaryState] = await Promise.all([
      tx.get(db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`)),
      readCycleSummaryState(tx, db(), data.messId, data.cycleId),
    ]);
    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Cycle must be open.');
    }

    const subRef = db().collection(`messes/${data.messId}/billingCycles/${data.cycleId}/submissions`).doc();
    tx.set(subRef, {
      id: subRef.id,
      messId: data.messId,
      cycleId: data.cycleId,
      uid,
      memberName: member.displayName,
      type: 'bazarExpense',
      fundType: 'meal',
      status: 'pending',
      title: data.title,
      originalAmountPoisha: data.originalAmountPoisha,
      fundingSource: data.fundingSource,
      advanceId: data.advanceId ?? null,
      advanceAllocatedPoisha: computedAdv,
      personalCreditPoisha: computedPer,
      purchaseDateIso: data.purchaseDateIso,
      coBuyers: data.coBuyers,
      notes: data.notes,
      revisions: [],
      submittedAtUtc: new Date().toISOString(),
    });
    writeCycleSummaryAndGapAlert(
      tx,
      db(),
      { messId: data.messId, cycleId: data.cycleId, deltaPendingCount: 1 },
      summaryState,
    );
    return { submissionId: subRef.id, status: 'pending' };
  });
});

export const reviewBazarInvoice = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = bazarReviewSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'reviewBazarInvoice', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const subRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}/submissions/${data.submissionId}`);
    const cycleRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`);
    const [subSnap, cycleSnap, summaryState] = await Promise.all([
      tx.get(subRef),
      tx.get(cycleRef),
      readCycleSummaryState(tx, db(), data.messId, data.cycleId),
    ]);

    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Cycle must be open.');
    }
    if (!subSnap.exists) throw new HttpsError('not-found', 'Submission not found.');
    const sub = subSnap.data()!;
    if (sub.type !== 'bazarExpense') throw new HttpsError('invalid-argument', 'Not a bazar submission.');
    if (sub.status !== 'pending' && sub.status !== 'needsClarification') {
      throw new HttpsError('failed-precondition', 'Submission already finalized.');
    }

    const nowIso = new Date().toISOString();
    if (data.decision === 'reject' || data.decision === 'clarify') {
      const nextStatus = data.decision === 'reject' ? 'rejected' : 'needsClarification';
      tx.set(
        subRef,
        { status: nextStatus, reason: data.reason, reviewedBy: actorUid, reviewedAtUtc: nowIso },
        { merge: true },
      );
      if (data.decision === 'reject') {
        writeCycleSummaryAndGapAlert(
          tx,
          db(),
          { messId: data.messId, cycleId: data.cycleId, deltaPendingCount: -1 },
          summaryState,
        );
      }
      return { submissionId: data.submissionId, status: nextStatus };
    }

    if (data.decision === 'adjustApprove' && data.reason.trim().length < 3) {
      throw new HttpsError('invalid-argument', 'Adjustment requires a mandatory reason.');
    }

    const approvedTotal =
      data.decision === 'adjustApprove'
        ? (data.approvedAmountPoisha ?? sub.originalAmountPoisha)
        : sub.originalAmountPoisha;
    const advPortion = data.advanceAllocatedPoisha ?? (data.decision === 'approve' ? sub.advanceAllocatedPoisha : 0);
    const perPortion =
      data.personalCreditPoisha ?? (data.decision === 'approve' ? sub.personalCreditPoisha : approvedTotal - advPortion);

    if (approvedTotal <= 0 || advPortion < 0 || perPortion < 0 || advPortion + perPortion !== approvedTotal) {
      throw new HttpsError('invalid-argument', 'Approved funding split must equal approved total.');
    }

    // All remaining reads MUST complete before any tx.set().
    const managersQuery = db()
      .collection(`messes/${data.messId}/memberships`)
      .where('isManager', '==', true)
      .where('isActive', '==', true);
    const mvRef = db().doc(`messes/${data.messId}/memberViews/${sub.uid}`);
    const advRef = advPortion > 0 && sub.advanceId ? db().doc(`messes/${data.messId}/bazarAdvances/${sub.advanceId}`) : null;

    const lines = [
      { accountId: Accounts.mealCostClearing, fundScope: 'meal' as const, side: 'debit' as const, amountPoisha: approvedTotal },
      ...(advPortion > 0
        ? [{ accountId: Accounts.advanceReceivable(sub.uid), fundScope: 'meal' as const, side: 'credit' as const, amountPoisha: advPortion }]
        : []),
      ...(perPortion > 0
        ? [{ accountId: Accounts.mealFund(sub.uid), fundScope: 'meal' as const, side: 'credit' as const, amountPoisha: perPortion }]
        : []),
    ];

    const [managersSnap, mvSnap, advSnap, balMap] = await Promise.all([
      sub.uid === actorUid ? tx.get(managersQuery) : Promise.resolve(null),
      tx.get(mvRef),
      advRef ? tx.get(advRef) : Promise.resolve(null),
      readJournalBalances(tx, db(), data.messId, lines),
    ]);

    let singleManagerSelfApprovalFlag = false;
    if (sub.uid === actorUid && managersSnap) {
      if (managersSnap.size > 1) {
        throw new HttpsError('permission-denied', 'Another active manager must review self-submitted bazar invoice.');
      }
      singleManagerSelfApprovalFlag = true;
    }

    if (advPortion > 0) {
      if (!advRef || !advSnap || !advSnap.exists) {
        throw new HttpsError('not-found', 'Referenced advance not found.');
      }
      const advData = advSnap.data()!;
      const outstanding =
        (advData.issuedAmountPoisha as number) -
        ((advData.reconciledAmountPoisha as number) ?? 0) -
        ((advData.returnedAmountPoisha as number) ?? 0);
      if (advPortion > outstanding) {
        throw new HttpsError('failed-precondition', 'Allocation exceeds outstanding advance.');
      }
      const nextReconciled = ((advData.reconciledAmountPoisha as number) ?? 0) + advPortion;
      const nextRemaining =
        (advData.issuedAmountPoisha as number) - nextReconciled - ((advData.returnedAmountPoisha as number) ?? 0);
      tx.set(
        advRef,
        { reconciledAmountPoisha: nextReconciled, status: nextRemaining === 0 ? 'reconciled' : 'partiallyReconciled' },
        { merge: true },
      );
    }

    writeJournalInTransaction(
      tx,
      db(),
      {
        messId: data.messId,
        cycleId: data.cycleId,
        sourceEvent: 'BAZAR_EXPENSE_APPROVED',
        sourceRef: data.submissionId,
        actorUid,
        reason: data.reason,
        lines,
      },
      balMap,
    );

    const nextStatus = data.decision === 'adjustApprove' ? 'adjustedApproved' : 'approved';
    const prevRevisions = Array.isArray(sub.revisions) ? sub.revisions : [];
    const revisions =
      data.decision === 'adjustApprove'
        ? [
            ...prevRevisions,
            {
              approvedAmountPoisha: approvedTotal,
              advanceAllocatedPoisha: advPortion,
              personalCreditPoisha: perPortion,
              reason: data.reason,
              actorUid,
              reviewedAtUtc: nowIso,
            },
          ]
        : prevRevisions;

    tx.set(
      subRef,
      {
        status: nextStatus,
        approvedAmountPoisha: approvedTotal,
        advanceAllocatedPoisha: advPortion,
        personalCreditPoisha: perPortion,
        reason: data.reason,
        revisions,
        singleManagerSelfApprovalFlag,
        reviewedBy: actorUid,
        reviewedAtUtc: nowIso,
      },
      { merge: true },
    );

    const coBuyers = Array.isArray(sub.coBuyers)
      ? sub.coBuyers.map((item) => String(item).trim()).filter(Boolean)
      : [];
    const buyerNames = [String(sub.memberName ?? '').trim(), ...coBuyers].filter(Boolean);
    const uniqueBuyerNames = Array.from(new Set(buyerNames));

    tx.set(db().doc(`messes/${data.messId}/sharedBazarViews/${data.submissionId}`), {
      id: data.submissionId,
      messId: data.messId,
      summaryTitle: sub.title ?? 'Bazar',
      approvedTotalPoisha: approvedTotal,
      purchaseDateIso: sub.purchaseDateIso ?? nowIso.slice(0, 10),
      buyerDisplayName: uniqueBuyerNames.join(', '),
      updatedAtUtc: nowIso,
    });

    if (perPortion > 0) {
      const prevPosted = mvSnap.exists ? ((mvSnap.data()?.postedMealBalancePoisha as number) ?? 0) : 0;
      const prevAvail = mvSnap.exists ? ((mvSnap.data()?.estimatedAvailableMealPoisha as number) ?? 0) : 0;
      tx.set(
        mvRef,
        {
          messId: data.messId,
          cycleId: data.cycleId,
          postedMealBalancePoisha: prevPosted + perPortion,
          estimatedAvailableMealPoisha: prevAvail + perPortion,
        },
        { merge: true },
      );
    }

    writeCycleSummaryAndGapAlert(
      tx,
      db(),
      {
        messId: data.messId,
        cycleId: data.cycleId,
        deltaApprovedExpensePoisha: approvedTotal,
        deltaPersonalCreditsPoisha: perPortion,
        deltaOutstandingAdvancesPoisha: -advPortion,
        deltaPendingCount: -1,
      },
      summaryState,
    );

    return {
      submissionId: data.submissionId,
      status: nextStatus,
      approvedAmountPoisha: approvedTotal,
      personalCreditPoisha: perPortion,
      advanceAllocatedPoisha: advPortion,
    };
  });
});

export const reviewSubmission = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = reviewSimpleSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'reviewSubmission', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const subRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}/submissions/${data.submissionId}`);
    const cycleRef = db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`);
    const [subSnap, cycleSnap, summaryState] = await Promise.all([
      tx.get(subRef),
      tx.get(cycleRef),
      readCycleSummaryState(tx, db(), data.messId, data.cycleId),
    ]);

    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Cycle must be open.');
    }
    if (!subSnap.exists) throw new HttpsError('not-found', 'Submission not found.');
    const sub = subSnap.data()!;
    if (sub.status !== 'pending' && sub.status !== 'needsClarification') {
      throw new HttpsError('failed-precondition', 'Submission already finalized.');
    }

    const nowIso = new Date().toISOString();
    if (data.decision !== 'approve') {
      const nextStatus = data.decision === 'reject' ? 'rejected' : 'needsClarification';
      tx.set(
        subRef,
        { status: nextStatus, reason: data.reason, reviewedBy: actorUid, reviewedAtUtc: nowIso },
        { merge: true },
      );
      if (data.decision === 'reject') {
        writeCycleSummaryAndGapAlert(
          tx,
          db(),
          { messId: data.messId, cycleId: data.cycleId, deltaPendingCount: -1 },
          summaryState,
        );
      }
      return { submissionId: data.submissionId, status: nextStatus };
    }

    const amount = sub.originalAmountPoisha as number;
    const isMeal = sub.type === 'depositTopup';
    const creditAccount = isMeal ? Accounts.mealFund(sub.uid) : Accounts.housingFund(sub.uid);
    const lines = [
      {
        accountId: Accounts.cashCustodian(actorUid),
        fundScope: (isMeal ? 'meal' : 'housing') as 'meal' | 'housing',
        side: 'debit' as const,
        amountPoisha: amount,
      },
      {
        accountId: creditAccount,
        fundScope: (isMeal ? 'meal' : 'housing') as 'meal' | 'housing',
        side: 'credit' as const,
        amountPoisha: amount,
      },
    ];

    const mvRef = db().doc(`messes/${data.messId}/memberViews/${sub.uid}`);
    const billAllocRef =
      !isMeal && sub.billId
        ? db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}/billAllocations/${sub.billId}`)
        : null;

    const [balMap, mvSnap, billAllocSnap] = await Promise.all([
      readJournalBalances(tx, db(), data.messId, lines),
      tx.get(mvRef),
      billAllocRef ? tx.get(billAllocRef) : Promise.resolve(null),
    ]);

    writeJournalInTransaction(
      tx,
      db(),
      {
        messId: data.messId,
        cycleId: data.cycleId,
        sourceEvent: isMeal ? 'MEAL_DEPOSIT_APPROVED' : 'HOUSING_PAYMENT_APPROVED',
        sourceRef: data.submissionId,
        actorUid,
        reason: data.reason,
        lines,
      },
      balMap,
    );

    tx.set(
      subRef,
      { status: 'approved', approvedAmountPoisha: amount, reviewedBy: actorUid, reviewedAtUtc: nowIso },
      { merge: true },
    );

    if (isMeal) {
      const prevPosted = mvSnap.exists ? ((mvSnap.data()?.postedMealBalancePoisha as number) ?? 0) : 0;
      const prevAvail = mvSnap.exists ? ((mvSnap.data()?.estimatedAvailableMealPoisha as number) ?? 0) : 0;
      tx.set(
        mvRef,
        {
          messId: data.messId,
          cycleId: data.cycleId,
          postedMealBalancePoisha: prevPosted + amount,
          estimatedAvailableMealPoisha: prevAvail + amount,
        },
        { merge: true },
      );
      writeCycleSummaryAndGapAlert(
        tx,
        db(),
        { messId: data.messId, cycleId: data.cycleId, deltaCashCollectionPoisha: amount, deltaPendingCount: -1 },
        summaryState,
      );
    } else {
      const prevHousingDue = mvSnap.exists ? ((mvSnap.data()?.housingDuePoisha as number) ?? 0) : 0;
      tx.set(
        mvRef,
        {
          messId: data.messId,
          cycleId: data.cycleId,
          housingDuePoisha: Math.max(0, prevHousingDue - amount),
        },
        { merge: true },
      );
      if (billAllocRef && billAllocSnap && billAllocSnap.exists) {
        const share = (billAllocSnap.data()?.shareAmountPoisha as number) ?? 0;
        const nextPaid = ((billAllocSnap.data()?.paidAmountPoisha as number) ?? 0) + amount;
        tx.set(billAllocRef, { paidAmountPoisha: nextPaid, isSettled: nextPaid >= share }, { merge: true });
      }
      writeCycleSummaryAndGapAlert(
        tx,
        db(),
        { messId: data.messId, cycleId: data.cycleId, deltaPendingCount: -1 },
        summaryState,
      );
    }

    return { submissionId: data.submissionId, status: 'approved' };
  });
});
