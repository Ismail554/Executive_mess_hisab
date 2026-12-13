/// Exact V4 Firestore collection and document paths (read-only client scopes).
abstract final class FirestorePaths {
  static String userDoc(String uid) => 'users/$uid';
  static String messDoc(String messId) => 'messes/$messId';
  static String membershipDoc(String messId, String uid) => 'messes/$messId/memberships/$uid';
  static String membershipsCol(String messId) => 'messes/$messId/memberships';
  static String memberViewDoc(String messId, String uid) => 'messes/$messId/memberViews/$uid';
  static String mealPreferenceDoc(String messId, String uid) => 'messes/$messId/mealPreferences/$uid';
  static String memberExitsCol(String messId) => 'messes/$messId/memberExits';
  static String specialEventsCol(String messId) => 'messes/$messId/specialEvents';

  static String sharedBazarViewsCol(String messId) => 'messes/$messId/sharedBazarViews';
  static String bazarAdvancesCol(String messId) => 'messes/$messId/bazarAdvances';
  static String refundRequestsCol(String messId) => 'messes/$messId/refundRequests';
  static String financialAlertsCol(String messId) => 'messes/$messId/financialAlerts';
  static String reconciliationsCol(String messId) => 'messes/$messId/reconciliations';
  static String handoversCol(String messId) => 'messes/$messId/handovers';
  static String dutiesCol(String messId) => 'messes/$messId/duties';
  static String noticesCol(String messId) => 'messes/$messId/notices';
  static String disputesCol(String messId) => 'messes/$messId/disputes';

  static String billingCyclesCol(String messId) => 'messes/$messId/billingCycles';
  static String billingCycleDoc(String messId, String cycleId) => 'messes/$messId/billingCycles/$cycleId';
  static String mealOrdersCol(String messId, String cycleId) => 'messes/$messId/billingCycles/$cycleId/mealOrders';
  static String guestOrdersCol(String messId, String cycleId) => 'messes/$messId/billingCycles/$cycleId/guestOrders';
  static String submissionsCol(String messId, String cycleId) => 'messes/$messId/billingCycles/$cycleId/submissions';
  static String purchasesCol(String messId, String cycleId) => 'messes/$messId/billingCycles/$cycleId/purchases';
  static String billsCol(String messId, String cycleId) => 'messes/$messId/billingCycles/$cycleId/bills';
  static String billAllocationsCol(String messId, String cycleId) =>
      'messes/$messId/billingCycles/$cycleId/billAllocations';
  static String memberStatementDoc(String messId, String cycleId, String uid) =>
      'messes/$messId/billingCycles/$cycleId/memberStatements/$uid';
  static String financialSummaryDoc(String messId, String cycleId) =>
      'messes/$messId/billingCycles/$cycleId/financialSummary/current';
  static String fundTargetVersionsCol(String messId, String cycleId) =>
      'messes/$messId/billingCycles/$cycleId/fundTargetVersions';
  static String settlementMatrixDoc(String messId, String cycleId) =>
      'messes/$messId/billingCycles/$cycleId/settlementMatrix/current';
}
