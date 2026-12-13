import { z } from 'zod';

export type CycleStatus = 'draft' | 'open' | 'closing' | 'closed';
export type FundType = 'meal' | 'housing';
export type SubmissionType = 'depositTopup' | 'bazarExpense' | 'housingPayment' | 'refundRequest';
export type SubmissionStatus =
  | 'pending'
  | 'needsClarification'
  | 'approved'
  | 'adjustedApproved'
  | 'rejected'
  | 'withdrawn'
  | 'reversed';
export type MealSlot = 'breakfast' | 'lunch' | 'dinner';
export type MealOrderStatus = 'scheduled' | 'locked' | 'cancelled' | 'chargeable';
export type AdvanceStatus = 'open' | 'partiallyReconciled' | 'reconciled';
export type FundingSourceType = 'personal' | 'advance' | 'mixed';
export type RefundChoice = 'carryForward' | 'refund';
export type GuestMode = 'equal' | 'fixed' | 'surcharge';

export interface JournalLine {
  accountId: string;
  fundScope: FundType | 'shared';
  side: 'debit' | 'credit';
  amountPoisha: number;
}

export type ExitStatus = 'active' | 'exited';

export interface MembershipRecord {
  uid: string;
  messId: string;
  displayName: string;
  memberCode?: string;
  securityDepositPoisha?: number;
  defaultSeatRentPoisha?: number;
  foodMinimumPoisha?: number;
  mealAdvancePoisha?: number;
  exitStatus?: ExitStatus;
  isActive: boolean;
  isResident: boolean;
  isMealEligible: boolean;
  isBillEligible: boolean;
  isManager: boolean;
  isTreasurer: boolean;
  isAuditor: boolean;
  isCookView: boolean;
}

export const Accounts = {
  mealFund: (uid: string) => `meal_fund:${uid}`,
  housingFund: (uid: string) => `housing_fund:${uid}`,
  advanceReceivable: (uid: string) => `advance_receivable:${uid}`,
  cashCustodian: (uid: string) => `cash_custodian:${uid}`,
  mealCostClearing: 'meal_cost_clearing',
  housingCostClearing: 'housing_cost_clearing',
  surplusReserve: 'surplus_reserve',
} as const;

export const baseCommandSchema = z.object({
  messId: z.string().min(1),
  idempotencyKey: z.string().min(8),
});

export const positivePoishaSchema = z.number().int().positive();
export const nonNegativePoishaSchema = z.number().int().nonnegative();
