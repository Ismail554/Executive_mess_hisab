import { GuestMode } from '../types/domain';

export interface MemberMealWeight {
  uid: string;
  residentWeightUnits: number;
  guestWeightUnits: number;
  fixedGuestChargePoisha?: number;
  surchargePoisha?: number;
}

export interface MemberMealAllocationResult {
  uid: string;
  chargePoisha: number;
}

export interface CycleMealAllocationSummary {
  rateUnavailable: boolean;
  provisionalRatePerUnitPoisha: number;
  surplusReservePoisha: number;
  allocations: MemberMealAllocationResult[];
}

/**
 * Deterministic integer/rational meal allocation with largest-remainder rounding
 * so the sum of member charges plus explicit surplus reserve reconciles exactly to C.
 */
export function allocateMealCosts(params: {
  totalExpensePoisha: number;
  guestMode: GuestMode;
  surchargeSubsidizesExpense?: boolean;
  members: MemberMealWeight[];
}): CycleMealAllocationSummary {
  const { totalExpensePoisha, guestMode, surchargeSubsidizesExpense = true, members } = params;
  const totalResidentUnits = members.reduce((sum, m) => sum + m.residentWeightUnits, 0);
  const totalGuestUnits = members.reduce((sum, m) => sum + m.guestWeightUnits, 0);
  const totalCombinedUnits = totalResidentUnits + totalGuestUnits;

  if (guestMode === 'fixed') {
    const fixedTotal = members.reduce((sum, m) => sum + (m.fixedGuestChargePoisha ?? 0), 0);
    if (totalResidentUnits <= 0) {
      return {
        rateUnavailable: totalExpensePoisha > fixedTotal,
        provisionalRatePerUnitPoisha: 0,
        surplusReservePoisha: Math.max(0, fixedTotal - totalExpensePoisha),
        allocations: members.map((m) => ({ uid: m.uid, chargePoisha: m.fixedGuestChargePoisha ?? 0 })),
      };
    }
    const residualExpense = Math.max(0, totalExpensePoisha - fixedTotal);
    const surplus = Math.max(0, fixedTotal - totalExpensePoisha);
    const distributed = distributeLargestRemainder(
      residualExpense,
      members.map((m) => ({ uid: m.uid, weight: m.residentWeightUnits })),
    );
    return {
      rateUnavailable: false,
      provisionalRatePerUnitPoisha: Math.round((residualExpense * 100) / totalResidentUnits),
      surplusReservePoisha: surplus,
      allocations: members.map((m, i) => ({
        uid: m.uid,
        chargePoisha: distributed[i] + (m.fixedGuestChargePoisha ?? 0),
      })),
    };
  }

  if (totalCombinedUnits <= 0) {
    return {
      rateUnavailable: totalExpensePoisha > 0,
      provisionalRatePerUnitPoisha: 0,
      surplusReservePoisha: 0,
      allocations: members.map((m) => ({ uid: m.uid, chargePoisha: 0 })),
    };
  }

  const surchargeTotal =
    guestMode === 'surcharge' ? members.reduce((sum, m) => sum + (m.surchargePoisha ?? 0), 0) : 0;
  const allocatableBase =
    guestMode === 'surcharge' && surchargeSubsidizesExpense
      ? Math.max(0, totalExpensePoisha - surchargeTotal)
      : totalExpensePoisha;
  const reserve =
    guestMode === 'surcharge' && !surchargeSubsidizesExpense
      ? surchargeTotal
      : guestMode === 'surcharge'
        ? Math.max(0, surchargeTotal - totalExpensePoisha)
        : 0;

  const distributed = distributeLargestRemainder(
    allocatableBase,
    members.map((m) => ({ uid: m.uid, weight: m.residentWeightUnits + m.guestWeightUnits })),
  );

  return {
    rateUnavailable: false,
    provisionalRatePerUnitPoisha: Math.round((allocatableBase * 100) / totalCombinedUnits),
    surplusReservePoisha: reserve,
    allocations: members.map((m, i) => ({
      uid: m.uid,
      chargePoisha: distributed[i] + (guestMode === 'surcharge' ? (m.surchargePoisha ?? 0) : 0),
    })),
  };
}

export function distributeLargestRemainder(
  totalPoisha: number,
  weighted: Array<{ uid: string; weight: number }>,
): number[] {
  const totalWeight = weighted.reduce((sum, item) => sum + item.weight, 0);
  if (totalPoisha <= 0 || totalWeight <= 0) return weighted.map(() => 0);

  const shares = weighted.map((item, idx) => {
    const numerator = totalPoisha * item.weight;
    const floorVal = Math.floor(numerator / totalWeight);
    const remainder = numerator % totalWeight;
    return { idx, uid: item.uid, floorVal, remainder };
  });

  const allocatedSum = shares.reduce((sum, s) => sum + s.floorVal, 0);
  let leftover = totalPoisha - allocatedSum;

  const sortedForRemainder = [...shares].sort((a, b) =>
    b.remainder !== a.remainder ? b.remainder - a.remainder : a.uid.localeCompare(b.uid),
  );
  for (let i = 0; i < leftover; i++) {
    sortedForRemainder[i % sortedForRemainder.length].floorVal += 1;
  }

  const out = new Array<number>(weighted.length).fill(0);
  for (const share of shares) {
    out[share.idx] = share.floorVal;
  }
  return out;
}
