import * as admin from 'firebase-admin';
import { describe, expect, it } from 'vitest';
import { configureSheetsSyncSchema } from '../callables/sheetsSync';
import { CellValue, SheetsTransport, sanitizeSheetCell } from '../services/sheetsClient';
import {
  SHEET_SCHEMAS,
  formatAllCalculationSheetRows,
  formatAuditEventRow,
  formatBillRow,
  formatFoodsCalculationSheetRows,
  formatJournalRow,
  formatMealOrderRow,
  formatMemberViewRow,
  formatSharedBazarRow,
} from '../services/sheetsFormatters';
import { computeCycleSettlementMatrix } from '../services/settlementMatrixEngine';
import { backfillMessToSheets, syncRowToSheets } from '../services/sheetsSyncService';

function createMockFirestore(initialDocs: Record<string, Record<string, unknown>> = {}) {
  const store = new Map<string, Record<string, unknown>>(
    Object.entries(initialDocs).map(([k, v]) => [k, { ...v }]),
  );
  let autoId = 1;

  const makeDocRef = (path: string) => ({
    id: path.split('/').pop() ?? '',
    get: async () => {
      const data = store.get(path);
      return {
        exists: data !== undefined,
        id: path.split('/').pop() ?? '',
        data: () => (data ? { ...data } : undefined),
      };
    },
    set: async (data: Record<string, unknown>, options?: { merge?: boolean }) => {
      const prev = options?.merge ? (store.get(path) ?? {}) : {};
      store.set(path, { ...prev, ...data });
    },
  });

  const makeCollectionRef = (colPath: string) => ({
    add: async (data: Record<string, unknown>) => {
      const id = `log_${autoId++}`;
      const docPath = `${colPath}/${id}`;
      store.set(docPath, { ...data });
      return makeDocRef(docPath);
    },
    get: async () => {
      const prefix = `${colPath}/`;
      const docs = Array.from(store.entries())
        .filter(([k]) => k.startsWith(prefix) && !k.slice(prefix.length).includes('/'))
        .map(([k, v]) => ({
          id: k.slice(prefix.length),
          data: () => ({ ...v }),
        }));
      return { docs };
    },
  });

  return {
    store,
    db: {
      doc: (path: string) => makeDocRef(path),
      collection: (path: string) => makeCollectionRef(path),
    } as unknown as admin.firestore.Firestore,
  };
}

class RecordingTransport implements SheetsTransport {
  public appended: { spreadsheetId: string; sheetName: string; rows: CellValue[][] }[] = [];
  public upserted: { spreadsheetId: string; sheetName: string; keyValue: string; row: CellValue[] }[] = [];
  public shouldFail = false;

  async appendRows(
    spreadsheetId: string,
    sheetName: string,
    _headers: readonly string[],
    rows: CellValue[][],
  ): Promise<void> {
    if (this.shouldFail) throw new Error('Simulated Sheets API outage');
    this.appended.push({ spreadsheetId, sheetName, rows });
  }

  async upsertRowByKey(
    spreadsheetId: string,
    sheetName: string,
    _headers: readonly string[],
    keyValue: string,
    row: CellValue[],
  ): Promise<void> {
    if (this.shouldFail) throw new Error('Simulated Sheets API outage');
    this.upserted.push({ spreadsheetId, sheetName, keyValue, row });
  }
}

describe('Google Sheets sync client & formatters', () => {
  it('escapes formula injection prefixes while keeping finite numbers numeric', () => {
    expect(sanitizeSheetCell('=SUM(A1:A5)')).toBe("'=SUM(A1:A5)");
    expect(sanitizeSheetCell('+100')).toBe("'+100");
    expect(sanitizeSheetCell('-50')).toBe("'-50");
    expect(sanitizeSheetCell('@cmd')).toBe("'@cmd");
    expect(sanitizeSheetCell('Normal Note')).toBe('Normal Note');
    expect(sanitizeSheetCell(2450)).toBe(2450);
    expect(sanitizeSheetCell(true)).toBe(true);
    expect(sanitizeSheetCell(null)).toBe('');
  });

  it('formats all 6 Firestore collections into expected Sheet columns', () => {
    const auditRow = formatAuditEventRow('m1', 'evt_1', {
      createdAtUtc: '2026-12-13T00:00:00Z',
      action: '=EVIL',
      actorUid: 'u_admin',
      entity: 'memberships/u_1',
      journalId: 'j_1',
      reason: 'Approved',
    });
    expect(auditRow).toHaveLength(SHEET_SCHEMAS.Audit_Logs.headers.length);
    expect(auditRow[3]).toBe("'=EVIL");

    const journalRow = formatJournalRow('m1', 'j_1', {
      createdAtUtc: '2026-12-13T00:00:00Z',
      postingCycleId: '2026-12',
      sourceEvent: 'TOPUP_APPROVED',
      actorUid: 'u_manager',
      sourceRef: 'sub_1',
      reason: 'Cash deposit',
      lines: [
        { accountId: 'cash_custodian:u_manager', fundScope: 'meal', side: 'debit', amountPoisha: 150000 },
        { accountId: 'meal_fund:u_rahim', fundScope: 'meal', side: 'credit', amountPoisha: 150000 },
      ],
    });
    expect(journalRow).toHaveLength(SHEET_SCHEMAS.Ledger_Journals.headers.length);
    expect(journalRow[5]).toBe(1500);
    expect(journalRow[6]).toBe(150000);

    const mealRow = formatMealOrderRow('m1', '2026-12', 'u_rahim_2026-12-13_lunch', {
      updatedAtUtc: '2026-12-13T03:00:00Z',
      uid: 'u_rahim',
      dateIso: '2026-12-13',
      slot: 'lunch',
      status: 'scheduled',
      weightUnits: 100,
      guestCount: 2,
      overrideReason: '',
    });
    expect(mealRow).toHaveLength(SHEET_SCHEMAS.Meals.headers.length);
    expect(mealRow[9]).toBe(2);

    const billRow = formatBillRow('m1', '2026-12', 'bill_1', {
      createdAtUtc: '2026-12-13T01:00:00Z',
      title: 'Electricity',
      totalAmountPoisha: 320050,
      servicePeriodLabel: 'Dec 2026',
      dueDateIso: '2026-12-20',
    });
    expect(billRow).toHaveLength(SHEET_SCHEMAS.Bills_Bazar.headers.length);
    expect(billRow[3]).toBe('housingBill');
    expect(billRow[5]).toBe(3200.5);

    const bazarRow = formatSharedBazarRow('m1', 'baz_1', {
      summaryTitle: 'Fish & Rice',
      approvedTotalPoisha: 245000,
      buyerDisplayName: 'Rahim',
      purchaseDateIso: '2026-12-13',
    });
    expect(bazarRow).toHaveLength(SHEET_SCHEMAS.Bills_Bazar.headers.length);
    expect(bazarRow[3]).toBe('sharedBazar');
    expect(bazarRow[5]).toBe(2450);

    const memberRow = formatMemberViewRow('m1', 'u_rahim', {
      cycleId: '2026-12',
      postedMealBalancePoisha: 250000,
      estimatedAvailableMealPoisha: 185000,
      housingDuePoisha: 650000,
      provisionalMealRatePoisha: 6850,
      cycleStatus: 'open',
    });
    expect(memberRow).toHaveLength(SHEET_SCHEMAS.Member_Balances.headers.length);
    expect(memberRow[4]).toBe(2500);
    expect(memberRow[7]).toBe(68.5);
  });
});

describe('Google Sheets sync service & schema validation', () => {
  it('syncs idempotently, skips duplicate hashes, upserts mutations, and logs errors safely', async () => {
    const { store, db } = createMockFirestore({
      'messes/m1': { activeCycleId: '2026-12' },
      'messes/m1/integrations/googleSheets': {
        enabled: true,
        spreadsheetId: '17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0',
        transport: 'sheetsApi',
        streams: { auditEvents: true, meals: true, journals: false },
      },
      'messes/m1/auditEvents/evt_1': {
        action: 'TEST_ACTION',
        actorUid: 'u_admin',
        entity: 'messes/m1',
        createdAtUtc: '2026-12-13T00:00:00Z',
      },
    });
    const transport = new RecordingTransport();

    const row = formatAuditEventRow('m1', 'evt_1', store.get('messes/m1/auditEvents/evt_1')!);
    const first = await syncRowToSheets(
      db,
      {
        messId: 'm1',
        stream: 'auditEvents',
        sheetName: SHEET_SCHEMAS.Audit_Logs.sheetName,
        headers: SHEET_SCHEMAS.Audit_Logs.headers,
        syncKey: 'audit_evt_1',
        keyValue: 'evt_1',
        mode: 'append',
        row,
      },
      transport,
    );
    expect(first).toEqual({ status: 'synced', mode: 'append' });
    expect(transport.appended).toHaveLength(1);

    const dup = await syncRowToSheets(
      db,
      {
        messId: 'm1',
        stream: 'auditEvents',
        sheetName: SHEET_SCHEMAS.Audit_Logs.sheetName,
        headers: SHEET_SCHEMAS.Audit_Logs.headers,
        syncKey: 'audit_evt_1',
        keyValue: 'evt_1',
        mode: 'append',
        row,
      },
      transport,
    );
    expect(dup).toEqual({ status: 'skipped', reason: 'duplicate' });
    expect(transport.appended).toHaveLength(1);

    const disabledStream = await syncRowToSheets(
      db,
      {
        messId: 'm1',
        stream: 'journals',
        sheetName: SHEET_SCHEMAS.Ledger_Journals.sheetName,
        headers: SHEET_SCHEMAS.Ledger_Journals.headers,
        syncKey: 'journal_j1',
        keyValue: 'j1',
        mode: 'append',
        row: formatJournalRow('m1', 'j1', {}),
      },
      transport,
    );
    expect(disabledStream).toEqual({ status: 'skipped', reason: 'stream_disabled' });

    const mealRow1 = formatMealOrderRow('m1', '2026-12', 'order_1', { status: 'scheduled', guestCount: 0 });
    const mealRow2 = formatMealOrderRow('m1', '2026-12', 'order_1', { status: 'scheduled', guestCount: 1 });
    await syncRowToSheets(
      db,
      {
        messId: 'm1',
        stream: 'meals',
        sheetName: SHEET_SCHEMAS.Meals.sheetName,
        headers: SHEET_SCHEMAS.Meals.headers,
        syncKey: 'meal_2026-12_order_1',
        keyValue: 'order_1',
        mode: 'upsert',
        row: mealRow1,
      },
      transport,
    );
    await syncRowToSheets(
      db,
      {
        messId: 'm1',
        stream: 'meals',
        sheetName: SHEET_SCHEMAS.Meals.sheetName,
        headers: SHEET_SCHEMAS.Meals.headers,
        syncKey: 'meal_2026-12_order_1',
        keyValue: 'order_1',
        mode: 'upsert',
        row: mealRow2,
      },
      transport,
    );
    expect(transport.upserted).toHaveLength(2);

    transport.shouldFail = true;
    const failed = await syncRowToSheets(
      db,
      {
        messId: 'm1',
        stream: 'auditEvents',
        sheetName: SHEET_SCHEMAS.Audit_Logs.sheetName,
        headers: SHEET_SCHEMAS.Audit_Logs.headers,
        syncKey: 'audit_evt_fail',
        keyValue: 'evt_fail',
        mode: 'append',
        row: formatAuditEventRow('m1', 'evt_fail', { action: 'FAIL' }),
      },
      transport,
    );
    expect(failed.status).toBe('failed');
    expect(store.get('messes/m1/integrations/googleSheets')?.lastError).toBe('Simulated Sheets API outage');
    const logKeys = Array.from(store.keys()).filter((k) => k.startsWith('messes/m1/sheetsSyncLogs/'));
    expect(logKeys).toHaveLength(1);

    transport.shouldFail = false;
    const backfill = await backfillMessToSheets(db, 'm1', transport);
    expect(backfill.skipped).toBeGreaterThanOrEqual(1);
  });

  it('formats All Calculation and Foods Calculation sheet layouts accurately', () => {
    const matrix = computeCycleSettlementMatrix({
      messId: 'm1',
      cycleId: '2026-12',
      cycleLabel: 'Nov 10 – Dec 10, 2026',
      startDateIso: '2026-11-10',
      endDateIso: '2026-12-10',
      members: [{ uid: 'u1', memberCode: 'EH-001', displayName: 'Ismail', securityDepositPoisha: 250000, foodMinimumPoisha: 250000, mealAdvancePoisha: 225000 }],
      mealOrders: [{ uid: 'u1', dateIso: '2026-11-10', status: 'locked', weightUnits: 100, guestCount: 1 }],
      submissions: [{ uid: 'u1', type: 'depositTopup', status: 'approved', approvedAmountPoisha: 300000 }],
      sharedBazars: [{ id: 'b1', approvedTotalPoisha: 150000 }],
      billAllocations: [{ uid: 'u1', seatRentPoisha: 345000, gasPoisha: 41500, internetPoisha: 12300, electricityPoisha: 33300, khalaBillPoisha: 60000, shareAmountPoisha: 492100, paidAmountPoisha: 0 }],
    });

    const allRows = formatAllCalculationSheetRows(matrix);
    expect(allRows[1][0]).toBe('EH - CODE');
    expect(allRows[2][9]).toBe(4921);

    const foodRows = formatFoodsCalculationSheetRows(matrix);
    expect(foodRows[1][6]).toBe(3000);
    expect(foodRows[1][7]).toBe(1500);
    expect(foodRows[1][8]).toBe(1500);
    expect(foodRows[1][9]).toBe(750);
  });

  it('validates Apps Script webhook URL requirements in configureSheetsSyncSchema', () => {
    expect(() =>
      configureSheetsSyncSchema.parse({
        messId: 'executive_mess_1',
        idempotencyKey: '11111111-1111-4111-8111-111111111111',
        enabled: true,
        spreadsheetId: '17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0',
        transport: 'appsScriptWebhook',
        webhookUrl: '',
      }),
    ).toThrow();

    const ok = configureSheetsSyncSchema.parse({
      messId: 'executive_mess_1',
      idempotencyKey: '11111111-1111-4111-8111-111111111111',
      enabled: true,
      spreadsheetId: '17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0',
      transport: 'appsScriptWebhook',
      webhookUrl: 'https://script.google.com/macros/s/AKfycb/exec',
    });
    expect(ok.transport).toBe('appsScriptWebhook');
  });
});
