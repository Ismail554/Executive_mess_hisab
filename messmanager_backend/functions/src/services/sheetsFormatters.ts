import { createHash } from 'crypto';
import { CellValue, sanitizeSheetCell } from './sheetsClient';
import { CycleSettlementMatrixResult } from './settlementMatrixEngine';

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

export function formatAllCalculationSheetRows(matrix: CycleSettlementMatrixResult): CellValue[][] {
  const rows: CellValue[][] = [
    [`All Calculation (${matrix.cycleLabel})`, '', '', '', '', '', '', '', '', '', '', '', '', ''],
    [
      'EH - CODE',
      'NAME',
      'Seat Rent',
      'Gas',
      'Internet',
      'Electricity',
      'Total Utility',
      'Aunt / Khala Bill',
      'Previous Due',
      'Total Housing',
      'Paid',
      'Due',
      '(U) Paid',
      'FOOD Minimum',
      'Mill ADV',
    ],
  ];

  const foodByUid = new Map(matrix.foodRows.map((f) => [f.uid, f]));
  for (const h of matrix.housingRows) {
    const f = foodByUid.get(h.uid);
    rows.push([
      sanitizeSheetCell(h.memberCode || '-'),
      sanitizeSheetCell(h.displayName),
      poishaToBdt(h.seatRentPoisha),
      poishaToBdt(h.gasPoisha),
      poishaToBdt(h.internetPoisha),
      poishaToBdt(h.electricityPoisha),
      poishaToBdt(h.utilityTotalPoisha),
      poishaToBdt(h.khalaBillPoisha),
      poishaToBdt(h.previousDuePoisha),
      poishaToBdt(h.housingTotalPoisha),
      poishaToBdt(h.housingPaidPoisha),
      poishaToBdt(h.housingDuePoisha),
      poishaToBdt(f?.securityDepositPoisha ?? 0),
      poishaToBdt(f?.foodMinimumPoisha ?? 0),
      poishaToBdt(f?.mealAdvancePoisha ?? 0),
    ]);
  }

  const tot = matrix.housingTotals;
  const advTotal = matrix.foodRows.reduce((s, f) => s + f.mealAdvancePoisha, 0);
  rows.push([
    'Total:',
    `${matrix.housingRows.length} Members`,
    poishaToBdt(tot.seatRentPoisha),
    poishaToBdt(tot.gasPoisha),
    poishaToBdt(tot.internetPoisha),
    poishaToBdt(tot.electricityPoisha),
    poishaToBdt(tot.utilityTotalPoisha),
    poishaToBdt(tot.khalaBillPoisha),
    poishaToBdt(tot.previousDuePoisha),
    poishaToBdt(tot.housingTotalPoisha),
    poishaToBdt(tot.housingPaidPoisha),
    poishaToBdt(tot.housingDuePoisha),
    poishaToBdt(tot.securityDepositPoisha),
    poishaToBdt(tot.foodMinimumPoisha),
    poishaToBdt(advTotal),
  ]);

  if (matrix.memberExits.length > 0) {
    rows.push([]);
    rows.push([
      'EH - CODE',
      'Exited Member',
      '(U) Paid',
      'Return',
      'Due Aunt Bill',
      'Food Due',
      "Other's Due",
      'Total Dues',
      'PAID',
      'Net Settlement (Negative = Refund)',
    ]);
    for (const ex of matrix.memberExits) {
      rows.push([
        'X',
        sanitizeSheetCell(ex.displayName),
        poishaToBdt(ex.securityDepositPoisha),
        poishaToBdt(ex.returnableDepositPoisha),
        poishaToBdt(ex.dueAuntBillPoisha),
        poishaToBdt(ex.foodDuePoisha),
        poishaToBdt(ex.othersDuePoisha),
        poishaToBdt(ex.totalDuesPoisha),
        poishaToBdt(ex.paidPoisha),
        poishaToBdt(ex.netDuePoisha),
      ]);
    }
  }

  return rows;
}

export function formatFoodsCalculationSheetRows(matrix: CycleSettlementMatrixResult): CellValue[][] {
  const rows: CellValue[][] = [
    [
      `Foods Calculation (${matrix.cycleLabel})`,
      matrix.startDateIso && matrix.endDateIso ? `${matrix.startDateIso} to ${matrix.endDateIso}` : '',
      '',
      '',
      '',
      '',
      'Total Taka',
      'Total Bazar',
      'Cash In Hand',
      'Meal Rate',
    ],
    [
      'EH - CODE',
      'NAME',
      'Total Pay',
      'Total Meal',
      'Total Cost',
      'Owed / Due',
      poishaToBdt(matrix.totalTakaPoisha),
      poishaToBdt(matrix.totalBazarPoisha),
      poishaToBdt(matrix.cashInHandPoisha),
      Number(matrix.mealRateExactBdt.toFixed(4)),
    ],
  ];

  for (const row of matrix.foodRows) {
    rows.push([
      sanitizeSheetCell(row.memberCode || '-'),
      sanitizeSheetCell(row.displayName),
      poishaToBdt(row.totalPayPoisha),
      row.totalMeals,
      Number(poishaToBdt(row.totalCostPoisha).toFixed(2)),
      poishaToBdt(row.owedOrDuePoisha),
    ]);
  }

  rows.push([
    'Total:',
    `${matrix.foodRows.length} Members`,
    poishaToBdt(matrix.totalTakaPoisha),
    matrix.totalMeals,
    Number(poishaToBdt(matrix.foodRows.reduce((s, r) => s + r.totalCostPoisha, 0)).toFixed(2)),
    poishaToBdt(matrix.foodRows.reduce((s, r) => s + r.owedOrDuePoisha, 0)),
  ]);

  if (matrix.specialEvents.length > 0) {
    rows.push([]);
    for (const ev of matrix.specialEvents) {
      rows.push([
        'Special Event:',
        sanitizeSheetCell(ev.title),
        sanitizeSheetCell(ev.eventDateIso),
        'Collected:',
        poishaToBdt(ev.totalCollectedPoisha ?? 0),
        'Expense:',
        poishaToBdt(ev.totalExpensePoisha ?? 0),
        'Balance:',
        poishaToBdt(ev.remainingBalancePoisha ?? 0),
      ]);
      rows.push(['Contributor', 'Amount (BDT)', '', 'Expense Item', 'Cost (BDT)']);
      const contribs = ev.contributions ?? [];
      const exps = ev.expenses ?? [];
      const maxLen = Math.max(contribs.length, exps.length);
      for (let i = 0; i < maxLen; i++) {
        const c = contribs[i];
        const e = exps[i];
        rows.push([
          c ? sanitizeSheetCell(c.memberName) : '',
          c ? poishaToBdt(c.amountPoisha) : '',
          '',
          e ? sanitizeSheetCell(e.itemName) : '',
          e ? poishaToBdt(e.amountPoisha) : '',
        ]);
      }
    }
  }

  return rows;
}
