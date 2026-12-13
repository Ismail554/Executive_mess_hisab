/// Centralized 2nd-gen Callable Cloud Function names for authoritative V4 mutations.
abstract final class CallableFunctions {
  static const String scheduleMeal = 'scheduleMeal';
  static const String overrideMealPostCutoff = 'overrideMealPostCutoff';
  static const String submitDepositTopup = 'submitDepositTopup';
  static const String submitBazarInvoice = 'submitBazarInvoice';
  static const String reviewBazarInvoice = 'reviewBazarInvoice';
  static const String issueBazarAdvance = 'issueBazarAdvance';
  static const String recordAdvanceReturn = 'recordAdvanceReturn';
  static const String submitHousingPayment = 'submitHousingPayment';
  static const String requestRefundOrCarryForward = 'requestRefundOrCarryForward';
  static const String recordCashReconciliation = 'recordCashReconciliation';
  static const String initiateHandover = 'initiateHandover';
  static const String transitionBillingCycle = 'transitionBillingCycle';
  static const String createHousingBill = 'createHousingBill';
  static const String getCycleSettlementMatrix = 'getCycleSettlementMatrix';
  static const String recordMemberExitSettlement = 'recordMemberExitSettlement';
  static const String createSpecialEvent = 'createSpecialEvent';
  static const String recordSpecialEventEntry = 'recordSpecialEventEntry';
}
