export interface SettlementMemberInput {
  uid: string;
  memberCode?: string;
  displayName: string;
  isActive?: boolean;
  exitStatus?: 'active' | 'exited';
  securityDepositPoisha?: number;
  defaultSeatRentPoisha?: number;
  foodMinimumPoisha?: number;
  mealAdvancePoisha?: number;
}

export interface SettlementMealOrderInput {
  uid: string;
  dateIso: string;
  slot?: string;
  status?: string;
  weightUnits?: number;
  guestCount?: number;
}

export interface SettlementSubmissionInput {
  uid: string;
  type?: string;
  status?: string;
  originalAmountPoisha?: number;
  approvedAmountPoisha?: number;
  personalCreditPoisha?: number;
}

export interface SettlementSharedBazarInput {
  id: string;
  summaryTitle?: string;
  approvedTotalPoisha?: number;
  purchaseDateIso?: string;
  buyerDisplayName?: string;
}

export interface SettlementBillAllocInput {
  uid: string;
  seatRentPoisha?: number;
  gasPoisha?: number;
  internetPoisha?: number;
  electricityPoisha?: number;
  utilityTotalPoisha?: number;
  khalaBillPoisha?: number;
  previousDuePoisha?: number;
  shareAmountPoisha?: number;
  paidAmountPoisha?: number;
}

export interface ExitSettlementInput {
  id?: string;
  uid?: string;
  displayName: string;
  securityDepositPoisha: number;
  returnableDepositPoisha: number;
  dueAuntBillPoisha: number;
  foodDuePoisha: number;
  othersDuePoisha: number;
  paidPoisha: number;
  notes?: string;
  settledAtUtc?: string;
}

export interface ComputedExitSettlement extends ExitSettlementInput {
  memberCode: 'X';
  totalDuesPoisha: number;
  netDuePoisha: number;
}

export interface SpecialEventItemInput {
  id: string;
  title: string;
  eventDateIso: string;
  notes?: string;
  status?: string;
  contributions?: Array<{ memberName: string; memberUid?: string; amountPoisha: number; note?: string }>;
  expenses?: Array<{ itemName: string; amountPoisha: number; buyerName?: string; note?: string }>;
  totalCollectedPoisha?: number;
  totalExpensePoisha?: number;
  remainingBalancePoisha?: number;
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
  dailyMeals: Record<string, number>;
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

export interface CycleSettlementMatrixResult {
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
  memberExits: ComputedExitSettlement[];
  specialEvents: SpecialEventItemInput[];
  bazarEntries: SettlementSharedBazarInput[];
  computedAtUtc: string;
}

export function computeMemberExitSettlement(input: ExitSettlementInput): ComputedExitSettlement {
  const totalDuesPoisha =
    (input.dueAuntBillPoisha ?? 0) + (input.foodDuePoisha ?? 0) + (input.othersDuePoisha ?? 0);
  const netDuePoisha = totalDuesPoisha - (input.returnableDepositPoisha ?? 0) + (input.paidPoisha ?? 0);
  return {
    ...input,
    memberCode: 'X',
    totalDuesPoisha,
    netDuePoisha,
  };
}

function sortByMemberCode(a: SettlementMemberInput, b: SettlementMemberInput): number {
  const codeA = (a.memberCode ?? '').trim();
  const codeB = (b.memberCode ?? '').trim();
  if (codeA && codeB && codeA !== codeB) return codeA.localeCompare(codeB);
  if (codeA && !codeB) return -1;
  if (!codeA && codeB) return 1;
  return a.displayName.localeCompare(b.displayName);
}

/**
 * Computes the complete Foods Calculation & All Calculation monthly settlement matrix
 * matching the exact mess ledger rules.
 */
export function computeCycleSettlementMatrix(params: {
  messId: string;
  cycleId: string;
  cycleLabel: string;
  startDateIso?: string;
  endDateIso?: string;
  carryOverBazarPoisha?: number;
  members: SettlementMemberInput[];
  mealOrders: SettlementMealOrderInput[];
  submissions: SettlementSubmissionInput[];
  sharedBazars: SettlementSharedBazarInput[];
  billAllocations: SettlementBillAllocInput[];
  memberExits?: ExitSettlementInput[];
  specialEvents?: SpecialEventItemInput[];
  computedAtUtc?: string;
}): CycleSettlementMatrixResult {
  const activeMembers = params.members
    .filter((m) => m.isActive !== false && m.exitStatus !== 'exited')
    .sort(sortByMemberCode);

  const mealByUid = new Map<string, { totalMeals: number; dailyMeals: Record<string, number> }>();
  for (const order of params.mealOrders) {
    if (order.status === 'cancelled') continue;
    const weight = order.weightUnits ?? 0;
    const guests = order.guestCount ?? 0;
    if (weight <= 0 && guests <= 0) continue;
    const count = (weight > 0 ? weight / 100 : 0) + guests;
    const entry = mealByUid.get(order.uid) ?? { totalMeals: 0, dailyMeals: {} };
    entry.totalMeals += count;
    entry.dailyMeals[order.dateIso] = (entry.dailyMeals[order.dateIso] ?? 0) + count;
    mealByUid.set(order.uid, entry);
  }

  const payByUid = new Map<string, number>();
  for (const sub of params.submissions) {
    if (sub.status !== 'approved' && sub.status !== 'adjustedApproved') continue;
    if (sub.type === 'depositTopup') {
      const amt = sub.approvedAmountPoisha ?? sub.originalAmountPoisha ?? 0;
      payByUid.set(sub.uid, (payByUid.get(sub.uid) ?? 0) + amt);
    } else if (sub.type === 'bazarExpense') {
      const credit = sub.personalCreditPoisha ?? 0;
      payByUid.set(sub.uid, (payByUid.get(sub.uid) ?? 0) + credit);
    } else if (sub.type === 'refundRequest') {
      const amt = sub.approvedAmountPoisha ?? sub.originalAmountPoisha ?? 0;
      payByUid.set(sub.uid, (payByUid.get(sub.uid) ?? 0) - amt);
    }
  }

  const carryOver = params.carryOverBazarPoisha ?? 0;
  const approvedBazarSum = params.sharedBazars.reduce((sum, b) => sum + (b.approvedTotalPoisha ?? 0), 0);
  const totalBazarPoisha = approvedBazarSum + carryOver;

  const totalTakaPoisha = activeMembers.reduce((sum, m) => sum + (payByUid.get(m.uid) ?? 0), 0);
  const totalMealsRaw = activeMembers.reduce((sum, m) => sum + (mealByUid.get(m.uid)?.totalMeals ?? 0), 0);
  const totalMeals = Math.round(totalMealsRaw * 100) / 100;
  const mealRateExactBdt = totalMeals > 0 ? totalBazarPoisha / 100 / totalMeals : 0;
  const mealRatePoisha = totalMeals > 0 ? Math.round(totalBazarPoisha / totalMeals) : 0;
  const cashInHandPoisha = totalTakaPoisha - totalBazarPoisha;

  const foodRows: FoodMatrixRow[] = activeMembers.map((m) => {
    const mealInfo = mealByUid.get(m.uid) ?? { totalMeals: 0, dailyMeals: {} };
    const memberMeals = Math.round(mealInfo.totalMeals * 100) / 100;
    const totalPayPoisha = payByUid.get(m.uid) ?? 0;
    const totalCostPoisha =
      totalMeals > 0 ? Math.round((totalBazarPoisha * memberMeals) / totalMeals) : 0;
    const owedOrDuePoisha = totalPayPoisha - totalCostPoisha;
    return {
      uid: m.uid,
      memberCode: m.memberCode ?? '',
      displayName: m.displayName,
      totalPayPoisha,
      totalMeals: memberMeals,
      totalCostPoisha,
      owedOrDuePoisha,
      foodMinimumPoisha: m.foodMinimumPoisha ?? 0,
      mealAdvancePoisha: m.mealAdvancePoisha ?? 0,
      securityDepositPoisha: m.securityDepositPoisha ?? 0,
      dailyMeals: mealInfo.dailyMeals,
    };
  });

  const billByUid = new Map<string, SettlementBillAllocInput[]>();
  for (const alloc of params.billAllocations) {
    const list = billByUid.get(alloc.uid) ?? [];
    list.push(alloc);
    billByUid.set(alloc.uid, list);
  }

  const housingRows: HousingMatrixRow[] = activeMembers.map((m) => {
    const list = billByUid.get(m.uid) ?? [];
    const seatRentPoisha = list.reduce((s, a) => s + (a.seatRentPoisha ?? 0), 0);
    const gasPoisha = list.reduce((s, a) => s + (a.gasPoisha ?? 0), 0);
    const internetPoisha = list.reduce((s, a) => s + (a.internetPoisha ?? 0), 0);
    const electricityPoisha = list.reduce((s, a) => s + (a.electricityPoisha ?? 0), 0);
    const utilityTotalPoisha = list.reduce(
      (s, a) => s + (a.utilityTotalPoisha ?? (a.gasPoisha ?? 0) + (a.internetPoisha ?? 0) + (a.electricityPoisha ?? 0)),
      0,
    );
    const khalaBillPoisha = list.reduce((s, a) => s + (a.khalaBillPoisha ?? 0), 0);
    const previousDuePoisha = list.reduce((s, a) => s + (a.previousDuePoisha ?? 0), 0);
    const housingTotalPoisha = list.reduce((s, a) => s + (a.shareAmountPoisha ?? 0), 0);
    const housingPaidPoisha = list.reduce((s, a) => s + (a.paidAmountPoisha ?? 0), 0);
    const housingDuePoisha = Math.max(0, housingTotalPoisha - housingPaidPoisha);

    return {
      uid: m.uid,
      memberCode: m.memberCode ?? '',
      displayName: m.displayName,
      seatRentPoisha,
      gasPoisha,
      internetPoisha,
      electricityPoisha,
      utilityTotalPoisha,
      khalaBillPoisha,
      previousDuePoisha,
      housingTotalPoisha,
      housingPaidPoisha,
      housingDuePoisha,
    };
  });

  const housingTotals = {
    seatRentPoisha: housingRows.reduce((s, r) => s + r.seatRentPoisha, 0),
    gasPoisha: housingRows.reduce((s, r) => s + r.gasPoisha, 0),
    internetPoisha: housingRows.reduce((s, r) => s + r.internetPoisha, 0),
    electricityPoisha: housingRows.reduce((s, r) => s + r.electricityPoisha, 0),
    utilityTotalPoisha: housingRows.reduce((s, r) => s + r.utilityTotalPoisha, 0),
    khalaBillPoisha: housingRows.reduce((s, r) => s + r.khalaBillPoisha, 0),
    previousDuePoisha: housingRows.reduce((s, r) => s + r.previousDuePoisha, 0),
    housingTotalPoisha: housingRows.reduce((s, r) => s + r.housingTotalPoisha, 0),
    housingPaidPoisha: housingRows.reduce((s, r) => s + r.housingPaidPoisha, 0),
    housingDuePoisha: housingRows.reduce((s, r) => s + r.housingDuePoisha, 0),
    securityDepositPoisha: activeMembers.reduce((s, m) => s + (m.securityDepositPoisha ?? 0), 0),
    foodMinimumPoisha: activeMembers.reduce((s, m) => s + (m.foodMinimumPoisha ?? 0), 0),
  };

  const memberExits = (params.memberExits ?? []).map(computeMemberExitSettlement);
  const specialEvents = (params.specialEvents ?? []).map((evt) => {
    const contributions = evt.contributions ?? [];
    const expenses = evt.expenses ?? [];
    const totalCollectedPoisha = contributions.reduce((s, c) => s + (c.amountPoisha ?? 0), 0);
    const totalExpensePoisha = expenses.reduce((s, e) => s + (e.amountPoisha ?? 0), 0);
    return {
      ...evt,
      contributions,
      expenses,
      totalCollectedPoisha,
      totalExpensePoisha,
      remainingBalancePoisha: totalCollectedPoisha - totalExpensePoisha,
    };
  });

  return {
    messId: params.messId,
    cycleId: params.cycleId,
    cycleLabel: params.cycleLabel,
    startDateIso: params.startDateIso ?? '',
    endDateIso: params.endDateIso ?? '',
    carryOverBazarPoisha: carryOver,
    totalTakaPoisha,
    totalBazarPoisha,
    cashInHandPoisha,
    totalMeals,
    mealRateExactBdt,
    mealRatePoisha,
    foodRows,
    housingRows,
    housingTotals,
    memberExits,
    specialEvents,
    bazarEntries: params.sharedBazars,
    computedAtUtc: params.computedAtUtc ?? new Date().toISOString(),
  };
}
