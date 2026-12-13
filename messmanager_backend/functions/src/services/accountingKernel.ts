import * as admin from 'firebase-admin';
import { HttpsError } from 'firebase-functions/v2/https';
import { JournalLine } from '../types/domain';

export interface CycleSummarySnapshotState {
  prevSummary: Record<string, unknown>;
  prevAlertExists: boolean;
  prevGap: number;
  prevAcknowledged: boolean;
  prevAlertCreatedAt?: string;
}

export function validateBalancedJournal(lines: JournalLine[]): void {
  if (lines.length < 2) {
    throw new HttpsError('invalid-argument', 'Journal must contain at least 2 lines.');
  }

  let totalDebit = 0;
  let totalCredit = 0;
  let touchesMeal = false;
  let touchesHousing = false;

  for (const line of lines) {
    if (!Number.isInteger(line.amountPoisha) || line.amountPoisha <= 0) {
      throw new HttpsError('invalid-argument', 'Journal line amount must be a positive integer in poisha.');
    }
    if (line.side === 'debit') {
      totalDebit += line.amountPoisha;
    } else {
      totalCredit += line.amountPoisha;
    }
    if (line.fundScope === 'meal') touchesMeal = true;
    if (line.fundScope === 'housing') touchesHousing = true;
  }

  if (totalDebit !== totalCredit) {
    throw new HttpsError('failed-precondition', `Unbalanced journal: debit=${totalDebit}, credit=${totalCredit}`);
  }
  if (touchesMeal && touchesHousing) {
    throw new HttpsError('failed-precondition', 'Meal and housing funds cannot be offset in one journal.');
  }
}

export function computeCollectionGap(netCashCollectionPoisha: number, approvedBazarExpensePoisha: number): number {
  return netCashCollectionPoisha - approvedBazarExpensePoisha;
}

export async function readJournalBalances(
  tx: admin.firestore.Transaction,
  db: admin.firestore.Firestore,
  messId: string,
  lines: JournalLine[],
): Promise<Map<string, number>> {
  validateBalancedJournal(lines);
  const uniqueAccounts = Array.from(new Set(lines.map((l) => l.accountId)));
  const balanceRefs = uniqueAccounts.map((acc) => db.doc(`messes/${messId}/accountBalances/${acc}`));
  const balanceSnaps = await Promise.all(balanceRefs.map((ref) => tx.get(ref)));

  const currentBalances = new Map<string, number>();
  uniqueAccounts.forEach((acc, idx) => {
    const snap = balanceSnaps[idx];
    const current = snap.exists ? ((snap.data()?.balancePoisha as number) ?? 0) : 0;
    currentBalances.set(acc, current);
  });
  return currentBalances;
}

export function writeJournalInTransaction(
  tx: admin.firestore.Transaction,
  db: admin.firestore.Firestore,
  params: {
    messId: string;
    cycleId: string;
    sourceEvent: string;
    sourceRef: string;
    actorUid: string;
    reason?: string;
    lines: JournalLine[];
  },
  currentBalances: Map<string, number>,
): string {
  validateBalancedJournal(params.lines);
  const updatedBalances = new Map<string, number>(currentBalances);

  for (const line of params.lines) {
    const prev = updatedBalances.get(line.accountId) ?? 0;
    const delta = line.side === 'credit' ? line.amountPoisha : -line.amountPoisha;
    updatedBalances.set(line.accountId, prev + delta);
  }

  const nowIso = new Date().toISOString();
  const journalRef = db.collection(`messes/${params.messId}/journals`).doc();
  tx.set(journalRef, {
    messId: params.messId,
    postingCycleId: params.cycleId,
    sourceEvent: params.sourceEvent,
    sourceRef: params.sourceRef,
    actorUid: params.actorUid,
    reason: params.reason ?? '',
    lines: params.lines,
    createdAtUtc: nowIso,
  });

  for (const [acc, balancePoisha] of updatedBalances.entries()) {
    tx.set(
      db.doc(`messes/${params.messId}/accountBalances/${acc}`),
      { accountId: acc, balancePoisha, updatedAtUtc: nowIso },
      { merge: true },
    );
  }

  const auditRef = db.collection(`messes/${params.messId}/auditEvents`).doc();
  tx.set(auditRef, {
    actorUid: params.actorUid,
    action: params.sourceEvent,
    entity: params.sourceRef,
    reason: params.reason ?? '',
    journalId: journalRef.id,
    createdAtUtc: nowIso,
  });

  return journalRef.id;
}

export async function readCycleSummaryState(
  tx: admin.firestore.Transaction,
  db: admin.firestore.Firestore,
  messId: string,
  cycleId: string,
): Promise<CycleSummarySnapshotState> {
  const summaryRef = db.doc(`messes/${messId}/billingCycles/${cycleId}/financialSummary/current`);
  const alertRef = db.doc(`messes/${messId}/financialAlerts/collection_gap_${cycleId}`);
  const [summarySnap, alertSnap] = await Promise.all([tx.get(summaryRef), tx.get(alertRef)]);

  return {
    prevSummary: summarySnap.exists ? (summarySnap.data() ?? {}) : {},
    prevAlertExists: alertSnap.exists,
    prevGap: alertSnap.exists ? ((alertSnap.data()?.deltaPoisha as number) ?? 0) : 0,
    prevAcknowledged: alertSnap.exists ? Boolean(alertSnap.data()?.isAcknowledged) : false,
    prevAlertCreatedAt: alertSnap.exists ? (alertSnap.data()?.createdAtUtc as string | undefined) : undefined,
  };
}

export function writeCycleSummaryAndGapAlert(
  tx: admin.firestore.Transaction,
  db: admin.firestore.Firestore,
  params: {
    messId: string;
    cycleId: string;
    deltaApprovedExpensePoisha?: number;
    deltaCashCollectionPoisha?: number;
    deltaPersonalCreditsPoisha?: number;
    deltaOutstandingAdvancesPoisha?: number;
    deltaDiscrepancyPoisha?: number;
    deltaPendingCount?: number;
  },
  state: CycleSummarySnapshotState,
): void {
  const prev = state.prevSummary;
  const approvedBazarExpensePoisha =
    ((prev.approvedBazarExpensePoisha as number) ?? 0) + (params.deltaApprovedExpensePoisha ?? 0);
  const netCashCollectionPoisha =
    ((prev.netCashCollectionPoisha as number) ?? 0) + (params.deltaCashCollectionPoisha ?? 0);
  const personalBazarCreditsPoisha =
    ((prev.personalBazarCreditsPoisha as number) ?? 0) + (params.deltaPersonalCreditsPoisha ?? 0);
  const outstandingAdvancesPoisha =
    ((prev.outstandingAdvancesPoisha as number) ?? 0) + (params.deltaOutstandingAdvancesPoisha ?? 0);
  const reconciliationDiscrepancyPoisha =
    ((prev.reconciliationDiscrepancyPoisha as number) ?? 0) + (params.deltaDiscrepancyPoisha ?? 0);
  const pendingSubmissionsCount = Math.max(
    0,
    ((prev.pendingSubmissionsCount as number) ?? 0) + (params.deltaPendingCount ?? 0),
  );
  const collectionGapPoisha = computeCollectionGap(netCashCollectionPoisha, approvedBazarExpensePoisha);
  const nowIso = new Date().toISOString();

  const summaryRef = db.doc(`messes/${params.messId}/billingCycles/${params.cycleId}/financialSummary/current`);
  tx.set(
    summaryRef,
    {
      messId: params.messId,
      cycleId: params.cycleId,
      cycleStatus: prev.cycleStatus ?? 'open',
      approvedBazarExpensePoisha,
      netCashCollectionPoisha,
      personalBazarCreditsPoisha,
      collectionGapPoisha,
      reconciliationDiscrepancyPoisha,
      outstandingAdvancesPoisha,
      pendingSubmissionsCount,
      monthlyTargetPoisha: prev.monthlyTargetPoisha ?? 0,
      updatedAtUtc: nowIso,
    },
    { merge: true },
  );

  const alertRef = db.doc(`messes/${params.messId}/financialAlerts/collection_gap_${params.cycleId}`);
  if (collectionGapPoisha !== 0) {
    tx.set(
      alertRef,
      {
        id: alertRef.id,
        messId: params.messId,
        cycleId: params.cycleId,
        kind: 'collectionGap',
        deltaPoisha: collectionGapPoisha,
        isAcknowledged: state.prevGap === collectionGapPoisha ? state.prevAcknowledged : false,
        resolved: false,
        updatedAtUtc: nowIso,
        createdAtUtc: state.prevAlertCreatedAt ?? nowIso,
      },
      { merge: true },
    );
    if (state.prevGap !== collectionGapPoisha) {
      const outboxRef = db.doc(
        `messes/${params.messId}/notificationOutbox/gap_${params.cycleId}_${collectionGapPoisha}`,
      );
      tx.set(
        outboxRef,
        { kind: 'collectionGap', cycleId: params.cycleId, deltaPoisha: collectionGapPoisha, createdAtUtc: nowIso },
        { merge: true },
      );
    }
  } else if (state.prevAlertExists) {
    tx.set(alertRef, { deltaPoisha: 0, resolved: true, updatedAtUtc: nowIso }, { merge: true });
  }
}
