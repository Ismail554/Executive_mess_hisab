import { describe, expect, it } from 'vitest';
import { createBillSchema } from '../callables/housingAndBills';
import {
  computeCycleSettlementMatrix,
  computeMemberExitSettlement,
} from '../services/settlementMatrixEngine';

describe('Real Mess Settlement Matrix & Itemized Bills Engine', () => {
  it('computes exact Foods Calculation & All Calculation figures matching December sheet', () => {
    const members = [
      { uid: 'u1', memberCode: 'EH-001', displayName: 'MD. Ismail Hossain', securityDepositPoisha: 250000, foodMinimumPoisha: 250000, mealAdvancePoisha: 225000 },
      { uid: 'u2', memberCode: 'EH-002', displayName: 'Farhan Shahariar', securityDepositPoisha: 250000, foodMinimumPoisha: 250000, mealAdvancePoisha: 225000 },
      { uid: 'u3', memberCode: 'EH-003', displayName: 'Fahad Monshi', securityDepositPoisha: 250000, foodMinimumPoisha: 250000, mealAdvancePoisha: 150000 },
      { uid: 'u4', memberCode: 'EH-004', displayName: 'Sabbir Hasan Shuvo', securityDepositPoisha: 250000, foodMinimumPoisha: 200000, mealAdvancePoisha: 0 },
      { uid: 'u5', memberCode: 'EH-005', displayName: 'Ridom Shahariar', securityDepositPoisha: 250000, foodMinimumPoisha: 200000, mealAdvancePoisha: 0 },
      { uid: 'u6', memberCode: 'EH-006', displayName: 'Saroar Bin Asir', securityDepositPoisha: 250000, foodMinimumPoisha: 250000, mealAdvancePoisha: 0 },
      { uid: 'u7', memberCode: 'EH-007', displayName: 'Mohammad Anayet', securityDepositPoisha: 250000, foodMinimumPoisha: 250000, mealAdvancePoisha: -225000 },
      { uid: 'u8', memberCode: 'EH-008', displayName: 'Juwel', securityDepositPoisha: 250000, foodMinimumPoisha: 200000, mealAdvancePoisha: -225000 },
      { uid: 'u9', memberCode: 'EH-009', displayName: 'Mehedi Hasan', securityDepositPoisha: 250000, foodMinimumPoisha: 250000, mealAdvancePoisha: -300000 },
    ];

    const mealCounts = [54, 41, 49, 34, 49, 40, 20, 36, 50];
    const pays = [278900, 308000, 100500, 195600, 300000, 283600, 153400, 265000, 300000];
    const rents = [345000, 345000, 345000, 320000, 320000, 320000, 390000, 300000, 300000];
    const gas = [41500, 41500, 41500, 41500, 41500, 41500, 41500, 25500, 25500];

    const mealOrders = members.map((m, idx) => ({
      uid: m.uid,
      dateIso: '2026-11-15',
      status: 'locked',
      weightUnits: 100,
      guestCount: mealCounts[idx] - 1,
    }));

    const submissions = members.map((m, idx) => ({
      uid: m.uid,
      type: 'depositTopup',
      status: 'approved',
      approvedAmountPoisha: pays[idx],
    }));

    const billAllocations = members.map((m, idx) => ({
      uid: m.uid,
      seatRentPoisha: rents[idx],
      gasPoisha: gas[idx],
      internetPoisha: 12300,
      electricityPoisha: 33300,
      utilityTotalPoisha: gas[idx] + 12300 + 33300,
      khalaBillPoisha: 60000,
      shareAmountPoisha: rents[idx] + gas[idx] + 12300 + 33300 + 60000,
      paidAmountPoisha: 0,
    }));

    const matrix = computeCycleSettlementMatrix({
      messId: 'executive_mess_1',
      cycleId: '2026-12',
      cycleLabel: 'Nov 10 – Dec 10, 2026',
      startDateIso: '2026-11-10',
      endDateIso: '2026-12-10',
      carryOverBazarPoisha: -150000,
      members,
      mealOrders,
      submissions,
      sharedBazars: [{ id: 'b1', approvedTotalPoisha: 2162500, summaryTitle: 'Cycle Bazar' }],
      billAllocations,
    });

    expect(matrix.totalTakaPoisha).toBe(2185000);
    expect(matrix.totalBazarPoisha).toBe(2012500);
    expect(matrix.cashInHandPoisha).toBe(172500);
    expect(matrix.totalMeals).toBe(373);
    expect(matrix.mealRateExactBdt).toBeCloseTo(53.9544, 4);
    expect(matrix.housingTotals.seatRentPoisha).toBe(2985000);
    expect(matrix.housingTotals.utilityTotalPoisha).toBe(751900);
    expect(matrix.housingTotals.khalaBillPoisha).toBe(540000);
    expect(matrix.housingTotals.housingTotalPoisha).toBe(4276900);
  });

  it('computes exited member refund settlements accurately', () => {
    const ruhul = computeMemberExitSettlement({
      displayName: 'Ruhul Amin',
      securityDepositPoisha: 250000,
      returnableDepositPoisha: 200000,
      dueAuntBillPoisha: 60000,
      foodDuePoisha: 8800,
      othersDuePoisha: 13000,
      paidPoisha: 0,
    });
    expect(ruhul.totalDuesPoisha).toBe(81800);
    expect(ruhul.netDuePoisha).toBe(-118200);

    const salah = computeMemberExitSettlement({
      displayName: 'Salah Uddin',
      securityDepositPoisha: 200000,
      returnableDepositPoisha: 150000,
      dueAuntBillPoisha: 60000,
      foodDuePoisha: 10000,
      othersDuePoisha: 23000,
      paidPoisha: 0,
    });
    expect(salah.totalDuesPoisha).toBe(93000);
    expect(salah.netDuePoisha).toBe(-57000);
  });

  it('validates itemized memberBreakdown in createBillSchema', () => {
    const parsed = createBillSchema.parse({
      messId: 'executive_mess_1',
      idempotencyKey: '11111111-1111-4111-8111-111111111111',
      cycleId: '2026-12',
      title: 'Dec Rent & Utilities',
      servicePeriodLabel: '2026-11-10 to 2026-12-10',
      totalAmountPoisha: 492100,
      dueDateIso: '2026-12-10',
      memberBreakdown: [
        {
          uid: 'u_manager',
          memberCode: 'EH-001',
          memberName: 'MD. Ismail Hossain',
          seatRentPoisha: 345000,
          gasPoisha: 41500,
          internetPoisha: 12300,
          electricityPoisha: 33300,
          khalaBillPoisha: 60000,
        },
      ],
    });
    expect(parsed.memberBreakdown).toHaveLength(1);
  });
});
