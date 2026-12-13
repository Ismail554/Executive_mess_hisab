export interface MessRecord {
  id: string;
  name: string;
  currency: string;
  timeZone: string;
  activeCycleId: string;
}

export interface MessMembership {
  uid: string;
  messId: string;
  displayName: string;
  email: string;
  phone: string;
  memberCode?: string;
  securityDepositPoisha?: number;
  defaultSeatRentPoisha?: number;
  foodMinimumPoisha?: number;
  mealAdvancePoisha?: number;
  exitStatus?: 'active' | 'exited';
  isActive: boolean;
  isResident: boolean;
  isMealEligible: boolean;
  isBillEligible: boolean;
  isManager: boolean;
  isTreasurer: boolean;
  isAuditor: boolean;
  isCookView: boolean;
  createdAtUtc?: string;
}

export interface CycleFinancialSummary {
  messId: string;
  cycleId: string;
  cycleStatus: 'draft' | 'open' | 'closing' | 'closed';
  approvedBazarExpensePoisha: number;
  netCashCollectionPoisha: number;
  personalBazarCreditsPoisha: number;
  collectionGapPoisha: number;
  reconciliationDiscrepancyPoisha: number;
  outstandingAdvancesPoisha: number;
  pendingSubmissionsCount: number;
  monthlyTargetPoisha: number;
}

export interface FinancialAlert {
  id: string;
  messId: string;
  kind: 'collectionGap' | 'reconciliationDiscrepancy' | 'integrityAlert';
  deltaPoisha: number;
  isAcknowledged: boolean;
  acknowledgeNote?: string;
  createdAtUtc?: string;
}

export interface AuditEvent {
  id: string;
  actorUid: string;
  action: string;
  entity: string;
  reason?: string;
  createdAtUtc?: string;
}

export interface PolicyVersion {
  id: string;
  messId: string;
  effectiveFromIso: string;
  breakfastWeightUnits: number;
  lunchWeightUnits: number;
  dinnerWeightUnits: number;
  guestMode: 'equal' | 'fixed' | 'surcharge';
  refundDeadlineDay: number;
  createdBy?: string;
  createdAtUtc?: string;
}

export interface SharedBazarItem {
  id: string;
  messId: string;
  summaryTitle: string;
  approvedTotalPoisha: number;
  purchaseDateIso: string;
  buyerDisplayName: string;
}

export interface GoogleSheetsSyncStreams {
  auditEvents: boolean;
  journals: boolean;
  meals: boolean;
  billsAndBazar: boolean;
  memberBalances: boolean;
}

export interface GoogleSheetsSyncConfig {
  enabled: boolean;
  spreadsheetId: string;
  transport: 'sheetsApi' | 'appsScriptWebhook';
  webhookUrl?: string;
  streams: GoogleSheetsSyncStreams;
  syncedCount?: number;
  lastSyncedAtUtc?: string;
  lastError?: string | null;
  updatedAtUtc?: string;
  updatedBy?: string;
}

export interface FoodMatrixRow {
  uid: string;
  memberCode: string;
  displayName: string;
  totalPayPoisha: number;
  totalMeals: number;
  totalCostPoisha: number;
  owedOrDuePoisha: number;
  foodMinimumPoisha: number;
  mealAdvancePoisha: number;
  securityDepositPoisha: number;
}

export interface HousingMatrixRow {
  uid: string;
  memberCode: string;
  displayName: string;
  seatRentPoisha: number;
  gasPoisha: number;
  internetPoisha: number;
  electricityPoisha: number;
  utilityTotalPoisha: number;
  khalaBillPoisha: number;
  previousDuePoisha: number;
  housingTotalPoisha: number;
  housingPaidPoisha: number;
  housingDuePoisha: number;
}

export interface MemberExitRecord {
  id?: string;
  memberCode: string;
  displayName: string;
  securityDepositPoisha: number;
  returnableDepositPoisha: number;
  dueAuntBillPoisha: number;
  foodDuePoisha: number;
  othersDuePoisha: number;
  totalDuesPoisha: number;
  paidPoisha: number;
  netDuePoisha: number;
  notes?: string;
}

export interface SpecialEventRecord {
  id: string;
  title: string;
  eventDateIso: string;
  notes?: string;
  contributions: Array<{ memberName: string; amountPoisha: number; note?: string }>;
  expenses: Array<{ itemName: string; amountPoisha: number; buyerName?: string; note?: string }>;
  totalCollectedPoisha: number;
  totalExpensePoisha: number;
  remainingBalancePoisha: number;
}

export interface CycleSettlementMatrix {
  messId: string;
  cycleId: string;
  cycleLabel: string;
  startDateIso: string;
  endDateIso: string;
  carryOverBazarPoisha: number;
  totalTakaPoisha: number;
  totalBazarPoisha: number;
  cashInHandPoisha: number;
  totalMeals: number;
  mealRateExactBdt: number;
  mealRatePoisha: number;
  foodRows: FoodMatrixRow[];
  housingRows: HousingMatrixRow[];
  housingTotals: {
    seatRentPoisha: number;
    gasPoisha: number;
    internetPoisha: number;
    electricityPoisha: number;
    utilityTotalPoisha: number;
    khalaBillPoisha: number;
    previousDuePoisha: number;
    housingTotalPoisha: number;
    housingPaidPoisha: number;
    housingDuePoisha: number;
    securityDepositPoisha: number;
    foodMinimumPoisha: number;
  };
  memberExits: MemberExitRecord[];
  specialEvents: SpecialEventRecord[];
  computedAtUtc: string;
}
