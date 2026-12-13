import * as admin from 'firebase-admin';
import { HttpsError, CallableRequest } from 'firebase-functions/v2/https';
import { MembershipRecord } from '../types/domain';

export function requireAuthUid(request: CallableRequest<unknown>): string {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError('unauthenticated', 'Authentication is required.');
  }
  return uid;
}

export async function requireSuperAdmin(
  request: CallableRequest<unknown>,
  db: admin.firestore.Firestore,
): Promise<string> {
  const uid = requireAuthUid(request);
  if (request.auth?.token?.superAdmin === true) {
    return uid;
  }
  const snap = await db.doc(`platformAdmins/${uid}`).get();
  if (snap.exists && snap.data()?.isSuperAdmin === true && snap.data()?.isActive === true) {
    return uid;
  }
  throw new HttpsError('permission-denied', 'Super Admin privileges required.');
}

export async function requireActiveMember(
  tx: admin.firestore.Transaction,
  db: admin.firestore.Firestore,
  messId: string,
  uid: string,
): Promise<MembershipRecord> {
  const snap = await tx.get(db.doc(`messes/${messId}/memberships/${uid}`));
  if (!snap.exists) {
    throw new HttpsError('permission-denied', 'Active mess membership required.');
  }
  const data = snap.data() as Partial<MembershipRecord>;
  if (data.isActive !== true) {
    throw new HttpsError('permission-denied', 'Membership is inactive.');
  }
  return {
    uid,
    messId,
    displayName: data.displayName ?? '',
    memberCode: data.memberCode ?? '',
    securityDepositPoisha: data.securityDepositPoisha ?? 0,
    defaultSeatRentPoisha: data.defaultSeatRentPoisha ?? 0,
    foodMinimumPoisha: data.foodMinimumPoisha ?? 0,
    mealAdvancePoisha: data.mealAdvancePoisha ?? 0,
    exitStatus: data.exitStatus ?? 'active',
    isActive: true,
    isResident: data.isResident ?? true,
    isMealEligible: data.isMealEligible ?? true,
    isBillEligible: data.isBillEligible ?? true,
    isManager: data.isManager ?? false,
    isTreasurer: data.isTreasurer ?? false,
    isAuditor: data.isAuditor ?? false,
    isCookView: data.isCookView ?? false,
  };
}

export async function requireManager(
  tx: admin.firestore.Transaction,
  db: admin.firestore.Firestore,
  messId: string,
  uid: string,
): Promise<MembershipRecord> {
  const member = await requireActiveMember(tx, db, messId, uid);
  if (!member.isManager) {
    throw new HttpsError('permission-denied', 'Manager privileges required.');
  }
  return member;
}

export async function requireOperational(
  tx: admin.firestore.Transaction,
  db: admin.firestore.Firestore,
  messId: string,
  uid: string,
): Promise<MembershipRecord> {
  const member = await requireActiveMember(tx, db, messId, uid);
  if (!member.isManager && !member.isTreasurer && !member.isAuditor) {
    throw new HttpsError('permission-denied', 'Operational privileges required.');
  }
  return member;
}
