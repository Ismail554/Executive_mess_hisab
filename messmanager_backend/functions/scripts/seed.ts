import * as admin from 'firebase-admin';

process.env.FIREBASE_AUTH_EMULATOR_HOST = process.env.FIREBASE_AUTH_EMULATOR_HOST ?? '127.0.0.1:9099';
process.env.FIRESTORE_EMULATOR_HOST = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8080';

admin.initializeApp({ projectId: 'demo-executive-mess-hisab' });

const auth = admin.auth();
const db = admin.firestore();

async function ensureUser(uid: string, email: string, password: string, displayName: string): Promise<void> {
  try {
    await auth.getUser(uid);
  } catch {
    await auth.createUser({ uid, email, password, displayName });
  }
}

async function seed(): Promise<void> {
  const messId = 'executive_mess_1';
  const cycleId = '2026-12';
  const nowIso = new Date().toISOString();
  const todayIso = nowIso.slice(0, 10);

  await ensureUser('u_superadmin', 'superadmin@mess.local', 'superadmin123', 'Platform Super Admin');
  await auth.setCustomUserClaims('u_superadmin', { superAdmin: true });
  await db.doc('platformAdmins/u_superadmin').set({
    uid: 'u_superadmin',
    email: 'superadmin@mess.local',
    displayName: 'Platform Super Admin',
    isSuperAdmin: true,
    isActive: true,
    createdAtUtc: nowIso,
  });

  await ensureUser('u_manager', 'manager@mess.local', 'password123', 'Tariqul Islam (Manager)');
  await ensureUser('u_rahim', 'rahim@mess.local', 'password123', 'Rahim Uddin');
  await ensureUser('u_karim', 'karim@mess.local', 'password123', 'Karim Hasan');

  await db.doc(`messes/${messId}`).set({
    id: messId,
    name: 'Executive Mess — Dhanmondi 27',
    currency: 'BDT',
    timeZone: 'Asia/Dhaka',
    activeCycleId: cycleId,
  });

  await db.doc(`messes/${messId}/policyVersions/v1`).set({
    id: 'v1',
    messId,
    effectiveFromIso: '2026-12-01',
    breakfastWeightUnits: 50,
    lunchWeightUnits: 100,
    dinnerWeightUnits: 100,
    guestMode: 'equal',
    refundDeadlineDay: 5,
    createdBy: 'u_superadmin',
    createdAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}`).set({
    id: cycleId,
    messId,
    status: 'open',
    label: 'December 2026',
    openedAtUtc: nowIso,
  });

  const members = [
    { uid: 'u_manager', displayName: 'Tariqul Islam', email: 'manager@mess.local', isManager: true, mealBal: 420000, housingDue: 650000 },
    { uid: 'u_rahim', displayName: 'Rahim Uddin', email: 'rahim@mess.local', isManager: false, mealBal: 185000, housingDue: 650000 },
    { uid: 'u_karim', displayName: 'Karim Hasan', email: 'karim@mess.local', isManager: false, mealBal: 95000, housingDue: 0 },
  ];

  for (const m of members) {
    await db.doc(`messes/${messId}/memberships/${m.uid}`).set({
      uid: m.uid,
      messId,
      displayName: m.displayName,
      email: m.email,
      phone: '01711000000',
      isActive: true,
      isResident: true,
      isMealEligible: true,
      isBillEligible: true,
      isManager: m.isManager,
      isTreasurer: m.isManager,
      isAuditor: false,
      isCookView: m.isManager,
      createdAtUtc: nowIso,
    });

    await db.doc(`messes/${messId}/memberViews/${m.uid}`).set({
      messId,
      cycleId,
      cycleStatus: 'open',
      postedMealBalancePoisha: m.mealBal + 65000,
      estimatedMealLiabilityPoisha: 65000,
      estimatedAvailableMealPoisha: m.mealBal,
      suggestedTopUpPoisha: Math.max(0, 350000 - (m.mealBal + 65000)),
      housingDuePoisha: m.housingDue,
      provisionalMealRatePoisha: 6850,
    });
  }

  await db.doc(`messes/${messId}/sharedBazarViews/bazar_1`).set({
    id: 'bazar_1',
    messId,
    summaryTitle: 'Rice, Fish & Vegetables (Daily Bazar)',
    approvedTotalPoisha: 245000,
    purchaseDateIso: todayIso,
    buyerDisplayName: 'Rahim Uddin',
  });

  await db.doc(`messes/${messId}/bazarAdvances/adv_1`).set({
    id: 'adv_1',
    messId,
    memberUid: 'u_rahim',
    custodianUid: 'u_manager',
    issuedAmountPoisha: 200000,
    reconciledAmountPoisha: 150000,
    returnedAmountPoisha: 0,
    status: 'partiallyReconciled',
    createdAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/submissions/sub_pending_1`).set({
    id: 'sub_pending_1',
    messId,
    cycleId,
    uid: 'u_karim',
    memberName: 'Karim Hasan',
    type: 'bazarExpense',
    fundType: 'meal',
    status: 'pending',
    title: 'Chicken, Oil & Spices',
    originalAmountPoisha: 185000,
    fundingSource: 'personal',
    advanceAllocatedPoisha: 0,
    personalCreditPoisha: 185000,
    purchaseDateIso: todayIso,
    submittedAtUtc: nowIso,
  });

  const hoursAgoIso = (h: number) => new Date(Date.now() - h * 3600 * 1000).toISOString();

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/submissions/sub_dep_manager_1`).set({
    id: 'sub_dep_manager_1',
    messId,
    cycleId,
    uid: 'u_manager',
    memberName: 'Tariqul Islam',
    type: 'depositTopup',
    fundType: 'meal',
    status: 'approved',
    originalAmountPoisha: 400000,
    approvedAmountPoisha: 400000,
    paymentMethod: 'bKash',
    transferReference: 'BK992841',
    submittedAtUtc: hoursAgoIso(48),
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/submissions/sub_house_karim_1`).set({
    id: 'sub_house_karim_1',
    messId,
    cycleId,
    uid: 'u_karim',
    memberName: 'Karim Hasan',
    type: 'housingPayment',
    fundType: 'housing',
    status: 'approved',
    originalAmountPoisha: 650000,
    approvedAmountPoisha: 650000,
    paymentMethod: 'Bank Transfer',
    transferReference: 'DBBL-44102',
    billId: 'bill_dec_karim',
    submittedAtUtc: hoursAgoIso(24),
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/submissions/sub_dep_rahim_1`).set({
    id: 'sub_dep_rahim_1',
    messId,
    cycleId,
    uid: 'u_rahim',
    memberName: 'Rahim Uddin',
    type: 'depositTopup',
    fundType: 'meal',
    status: 'approved',
    originalAmountPoisha: 250000,
    approvedAmountPoisha: 250000,
    paymentMethod: 'Nagad',
    transferReference: 'NG773120',
    submittedAtUtc: hoursAgoIso(18),
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/submissions/sub_bazar_rahim_1`).set({
    id: 'sub_bazar_rahim_1',
    messId,
    cycleId,
    uid: 'u_rahim',
    memberName: 'Rahim Uddin',
    type: 'bazarExpense',
    fundType: 'meal',
    status: 'approved',
    title: 'Rice, Fish & Vegetables (Daily Bazar)',
    originalAmountPoisha: 245000,
    approvedAmountPoisha: 245000,
    fundingSource: 'personal',
    personalCreditPoisha: 245000,
    purchaseDateIso: todayIso,
    submittedAtUtc: hoursAgoIso(6),
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/billAllocations/bill_dec_rahim`).set({
    id: 'bill_dec_rahim',
    messId,
    cycleId,
    uid: 'u_rahim',
    title: 'Seat Rent & Wi-Fi (December)',
    servicePeriodLabel: '2026-12-01 to 2026-12-31',
    shareAmountPoisha: 650000,
    paidAmountPoisha: 0,
    dueDateIso: '2026-12-10',
    isSettled: false,
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/financialSummary/current`).set({
    messId,
    cycleId,
    cycleStatus: 'open',
    approvedBazarExpensePoisha: 425000,
    netCashCollectionPoisha: 350000,
    personalBazarCreditsPoisha: 120000,
    collectionGapPoisha: -75000,
    reconciliationDiscrepancyPoisha: 0,
    outstandingAdvancesPoisha: 50000,
    pendingSubmissionsCount: 1,
    monthlyTargetPoisha: 500000,
  });

  await db.doc(`messes/${messId}/financialAlerts/collection_gap_${cycleId}`).set({
    id: `collection_gap_${cycleId}`,
    messId,
    kind: 'collectionGap',
    deltaPoisha: -75000,
    isAcknowledged: false,
    createdAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/auditEvents/audit_seed_1`).set({
    actorUid: 'u_superadmin',
    action: 'SEED_INITIAL_GOVERNANCE',
    entity: `messes/${messId}`,
    reason: 'Initial V4 platform provisioning',
    createdAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/notices/notice_1`).set({
    id: 'notice_1',
    messId,
    title: 'Meal Cutoff Policy (Asia/Dhaka)',
    body: 'Breakfast locks at 06:00 AM, Lunch at 10:00 AM, and Dinner at 04:00 PM Dhaka time.',
    version: 1,
    publishedAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/duties/duty_1`).set({
    id: 'duty_1',
    messId,
    title: 'Dining & Kitchen Cleanup',
    assigneeName: 'Karim Hasan',
    scheduleLabel: 'Sunday & Wednesday',
  });

  await db.doc(`messes/${messId}/integrations/googleSheets`).set({
    enabled: true,
    spreadsheetId: '17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0',
    transport: 'sheetsApi',
    webhookUrl: '',
    streams: {
      auditEvents: true,
      journals: true,
      meals: true,
      billsAndBazar: true,
      memberBalances: true,
    },
    syncedCount: 5,
    lastSyncedAtUtc: nowIso,
    lastError: null,
    updatedAtUtc: nowIso,
    updatedBy: 'u_superadmin',
  });

  console.log('Seeded Executive Mess Hisab emulator data (including Super Admin u_superadmin) for mess:', messId);
}

seed().catch((err) => {
  console.error(err);
  process.exit(1);
});
