import * as admin from 'firebase-admin';
import { onDocumentCreated, onDocumentWritten } from 'firebase-functions/v2/firestore';
import {
  SHEET_SCHEMAS,
  formatAuditEventRow,
  formatBillRow,
  formatJournalRow,
  formatMealOrderRow,
  formatMemberViewRow,
  formatSharedBazarRow,
} from '../services/sheetsFormatters';
import { syncRowToSheets } from '../services/sheetsSyncService';

const db = () => admin.firestore();

export const onAuditEventCreatedForSheets = onDocumentCreated(
  'messes/{messId}/auditEvents/{eventId}',
  async (event) => {
    const data = event.data?.data();
    if (!data) return;
    const { messId, eventId } = event.params;
    await syncRowToSheets(db(), {
      messId,
      stream: 'auditEvents',
      sheetName: SHEET_SCHEMAS.Audit_Logs.sheetName,
      headers: SHEET_SCHEMAS.Audit_Logs.headers,
      syncKey: `audit_${eventId}`,
      keyValue: eventId,
      mode: 'append',
      row: formatAuditEventRow(messId, eventId, data),
    });
  },
);

export const onJournalCreatedForSheets = onDocumentCreated(
  'messes/{messId}/journals/{journalId}',
  async (event) => {
    const data = event.data?.data();
    if (!data) return;
    const { messId, journalId } = event.params;
    await syncRowToSheets(db(), {
      messId,
      stream: 'journals',
      sheetName: SHEET_SCHEMAS.Ledger_Journals.sheetName,
      headers: SHEET_SCHEMAS.Ledger_Journals.headers,
      syncKey: `journal_${journalId}`,
      keyValue: journalId,
      mode: 'append',
      row: formatJournalRow(messId, journalId, data),
    });
  },
);

export const onMealOrderWrittenForSheets = onDocumentWritten(
  'messes/{messId}/billingCycles/{cycleId}/mealOrders/{orderId}',
  async (event) => {
    const after = event.data?.after;
    if (!after?.exists) return;
    const data = after.data();
    if (!data) return;
    const { messId, cycleId, orderId } = event.params;
    await syncRowToSheets(db(), {
      messId,
      stream: 'meals',
      sheetName: SHEET_SCHEMAS.Meals.sheetName,
      headers: SHEET_SCHEMAS.Meals.headers,
      syncKey: `meal_${cycleId}_${orderId}`,
      keyValue: orderId,
      mode: 'upsert',
      row: formatMealOrderRow(messId, cycleId, orderId, data),
    });
  },
);

export const onBillCreatedForSheets = onDocumentCreated(
  'messes/{messId}/billingCycles/{cycleId}/bills/{billId}',
  async (event) => {
    const data = event.data?.data();
    if (!data) return;
    const { messId, cycleId, billId } = event.params;
    await syncRowToSheets(db(), {
      messId,
      stream: 'billsAndBazar',
      sheetName: SHEET_SCHEMAS.Bills_Bazar.sheetName,
      headers: SHEET_SCHEMAS.Bills_Bazar.headers,
      syncKey: `bill_${cycleId}_${billId}`,
      keyValue: billId,
      mode: 'append',
      row: formatBillRow(messId, cycleId, billId, data),
    });
  },
);

export const onSharedBazarWrittenForSheets = onDocumentWritten(
  'messes/{messId}/sharedBazarViews/{purchaseId}',
  async (event) => {
    const after = event.data?.after;
    if (!after?.exists) return;
    const data = after.data();
    if (!data) return;
    const { messId, purchaseId } = event.params;
    await syncRowToSheets(db(), {
      messId,
      stream: 'billsAndBazar',
      sheetName: SHEET_SCHEMAS.Bills_Bazar.sheetName,
      headers: SHEET_SCHEMAS.Bills_Bazar.headers,
      syncKey: `bazar_${purchaseId}`,
      keyValue: purchaseId,
      mode: 'upsert',
      row: formatSharedBazarRow(messId, purchaseId, data),
    });
  },
);

export const onMemberViewWrittenForSheets = onDocumentWritten(
  'messes/{messId}/memberViews/{uid}',
  async (event) => {
    const after = event.data?.after;
    if (!after?.exists) return;
    const data = after.data();
    if (!data) return;
    const { messId, uid } = event.params;
    await syncRowToSheets(db(), {
      messId,
      stream: 'memberBalances',
      sheetName: SHEET_SCHEMAS.Member_Balances.sheetName,
      headers: SHEET_SCHEMAS.Member_Balances.headers,
      syncKey: `member_${uid}`,
      keyValue: uid,
      mode: 'upsert',
      row: formatMemberViewRow(messId, uid, data),
    });
  },
);
