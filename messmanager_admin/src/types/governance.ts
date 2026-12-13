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
