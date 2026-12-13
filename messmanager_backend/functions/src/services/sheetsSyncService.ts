import * as admin from 'firebase-admin';
import {
  AppsScriptWebhookTransport,
  CellValue,
  GoogleSheetsApiTransport,
  SheetsTransport,
} from './sheetsClient';
import {
  SHEET_SCHEMAS,
  computeRowHash,
  formatAllCalculationSheetRows,
  formatAuditEventRow,
  formatBillRow,
  formatFoodsCalculationSheetRows,
  formatJournalRow,
  formatMealOrderRow,
  formatMemberViewRow,
  formatSharedBazarRow,
} from './sheetsFormatters';
import { CycleSettlementMatrixResult } from './settlementMatrixEngine';

export type SheetsStreamKey =
  | 'auditEvents'
  | 'journals'
  | 'meals'
  | 'billsAndBazar'
  | 'memberBalances';

export type SheetsTransportMode = 'sheetsApi' | 'appsScriptWebhook';

export interface GoogleSheetsSyncConfig {
  enabled: boolean;
  spreadsheetId: string;
  transport: SheetsTransportMode;
  webhookUrl?: string;
  streams: Record<SheetsStreamKey, boolean>;
  syncedCount?: number;
  lastSyncedAtUtc?: string;
  lastError?: string | null;
  updatedAtUtc?: string;
  updatedBy?: string;
}

export const DEFAULT_SHEETS_STREAMS: Record<SheetsStreamKey, boolean> = {
  auditEvents: true,
  journals: true,
  meals: true,
  billsAndBazar: true,
  memberBalances: true,
};

export interface SyncRowParams {
  messId: string;
  stream: SheetsStreamKey;
  sheetName: string;
  headers: readonly string[];
  syncKey: string;
  keyValue: string;
  mode: 'append' | 'upsert';
  row: CellValue[];
}

export type SyncRowOutcome =
  | { status: 'synced'; mode: 'append' | 'upsert' }
  | { status: 'skipped'; reason: 'not_configured' | 'disabled' | 'stream_disabled' | 'duplicate' }
  | { status: 'failed'; error: string };

export function buildSheetsTransport(config: GoogleSheetsSyncConfig): SheetsTransport {
  if (config.transport === 'appsScriptWebhook') {
    if (!config.webhookUrl) {
      throw new Error('Apps Script webhookUrl is required when transport is appsScriptWebhook.');
    }
    return new AppsScriptWebhookTransport(config.webhookUrl, process.env.SHEETS_WEBHOOK_SECRET);
  }
  return new GoogleSheetsApiTransport();
}

/**
 * Syncs a single formatted Firestore document row to Google Sheets idempotently.
 * Never throws so background triggers never fail primary financial writes.
 */
export async function syncRowToSheets(
  db: admin.firestore.Firestore,
  params: SyncRowParams,
  transportOverride?: SheetsTransport,
): Promise<SyncRowOutcome> {
  const integrationRef = db.doc(`messes/${params.messId}/integrations/googleSheets`);
  try {
    const configSnap = await integrationRef.get();
    if (!configSnap.exists) {
      return { status: 'skipped', reason: 'not_configured' };
    }

    const config = configSnap.data() as Partial<GoogleSheetsSyncConfig>;
    if (!config.enabled || !config.spreadsheetId?.trim()) {
      return { status: 'skipped', reason: 'disabled' };
    }

    const streamEnabled = config.streams?.[params.stream] ?? true;
    if (!streamEnabled) {
      return { status: 'skipped', reason: 'stream_disabled' };
    }

    const rowHash = computeRowHash(params.row);
    const stateRef = db.doc(`messes/${params.messId}/sheetsSyncState/${params.syncKey}`);
    const stateSnap = await stateRef.get();
    if (stateSnap.exists && stateSnap.data()?.docHash === rowHash) {
      return { status: 'skipped', reason: 'duplicate' };
    }

    const transport =
      transportOverride ??
      buildSheetsTransport({
        enabled: true,
        spreadsheetId: config.spreadsheetId.trim(),
        transport: config.transport ?? 'sheetsApi',
        webhookUrl: config.webhookUrl,
        streams: { ...DEFAULT_SHEETS_STREAMS, ...(config.streams ?? {}) },
      });

    if (params.mode === 'upsert') {
      await transport.upsertRowByKey(
        config.spreadsheetId.trim(),
        params.sheetName,
        params.headers,
        params.keyValue,
        params.row,
      );
    } else {
      await transport.appendRows(
        config.spreadsheetId.trim(),
        params.sheetName,
        params.headers,
        [params.row],
      );
    }

    const nowIso = new Date().toISOString();
    await Promise.all([
      stateRef.set({
        syncKey: params.syncKey,
        sheetName: params.sheetName,
        docHash: rowHash,
        syncedAtUtc: nowIso,
      }),
      integrationRef.set(
        {
          syncedCount: admin.firestore.FieldValue.increment(1),
          lastSyncedAtUtc: nowIso,
          lastError: null,
        },
        { merge: true },
      ),
    ]);

    return { status: 'synced', mode: params.mode };
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    const nowIso = new Date().toISOString();
    await Promise.allSettled([
      integrationRef.set({ lastError: message, updatedAtUtc: nowIso }, { merge: true }),
      db.collection(`messes/${params.messId}/sheetsSyncLogs`).add({
        syncKey: params.syncKey,
        sheetName: params.sheetName,
        status: 'failed',
        error: message,
        createdAtUtc: nowIso,
      }),
    ]);
    return { status: 'failed', error: message };
  }
}

export async function backfillMessToSheets(
  db: admin.firestore.Firestore,
  messId: string,
  transportOverride?: SheetsTransport,
): Promise<{ synced: number; skipped: number; failed: number }> {
  const messSnap = await db.doc(`messes/${messId}`).get();
  const activeCycleId = (messSnap.data()?.activeCycleId as string | undefined) ?? '';

  const jobs: SyncRowParams[] = [];

  const [auditSnap, journalSnap, bazarSnap, memberSnap] = await Promise.all([
    db.collection(`messes/${messId}/auditEvents`).get(),
    db.collection(`messes/${messId}/journals`).get(),
    db.collection(`messes/${messId}/sharedBazarViews`).get(),
    db.collection(`messes/${messId}/memberViews`).get(),
  ]);

  for (const docSnap of auditSnap.docs) {
    jobs.push({
      messId,
      stream: 'auditEvents',
      sheetName: SHEET_SCHEMAS.Audit_Logs.sheetName,
      headers: SHEET_SCHEMAS.Audit_Logs.headers,
      syncKey: `audit_${docSnap.id}`,
      keyValue: docSnap.id,
      mode: 'append',
      row: formatAuditEventRow(messId, docSnap.id, docSnap.data()),
    });
  }

  for (const docSnap of journalSnap.docs) {
    jobs.push({
      messId,
      stream: 'journals',
      sheetName: SHEET_SCHEMAS.Ledger_Journals.sheetName,
      headers: SHEET_SCHEMAS.Ledger_Journals.headers,
      syncKey: `journal_${docSnap.id}`,
      keyValue: docSnap.id,
      mode: 'append',
      row: formatJournalRow(messId, docSnap.id, docSnap.data()),
    });
  }

  for (const docSnap of bazarSnap.docs) {
    jobs.push({
      messId,
      stream: 'billsAndBazar',
      sheetName: SHEET_SCHEMAS.Bills_Bazar.sheetName,
      headers: SHEET_SCHEMAS.Bills_Bazar.headers,
      syncKey: `bazar_${docSnap.id}`,
      keyValue: docSnap.id,
      mode: 'upsert',
      row: formatSharedBazarRow(messId, docSnap.id, docSnap.data()),
    });
  }

  for (const docSnap of memberSnap.docs) {
    jobs.push({
      messId,
      stream: 'memberBalances',
      sheetName: SHEET_SCHEMAS.Member_Balances.sheetName,
      headers: SHEET_SCHEMAS.Member_Balances.headers,
      syncKey: `member_${docSnap.id}`,
      keyValue: docSnap.id,
      mode: 'upsert',
      row: formatMemberViewRow(messId, docSnap.id, docSnap.data()),
    });
  }

  if (activeCycleId) {
    const [mealsSnap, billsSnap] = await Promise.all([
      db.collection(`messes/${messId}/billingCycles/${activeCycleId}/mealOrders`).get(),
      db.collection(`messes/${messId}/billingCycles/${activeCycleId}/bills`).get(),
    ]);

    for (const docSnap of mealsSnap.docs) {
      jobs.push({
        messId,
        stream: 'meals',
        sheetName: SHEET_SCHEMAS.Meals.sheetName,
        headers: SHEET_SCHEMAS.Meals.headers,
        syncKey: `meal_${activeCycleId}_${docSnap.id}`,
        keyValue: docSnap.id,
        mode: 'upsert',
        row: formatMealOrderRow(messId, activeCycleId, docSnap.id, docSnap.data()),
      });
    }

    for (const docSnap of billsSnap.docs) {
      jobs.push({
        messId,
        stream: 'billsAndBazar',
        sheetName: SHEET_SCHEMAS.Bills_Bazar.sheetName,
        headers: SHEET_SCHEMAS.Bills_Bazar.headers,
        syncKey: `bill_${activeCycleId}_${docSnap.id}`,
        keyValue: docSnap.id,
        mode: 'append',
        row: formatBillRow(messId, activeCycleId, docSnap.id, docSnap.data()),
      });
    }
  }

  const summary = { synced: 0, skipped: 0, failed: 0 };
  for (const job of jobs) {
    const outcome = await syncRowToSheets(db, job, transportOverride);
    if (outcome.status === 'synced') summary.synced += 1;
    else if (outcome.status === 'skipped') summary.skipped += 1;
    else summary.failed += 1;
  }

  await syncCalculationSheetsToSheets(db, messId, activeCycleId, transportOverride);

  return summary;
}

export async function syncCalculationSheetsToSheets(
  db: admin.firestore.Firestore,
  messId: string,
  cycleId: string,
  transportOverride?: SheetsTransport,
): Promise<{ updated: boolean }> {
  const integrationSnap = await db.doc(`messes/${messId}/integrations/googleSheets`).get();
  if (!integrationSnap.exists) return { updated: false };
  const config = integrationSnap.data() as Partial<GoogleSheetsSyncConfig>;
  if (!config.enabled || !config.spreadsheetId?.trim()) return { updated: false };

  const effectiveCycle = cycleId || '2026-12';
  const matrixSnap = await db
    .doc(`messes/${messId}/billingCycles/${effectiveCycle}/settlementMatrix/current`)
    .get();
  if (!matrixSnap.exists) return { updated: false };

  const matrix = matrixSnap.data() as CycleSettlementMatrixResult;
  const transport =
    transportOverride ??
    buildSheetsTransport({
      enabled: true,
      spreadsheetId: config.spreadsheetId.trim(),
      transport: config.transport ?? 'sheetsApi',
      webhookUrl: config.webhookUrl,
      streams: { ...DEFAULT_SHEETS_STREAMS, ...(config.streams ?? {}) },
    });

  if (!transport.replaceSheetValues) return { updated: false };

  await transport.replaceSheetValues(
    config.spreadsheetId.trim(),
    'All Calculation',
    formatAllCalculationSheetRows(matrix),
  );
  await transport.replaceSheetValues(
    config.spreadsheetId.trim(),
    'Foods Calculation',
    formatFoodsCalculationSheetRows(matrix),
  );
  return { updated: true };
}
