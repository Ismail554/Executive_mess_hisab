import { describe, expect, it } from 'vitest';
import { computeExitNetDuePoisha, computeItemizedSharePoisha } from '../settlementHelpers';

describe('settlementHelpers', () => {
  it('computes itemized housing share in integer poisha', () => {
    const share = computeItemizedSharePoisha({
      uid: 'u_manager',
      memberCode: 'EH-001',
      memberName: 'MD. Ismail Hossain',
      seatRentBdt: 3450,
      gasBdt: 415,
      internetBdt: 123,
      electricityBdt: 333,
      khalaBdt: 600,
      previousDueBdt: 0,
    });
    expect(share).toBe(492100);
  });

  it('computes exited member net refund/due matching real mess sheets', () => {
    expect(
      computeExitNetDuePoisha({
        returnableDepositBdt: 2000,
        dueAuntBillBdt: 600,
        foodDueBdt: 88,
        othersDueBdt: 130,
      }),
    ).toBe(-118200);
  });
});
