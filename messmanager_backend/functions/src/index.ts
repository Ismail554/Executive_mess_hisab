import * as admin from 'firebase-admin';

if (!admin.apps.length) {
  admin.initializeApp();
}

export { scheduleMeal, overrideMealPostCutoff } from './callables/meals';
export {
  submitDepositTopup,
  submitHousingPayment,
  submitBazarInvoice,
  reviewBazarInvoice,
  reviewSubmission,
} from './callables/submissions';
export { issueBazarAdvance, recordAdvanceReturn } from './callables/advances';
export { createHousingBill } from './callables/housingAndBills';
export {
  requestRefundOrCarryForward,
  processRefundPayout,
  recordCashReconciliation,
  initiateHandover,
  transitionBillingCycle,
} from './callables/refundsAndCycle';
export { createNotice, createDispute, updateMonthlyTarget } from './callables/household';
export {
  provisionMemberAccount,
  updateMembershipPermissions,
  createMessAndCycle,
  createPolicyVersion,
  acknowledgeFinancialAlert,
} from './callables/admin';
export { configureGoogleSheetsSync, triggerGoogleSheetsBackfill } from './callables/sheetsSync';
export {
  getCycleSettlementMatrix,
  recordMemberExitSettlement,
  createSpecialEvent,
  recordSpecialEventEntry,
} from './callables/settlementAndEvents';
export {
  onAuditEventCreatedForSheets,
  onJournalCreatedForSheets,
  onMealOrderWrittenForSheets,
  onBillCreatedForSheets,
  onSharedBazarWrittenForSheets,
  onMemberViewWrittenForSheets,
} from './triggers/sheetsSyncTriggers';
