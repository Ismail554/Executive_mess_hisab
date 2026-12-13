import { createHash } from 'crypto';
import { CellValue, sanitizeSheetCell } from './sheetsClient';

export const SHEET_SCHEMAS = {
  Audit_Logs: {
    sheetName: 'Audit_Logs',
    headers: [
      'EventId',
      'TimestampUtc',
      'MessId',
      'Action',
      'ActorUid',
      'Entity',
      'JournalId',
      'Reason',
    ],
  },
  Ledger_Journals: {
    sheetName: 'Ledger_Journals',
    headers: [
      'JournalId',
      'TimestampUtc',
      'MessId',
      'CycleId',
      'SourceEvent',
      'TotalAmountBdt',
      'TotalAmountPoisha',
      'ActorUid',
      'SourceRef',
      'LinesJson',
      'Reason',
    ],
  },
  Meals: {
    sheetName: 'Meals',
    headers: [
      'OrderId',
      'UpdatedAtUtc',
      'MessId',
      'CycleId',
      'MemberUid',
      'DateIso',
      'Slot',
      'Status',
      'WeightUnits',
      'GuestCount',
      'OverrideReason',
    ],
  },
  Bills_Bazar: {
    sheetName: 'Bills_Bazar',
    headers: [
      'RecordId',
      'TimestampUtc',
      'MessId',
      'Kind',
      'Title',
      'AmountBdt',
      'AmountPoisha',
      'ActorOrBuyer',
      'DateOrDueIso',
      'StatusOrCycle',
    ],
  },
  Member_Balances: {
    sheetName: 'Member_Balances',
    headers: [
      'Uid',
      'UpdatedAtUtc',
      'MessId',
      'CycleId',
      'PostedMealBalBdt',
      'EstAvailableMealBdt',
      'HousingDueBdt',
      'ProvisionalMealRateBdt',
      'CycleStatus',
    ],
  },
} as const;

export function poishaToBdt(poisha: unknown): number {
  const numeric = typeof poisha === 'number' ? poisha : Number(poisha ?? 0);
  if (!Number.isFinite(numeric)) return 0;
  return Math.round(numeric) / 100;
}

export function formatAuditEventRow(
  messId: string,
  eventId: string,
  data: Record<string, unknown>,
): CellValue[] {
  return [
    sanitizeSheetCell(eventId),
    sanitizeSheetCell(data.createdAtUtc ?? ''),
    sanitizeSheetCell(messId),
    sanitizeSheetCell(data.action ?? ''),
    sanitizeSheetCell(data.actorUid ?? ''),
    sanitizeSheetCell(data.entity ?? ''),
    sanitizeSheetCell(data.journalId ?? ''),
    sanitizeSheetCell(data.reason ?? ''),
  ];
}

export function formatJournalRow(
  messId: string,
  journalId: string,
  data: Record<string, unknown>,
): CellValue[] {
  const rawLines = Array.isArray(data.lines) ? data.lines : [];
  const totalPoisha = rawLines.reduce((sum, line) => {
    if (typeof line !== 'object' || line === null) return sum;
    const item = line as { side?: unknown; amountPoisha?: unknown };
    return item.side === 'debit' && typeof item.amountPoisha === 'number'
      ? sum + item.amountPoisha
      : sum;
  }, 0);

  return [
    sanitizeSheetCell(journalId),
    sanitizeSheetCell(data.createdAtUtc ?? ''),
    sanitizeSheetCell(messId),
    sanitizeSheetCell(data.postingCycleId ?? ''),
    sanitizeSheetCell(data.sourceEvent ?? ''),
    sanitizeSheetCell(poishaToBdt(totalPoisha)),
    sanitizeSheetCell(totalPoisha),
    sanitizeSheetCell(data.actorUid ?? ''),
    sanitizeSheetCell(data.sourceRef ?? ''),
    sanitizeSheetCell(JSON.stringify(rawLines)),
    sanitizeSheetCell(data.reason ?? ''),
  ];
}

export function formatMealOrderRow(
  messId: string,
  cycleId: string,
  orderId: string,
  data: Record<string, unknown>,
): CellValue[] {
  return [
    sanitizeSheetCell(orderId),
    sanitizeSheetCell(data.updatedAtUtc ?? ''),
    sanitizeSheetCell(messId),
    sanitizeSheetCell(data.cycleId ?? cycleId),
    sanitizeSheetCell(data.uid ?? ''),
    sanitizeSheetCell(data.dateIso ?? ''),
    sanitizeSheetCell(data.slot ?? ''),
    sanitizeSheetCell(data.status ?? ''),
    sanitizeSheetCell(typeof data.weightUnits === 'number' ? data.weightUnits : 0),
    sanitizeSheetCell(typeof data.guestCount === 'number' ? data.guestCount : 0),
    sanitizeSheetCell(data.overrideReason ?? ''),
  ];
}

export function formatBillRow(
  messId: string,
  cycleId: string,
  billId: string,
  data: Record<string, unknown>,
): CellValue[] {
  const poisha = typeof data.totalAmountPoisha === 'number' ? data.totalAmountPoisha : 0;
  return [
    sanitizeSheetCell(billId),
    sanitizeSheetCell(data.createdAtUtc ?? ''),
    sanitizeSheetCell(messId),
    sanitizeSheetCell('housingBill'),
    sanitizeSheetCell(data.title ?? ''),
    sanitizeSheetCell(poishaToBdt(poisha)),
    sanitizeSheetCell(poisha),
    sanitizeSheetCell(data.servicePeriodLabel ?? ''),
    sanitizeSheetCell(data.dueDateIso ?? ''),
    sanitizeSheetCell(cycleId),
  ];
}

export function formatSharedBazarRow(
  messId: string,
  purchaseId: string,
  data: Record<string, unknown>,
): CellValue[] {
  const poisha = typeof data.approvedTotalPoisha === 'number' ? data.approvedTotalPoisha : 0;
  return [
    sanitizeSheetCell(purchaseId),
    sanitizeSheetCell(data.updatedAtUtc ?? data.purchaseDateIso ?? ''),
    sanitizeSheetCell(messId),
    sanitizeSheetCell('sharedBazar'),
    sanitizeSheetCell(data.summaryTitle ?? ''),
    sanitizeSheetCell(poishaToBdt(poisha)),
    sanitizeSheetCell(poisha),
    sanitizeSheetCell(data.buyerDisplayName ?? ''),
    sanitizeSheetCell(data.purchaseDateIso ?? ''),
    sanitizeSheetCell('approved'),
  ];
}

export function formatMemberViewRow(
  messId: string,
  uid: string,
  data: Record<string, unknown>,
): CellValue[] {
  return [
    sanitizeSheetCell(uid),
    sanitizeSheetCell(data.updatedAtUtc ?? ''),
    sanitizeSheetCell(messId),
    sanitizeSheetCell(data.cycleId ?? ''),
    sanitizeSheetCell(poishaToBdt(data.postedMealBalancePoisha)),
    sanitizeSheetCell(poishaToBdt(data.estimatedAvailableMealPoisha)),
    sanitizeSheetCell(poishaToBdt(data.housingDuePoisha)),
    sanitizeSheetCell(poishaToBdt(data.provisionalMealRatePoisha)),
    sanitizeSheetCell(data.cycleStatus ?? ''),
  ];
}

export function computeRowHash(row: readonly CellValue[]): string {
  return createHash('sha256').update(JSON.stringify(row)).digest('hex');
}
