import { describe, expect, it } from 'vitest';
import { computeCollectionGap, validateBalancedJournal } from '../services/accountingKernel';
import { allocateMealCosts, distributeLargestRemainder } from '../services/mealRateEngine';
import { Accounts } from '../types/domain';

describe('V4 Accounting Kernel', () => {
  it('accepts balanced double-entry journals within a single fund scope', () => {
    expect(() =>
      validateBalancedJournal([
        { accountId: Accounts.mealCostClearing, fundScope: 'meal', side: 'debit', amountPoisha: 220000 },
        { accountId: Accounts.advanceReceivable('u1'), fundScope: 'meal', side: 'credit', amountPoisha: 200000 },
        { accountId: Accounts.mealFund('u1'), fundScope: 'meal', side: 'credit', amountPoisha: 20000 },
      ]),
    ).not.toThrow();
  });

  it('rejects unbalanced journals and cross-fund Meal/Housing offsets', () => {
    expect(() =>
      validateBalancedJournal([
        { accountId: Accounts.mealCostClearing, fundScope: 'meal', side: 'debit', amountPoisha: 10000 },
        { accountId: Accounts.mealFund('u1'), fundScope: 'meal', side: 'credit', amountPoisha: 9900 },
      ]),
    ).toThrow(/Unbalanced journal/);

    expect(() =>
      validateBalancedJournal([
        { accountId: Accounts.mealFund('u1'), fundScope: 'meal', side: 'debit', amountPoisha: 50000 },
        { accountId: Accounts.housingFund('u1'), fundScope: 'housing', side: 'credit', amountPoisha: 50000 },
      ]),
    ).toThrow(/cannot be offset/);
  });

  it('computes signed operational collection gap D - C', () => {
    expect(computeCollectionGap(150000, 200000)).toBe(-50000);
    expect(computeCollectionGap(250000, 200000)).toBe(50000);
    expect(computeCollectionGap(200000, 200000)).toBe(0);
  });
});

describe('V4 Meal Rate Engine', () => {
  it('distributes uneven integer poisha totals deterministically using largest remainder', () => {
    const shares = distributeLargestRemainder(10000, [
      { uid: 'u1', weight: 100 },
      { uid: 'u2', weight: 100 },
      { uid: 'u3', weight: 100 },
    ]);
    expect(shares).toEqual([3334, 3333, 3333]);
    expect(shares.reduce((a, b) => a + b, 0)).toBe(10000);
  });

  it('flags rateUnavailable when denominators are zero with positive expense', () => {
    const res = allocateMealCosts({
      totalExpensePoisha: 15000,
      guestMode: 'equal',
      members: [{ uid: 'u1', residentWeightUnits: 0, guestWeightUnits: 0 }],
    });
    expect(res.rateUnavailable).toBe(true);
  });

  it('handles fixed guest mode and sends excess guest fees to surplusReservePoisha', () => {
    const res = allocateMealCosts({
      totalExpensePoisha: 10000,
      guestMode: 'fixed',
      members: [
        { uid: 'u1', residentWeightUnits: 100, guestWeightUnits: 100, fixedGuestChargePoisha: 12000 },
        { uid: 'u2', residentWeightUnits: 100, guestWeightUnits: 0 },
      ],
    });
    expect(res.surplusReservePoisha).toBe(2000);
    expect(res.allocations.find((a) => a.uid === 'u1')?.chargePoisha).toBe(12000);
  });
});
