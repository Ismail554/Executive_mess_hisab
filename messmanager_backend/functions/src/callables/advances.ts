import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import {
  readCycleSummaryState,
  readJournalBalances,
  writeCycleSummaryAndGapAlert,
  writeJournalInTransaction,
} from '../services/accountingKernel';
import { Accounts, baseCommandSchema, positivePoishaSchema } from '../types/domain';
import { requireAuthUid, requireManager } from '../utils/auth';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

const issueSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  memberUid: z.string().min(1),
  amountPoisha: positivePoishaSchema,
  reference: z.string().optional().default(''),
});

const returnSchema = baseCommandSchema.extend({
  cycleId: z.string().min(1),
  advanceId: z.string().min(1),
  returnedAmountPoisha: positivePoishaSchema,
});

export const issueBazarAdvance = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = issueSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'issueBazarAdvance', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const lines = [
      { accountId: Accounts.advanceReceivable(data.memberUid), fundScope: 'meal' as const, side: 'debit' as const, amountPoisha: data.amountPoisha },
      { accountId: Accounts.cashCustodian(actorUid), fundScope: 'meal' as const, side: 'credit' as const, amountPoisha: data.amountPoisha },
    ];
    const [cycleSnap, balMap, summaryState] = await Promise.all([
      tx.get(db().doc(`messes/${data.messId}/billingCycles/${data.cycleId}`)),
      readJournalBalances(tx, db(), data.messId, lines),
      readCycleSummaryState(tx, db(), data.messId, data.cycleId),
    ]);
    if (!cycleSnap.exists || cycleSnap.data()?.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Cycle must be open.');
    }

    const advRef = db().collection(`messes/${data.messId}/bazarAdvances`).doc();
    writeJournalInTransaction(
      tx,
      db(),
      {
        messId: data.messId,
        cycleId: data.cycleId,
        sourceEvent: 'BAZAR_ADVANCE_ISSUED',
        sourceRef: advRef.id,
        actorUid,
        lines,
      },
      balMap,
    );

    tx.set(advRef, {
      id: advRef.id,
      messId: data.messId,
      memberUid: data.memberUid,
      custodianUid: actorUid,
      issuedAmountPoisha: data.amountPoisha,
      reconciledAmountPoisha: 0,
      returnedAmountPoisha: 0,
      status: 'open',
      reference: data.reference,
      createdAtUtc: new Date().toISOString(),
    });
    writeCycleSummaryAndGapAlert(
      tx,
      db(),
      { messId: data.messId, cycleId: data.cycleId, deltaOutstandingAdvancesPoisha: data.amountPoisha },
      summaryState,
    );
    return { advanceId: advRef.id, status: 'open' };
  });
});

export const recordAdvanceReturn = onCall(async (request) => {
  const actorUid = requireAuthUid(request);
  const parsed = returnSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(db(), data.messId, 'recordAdvanceReturn', actorUid, data.idempotencyKey, data, async (tx) => {
    await requireManager(tx, db(), data.messId, actorUid);
    const advRef = db().doc(`messes/${data.messId}/bazarAdvances/${data.advanceId}`);
    const [advSnap, summaryState] = await Promise.all([
      tx.get(advRef),
      readCycleSummaryState(tx, db(), data.messId, data.cycleId),
    ]);
    if (!advSnap.exists) throw new HttpsError('not-found', 'Advance not found.');
    const adv = advSnap.data()!;
    const outstanding =
      (adv.issuedAmountPoisha as number) -
      ((adv.reconciledAmountPoisha as number) ?? 0) -
      ((adv.returnedAmountPoisha as number) ?? 0);
    if (data.returnedAmountPoisha > outstanding) {
      throw new HttpsError('failed-precondition', 'Return exceeds outstanding advance.');
    }

    const lines = [
      { accountId: Accounts.cashCustodian(actorUid), fundScope: 'meal' as const, side: 'debit' as const, amountPoisha: data.returnedAmountPoisha },
      { accountId: Accounts.advanceReceivable(adv.memberUid), fundScope: 'meal' as const, side: 'credit' as const, amountPoisha: data.returnedAmountPoisha },
    ];
    const balMap = await readJournalBalances(tx, db(), data.messId, lines);

    writeJournalInTransaction(
      tx,
      db(),
      {
        messId: data.messId,
        cycleId: data.cycleId,
        sourceEvent: 'BAZAR_ADVANCE_RETURNED',
        sourceRef: data.advanceId,
        actorUid,
        lines,
      },
      balMap,
    );

    const nextReturned = ((adv.returnedAmountPoisha as number) ?? 0) + data.returnedAmountPoisha;
    const nextRemaining = outstanding - data.returnedAmountPoisha;
    tx.set(
      advRef,
      { returnedAmountPoisha: nextReturned, status: nextRemaining === 0 ? 'reconciled' : 'partiallyReconciled' },
      { merge: true },
    );
    writeCycleSummaryAndGapAlert(
      tx,
      db(),
      { messId: data.messId, cycleId: data.cycleId, deltaOutstandingAdvancesPoisha: -data.returnedAmountPoisha },
      summaryState,
    );
    return { advanceId: data.advanceId, remainingPoisha: nextRemaining };
  });
});
