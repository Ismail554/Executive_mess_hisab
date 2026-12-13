import { describe, expect, it } from 'vitest';
import { createPolicySchema, provisionMemberSchema, updatePermissionsSchema } from '../callables/admin';

describe('V4 Super Admin Governance Schemas', () => {
  it('separates operational privileges from resident and meal/bill eligibility during provisioning', () => {
    const parsed = provisionMemberSchema.parse({
      messId: 'executive_mess_1',
      idempotencyKey: '11111111-1111-4111-8111-111111111111',
      email: 'treasurer@mess.local',
      password: 'password123',
      displayName: 'Non-Resident Treasurer',
      isResident: false,
      isMealEligible: false,
      isBillEligible: false,
      isManager: false,
      isTreasurer: true,
      isAuditor: false,
      isCookView: false,
    });

    expect(parsed.isResident).toBe(false);
    expect(parsed.isTreasurer).toBe(true);
  });

  it('requires an explicit audit reason when updating membership permissions', () => {
    expect(() =>
      updatePermissionsSchema.parse({
        messId: 'executive_mess_1',
        idempotencyKey: '11111111-1111-4111-8111-111111111111',
        targetUid: 'u_rahim',
        isActive: true,
        isResident: true,
        isMealEligible: true,
        isBillEligible: true,
        isManager: true,
        isTreasurer: false,
        isAuditor: false,
        isCookView: true,
        reason: '',
      }),
    ).toThrow();
  });

  it('enforces positive integer meal weights and valid refund deadline in policy versions', () => {
    const policy = createPolicySchema.parse({
      messId: 'executive_mess_1',
      idempotencyKey: '11111111-1111-4111-8111-111111111111',
      effectiveFromIso: '2027-01-01',
      breakfastWeightUnits: 50,
      lunchWeightUnits: 100,
      dinnerWeightUnits: 100,
      guestMode: 'equal',
      refundDeadlineDay: 5,
    });

    expect(policy.breakfastWeightUnits).toBe(50);
    expect(policy.refundDeadlineDay).toBe(5);
  });
});
