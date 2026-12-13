/// Canonical V4 domain enums matching server Firestore schemas and callable contracts.
enum CycleStatus { draft, open, closing, closed }

/// Strictly isolated fund buckets — meal and housing funds never offset each other.
enum FundType { meal, housing }

enum SubmissionType { depositTopup, bazarExpense, housingPayment, refundRequest }

enum SubmissionStatus {
  pending,
  needsClarification,
  approved,
  adjustedApproved,
  rejected,
  withdrawn,
  reversed,
}

enum MealSlot { breakfast, lunch, dinner }

enum MealOrderStatus { scheduled, locked, cancelled, chargeable }

enum AdvanceStatus { open, partiallyReconciled, reconciled }

enum FundingSourceType { personal, advance, mixed }

enum RefundChoice { carryForward, refund }

enum FinancialAlertKind { collectionGap, reconciliationDiscrepancy, integrityAlert }
