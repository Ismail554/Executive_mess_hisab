import * as admin from 'firebase-admin';
import { computeCycleSettlementMatrix } from '../src/services/settlementMatrixEngine';

process.env.FIREBASE_AUTH_EMULATOR_HOST = process.env.FIREBASE_AUTH_EMULATOR_HOST ?? '127.0.0.1:9099';
process.env.FIRESTORE_EMULATOR_HOST = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8080';

admin.initializeApp({ projectId: 'demo-executive-mess-hisab' });

const auth = admin.auth();
const db = admin.firestore();

async function ensureUser(uid: string, email: string, password: string, displayName: string): Promise<void> {
  try {
    await auth.updateUser(uid, { email, password, displayName });
  } catch {
    await auth.createUser({ uid, email, password, displayName });
  }
}

interface RealMemberSeed {
  uid: string;
  email: string;
  memberCode: string;
  displayName: string;
  isManager: boolean;
  seatRentBdt: number;
  gasBdt: number;
  internetBdt: number;
  electricityBdt: number;
  khalaBdt: number;
  securityDepositBdt: number;
  foodMinBdt: number;
  millAdvBdt: number;
  foodPayBdt: number;
  totalMeals: number;
}

const REAL_MEMBERS: RealMemberSeed[] = [
  {
    uid: 'u_manager',
    email: 'manager@mess.local',
    memberCode: 'EH-001',
    displayName: 'MD. Ismail Hossain',
    isManager: true,
    seatRentBdt: 3450,
    gasBdt: 415,
    internetBdt: 123,
    electricityBdt: 333,
    khalaBdt: 600,
    securityDepositBdt: 2500,
    foodMinBdt: 2500,
    millAdvBdt: 2250,
    foodPayBdt: 2789,
    totalMeals: 54,
  },
  {
    uid: 'u_farhan',
    email: 'farhan@mess.local',
    memberCode: 'EH-002',
    displayName: 'Farhan Shahariar',
    isManager: false,
    seatRentBdt: 3450,
    gasBdt: 415,
    internetBdt: 123,
    electricityBdt: 333,
    khalaBdt: 600,
    securityDepositBdt: 2500,
    foodMinBdt: 2500,
    millAdvBdt: 2250,
    foodPayBdt: 3080,
    totalMeals: 41,
  },
  {
    uid: 'u_fahad',
    email: 'fahad@mess.local',
    memberCode: 'EH-003',
    displayName: 'Fahad Monshi',
    isManager: false,
    seatRentBdt: 3450,
    gasBdt: 415,
    internetBdt: 123,
    electricityBdt: 333,
    khalaBdt: 600,
    securityDepositBdt: 2500,
    foodMinBdt: 2500,
    millAdvBdt: 1500,
    foodPayBdt: 1005,
    totalMeals: 49,
  },
  {
    uid: 'u_sabbir',
    email: 'sabbir@mess.local',
    memberCode: 'EH-004',
    displayName: 'Sabbir Hasan Shuvo',
    isManager: false,
    seatRentBdt: 3200,
    gasBdt: 415,
    internetBdt: 123,
    electricityBdt: 333,
    khalaBdt: 600,
    securityDepositBdt: 2500,
    foodMinBdt: 2000,
    millAdvBdt: 0,
    foodPayBdt: 1956,
    totalMeals: 34,
  },
  {
    uid: 'u_ridom',
    email: 'ridom@mess.local',
    memberCode: 'EH-005',
    displayName: 'Ridom Shahariar',
    isManager: false,
    seatRentBdt: 3200,
    gasBdt: 415,
    internetBdt: 123,
    electricityBdt: 333,
    khalaBdt: 600,
    securityDepositBdt: 2500,
    foodMinBdt: 2000,
    millAdvBdt: 0,
    foodPayBdt: 3000,
    totalMeals: 49,
  },
  {
    uid: 'u_soroar',
    email: 'soroar@mess.local',
    memberCode: 'EH-006',
    displayName: 'Saroar Bin Asir',
    isManager: false,
    seatRentBdt: 3200,
    gasBdt: 415,
    internetBdt: 123,
    electricityBdt: 333,
    khalaBdt: 600,
    securityDepositBdt: 2500,
    foodMinBdt: 2500,
    millAdvBdt: 0,
    foodPayBdt: 2836,
    totalMeals: 40,
  },
  {
    uid: 'u_anayet',
    email: 'anayet@mess.local',
    memberCode: 'EH-007',
    displayName: 'Mohammad Anayet',
    isManager: false,
    seatRentBdt: 3900,
    gasBdt: 415,
    internetBdt: 123,
    electricityBdt: 333,
    khalaBdt: 600,
    securityDepositBdt: 2500,
    foodMinBdt: 2500,
    millAdvBdt: -2250,
    foodPayBdt: 1534,
    totalMeals: 20,
  },
  {
    uid: 'u_juwel',
    email: 'juwel@mess.local',
    memberCode: 'EH-008',
    displayName: 'Juwel',
    isManager: false,
    seatRentBdt: 3000,
    gasBdt: 255,
    internetBdt: 123,
    electricityBdt: 333,
    khalaBdt: 600,
    securityDepositBdt: 2500,
    foodMinBdt: 2000,
    millAdvBdt: -2250,
    foodPayBdt: 2650,
    totalMeals: 36,
  },
  {
    uid: 'u_mehedi',
    email: 'mehedi@mess.local',
    memberCode: 'EH-009',
    displayName: 'Mehedi Hasan',
    isManager: false,
    seatRentBdt: 3000,
    gasBdt: 255,
    internetBdt: 123,
    electricityBdt: 333,
    khalaBdt: 600,
    securityDepositBdt: 2500,
    foodMinBdt: 2500,
    millAdvBdt: -3000,
    foodPayBdt: 3000,
    totalMeals: 50,
  },
];

async function seed(): Promise<void> {
  const messId = 'executive_mess_1';
  const cycleId = '2026-12';
  const nowIso = new Date().toISOString();
  const todayIso = nowIso.slice(0, 10);

  // Clean up legacy demo UIDs if previously seeded
  for (const legacyUid of ['u_rahim', 'u_karim']) {
    await db.doc(`messes/${messId}/memberships/${legacyUid}`).delete().catch(() => undefined);
    await db.doc(`messes/${messId}/memberViews/${legacyUid}`).delete().catch(() => undefined);
    await db.doc(`messes/${messId}/billingCycles/${cycleId}/billAllocations/bill_dec_${legacyUid}`).delete().catch(() => undefined);
  }
  await db.doc(`messes/${messId}/billingCycles/${cycleId}/billAllocations/bill_dec_rahim`).delete().catch(() => undefined);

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

  await db.doc(`messes/${messId}`).set({
    id: messId,
    name: 'Executive Mess Hisab',
    currency: 'BDT',
    timeZone: 'Asia/Dhaka',
    activeCycleId: cycleId,
  });

  await db.doc(`messes/${messId}/policyVersions/v1`).set({
    id: 'v1',
    messId,
    effectiveFromIso: '2026-11-10',
    breakfastWeightUnits: 50,
    lunchWeightUnits: 100,
    dinnerWeightUnits: 100,
    guestMode: 'equal',
    refundDeadlineDay: 10,
    createdBy: 'u_superadmin',
    createdAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}`).set({
    id: cycleId,
    messId,
    status: 'open',
    label: 'Nov 10 – Dec 10, 2026',
    startDateIso: '2026-11-10',
    endDateIso: '2026-12-10',
    carryOverBazarPoisha: -150000,
    openedAtUtc: nowIso,
  });

  const billId = 'bill_dec_2026';
  const mealRatePoisha = 5395; // 53.9544 BDT
  const hoursAgoIso = (h: number) => new Date(Date.now() - h * 3600 * 1000).toISOString();

  const memberSeedsForMatrix: Array<{
    uid: string;
    memberCode: string;
    displayName: string;
    securityDepositPoisha: number;
    defaultSeatRentPoisha: number;
    foodMinimumPoisha: number;
    mealAdvancePoisha: number;
  }> = [];
  const billAllocsForMatrix: Array<{
    uid: string;
    seatRentPoisha: number;
    gasPoisha: number;
    internetPoisha: number;
    electricityPoisha: number;
    utilityTotalPoisha: number;
    khalaBillPoisha: number;
    previousDuePoisha: number;
    shareAmountPoisha: number;
    paidAmountPoisha: number;
  }> = [];
  const subsForMatrix: Array<{
    uid: string;
    type: string;
    status: string;
    approvedAmountPoisha: number;
    personalCreditPoisha: number;
  }> = [];
  const ordersForMatrix: Array<{
    uid: string;
    dateIso: string;
    slot: string;
    status: string;
    weightUnits: number;
    guestCount: number;
  }> = [];

  for (let idx = 0; idx < REAL_MEMBERS.length; idx++) {
    const m = REAL_MEMBERS[idx];
    await ensureUser(m.uid, m.email, 'password123', m.displayName);

    const utilityBdt = m.gasBdt + m.internetBdt + m.electricityBdt;
    const housingTotalPoisha = (m.seatRentBdt + utilityBdt + m.khalaBdt) * 100;
    const foodPayPoisha = m.foodPayBdt * 100;
    const estCostPoisha = Math.round((2012500 * m.totalMeals) / 373);
    const estAvailPoisha = foodPayPoisha - estCostPoisha;

    await db.doc(`messes/${messId}/memberships/${m.uid}`).set({
      uid: m.uid,
      messId,
      displayName: m.displayName,
      email: m.email,
      phone: `0171100000${idx + 1}`,
      memberCode: m.memberCode,
      securityDepositPoisha: m.securityDepositBdt * 100,
      defaultSeatRentPoisha: m.seatRentBdt * 100,
      foodMinimumPoisha: m.foodMinBdt * 100,
      mealAdvancePoisha: m.millAdvBdt * 100,
      exitStatus: 'active',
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
      postedMealBalancePoisha: foodPayPoisha,
      estimatedMealLiabilityPoisha: estCostPoisha,
      estimatedAvailableMealPoisha: estAvailPoisha,
      suggestedTopUpPoisha: Math.max(0, m.foodMinBdt * 100 - foodPayPoisha),
      housingDuePoisha: housingTotalPoisha,
      provisionalMealRatePoisha: mealRatePoisha,
      updatedAtUtc: nowIso,
    });

    const alloc = {
      id: `${billId}_${m.uid}`,
      messId,
      cycleId,
      uid: m.uid,
      billId,
      memberCode: m.memberCode,
      memberName: m.displayName,
      title: 'House Rent, Utilities & Khala (Dec 2026)',
      servicePeriodLabel: '2026-11-10 to 2026-12-10',
      seatRentPoisha: m.seatRentBdt * 100,
      gasPoisha: m.gasBdt * 100,
      internetPoisha: m.internetBdt * 100,
      electricityPoisha: m.electricityBdt * 100,
      utilityTotalPoisha: utilityBdt * 100,
      khalaBillPoisha: m.khalaBdt * 100,
      previousDuePoisha: 0,
      shareAmountPoisha: housingTotalPoisha,
      paidAmountPoisha: 0,
      dueDateIso: '2026-12-10',
      isSettled: false,
    };
    await db.doc(`messes/${messId}/billingCycles/${cycleId}/billAllocations/${alloc.id}`).set(alloc);

    const depId = `sub_dep_${m.uid}`;
    await db.doc(`messes/${messId}/billingCycles/${cycleId}/submissions/${depId}`).set({
      id: depId,
      messId,
      cycleId,
      uid: m.uid,
      memberName: `${m.memberCode} ${m.displayName}`,
      type: 'depositTopup',
      fundType: 'meal',
      status: 'approved',
      originalAmountPoisha: foodPayPoisha,
      approvedAmountPoisha: foodPayPoisha,
      paymentMethod: idx % 2 === 0 ? 'bKash' : 'Cash',
      transferReference: `EH-${1001 + idx}`,
      submittedAtUtc: hoursAgoIso(72 - idx * 4),
    });

    // Seed synthetic daily meal orders matching exact totalMeals count
    const baseFullDays = Math.floor(m.totalMeals / 2);
    const hasRemainder = m.totalMeals % 2 === 1;
    for (let day = 0; day < baseFullDays; day++) {
      const dateStr = `2026-11-${String(10 + (day % 20)).padStart(2, '0')}`;
      const slot = day < 20 ? 'lunch' : 'dinner';
      const orderId = `${m.uid}_${dateStr}_${slot}_${day}`;
      const order = {
        id: orderId,
        messId,
        cycleId,
        uid: m.uid,
        dateIso: dateStr,
        slot,
        weightUnits: 100,
        guestCount: 1,
        status: 'locked',
        updatedAtUtc: nowIso,
      };
      ordersForMatrix.push(order);
    }
    if (hasRemainder) {
      ordersForMatrix.push({
        uid: m.uid,
        dateIso: '2026-12-10',
        slot: 'lunch',
        status: 'locked',
        weightUnits: 100,
        guestCount: 0,
      });
    }

    memberSeedsForMatrix.push({
      uid: m.uid,
      memberCode: m.memberCode,
      displayName: m.displayName,
      securityDepositPoisha: m.securityDepositBdt * 100,
      defaultSeatRentPoisha: m.seatRentBdt * 100,
      foodMinimumPoisha: m.foodMinBdt * 100,
      mealAdvancePoisha: m.millAdvBdt * 100,
    });
    billAllocsForMatrix.push(alloc);
    subsForMatrix.push({
      uid: m.uid,
      type: 'depositTopup',
      status: 'approved',
      approvedAmountPoisha: foodPayPoisha,
      personalCreditPoisha: 0,
    });
  }

  // Seed today's live meal toggles for active demo users
  await db.doc(`messes/${messId}/billingCycles/${cycleId}/mealOrders/u_manager_${todayIso}_lunch`).set({
    id: `u_manager_${todayIso}_lunch`,
    messId,
    cycleId,
    uid: 'u_manager',
    dateIso: todayIso,
    slot: 'lunch',
    weightUnits: 100,
    guestCount: 0,
    status: 'scheduled',
    updatedAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/bills/${billId}`).set({
    id: billId,
    title: 'House Rent, Utilities & Khala (Dec 2026)',
    servicePeriodLabel: '2026-11-10 to 2026-12-10',
    splitMode: 'itemized',
    totalAmountPoisha: 4276900,
    totalSeatRentPoisha: 2985000,
    totalGasPoisha: 341500,
    totalInternetPoisha: 110700,
    totalElectricityPoisha: 299700,
    totalUtilityPoisha: 751900,
    totalKhalaBillPoisha: 540000,
    dueDateIso: '2026-12-10',
    createdAtUtc: nowIso,
  });

  const sharedBazars = [
    {
      id: 'bazar_nov_13_group',
      messId,
      summaryTitle: 'Bulk Rice, Oil, Chicken & Groceries',
      approvedTotalPoisha: 631000,
      purchaseDateIso: '2026-11-13',
      buyerDisplayName: 'Sabbir Hasan Shuvo, Mohammad Anayet, MD. Ismail Hossain',
    },
    {
      id: 'bazar_nov_22_meat',
      messId,
      summaryTitle: 'Beef, Fish, Lentils & Spices',
      approvedTotalPoisha: 320000,
      purchaseDateIso: '2026-11-22',
      buyerDisplayName: 'MD. Ismail Hossain',
    },
    {
      id: 'bazar_cycle_balance',
      messId,
      summaryTitle: 'Remaining Cycle Daily Bazars (Vegetables, Eggs & Fish)',
      approvedTotalPoisha: 1211500,
      purchaseDateIso: '2026-12-08',
      buyerDisplayName: 'Farhan Shahariar, Juwel, Saroar Bin Asir',
    },
  ];
  for (const bz of sharedBazars) {
    await db.doc(`messes/${messId}/sharedBazarViews/${bz.id}`).set(bz);
  }

  await db.doc(`messes/${messId}/bazarAdvances/adv_1`).set({
    id: 'adv_1',
    messId,
    memberUid: 'u_farhan',
    custodianUid: 'u_manager',
    issuedAmountPoisha: 250000,
    reconciledAmountPoisha: 150000,
    returnedAmountPoisha: 0,
    status: 'partiallyReconciled',
    createdAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/submissions/sub_pending_1`).set({
    id: 'sub_pending_1',
    messId,
    cycleId,
    uid: 'u_fahad',
    memberName: 'EH-003 Fahad Monshi',
    type: 'bazarExpense',
    fundType: 'meal',
    status: 'pending',
    title: 'Chicken, Oil & Daily Vegetables',
    originalAmountPoisha: 185000,
    fundingSource: 'personal',
    advanceAllocatedPoisha: 0,
    personalCreditPoisha: 185000,
    purchaseDateIso: todayIso,
    coBuyers: ['Juwel'],
    submittedAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/submissions/sub_bazar_group_1`).set({
    id: 'sub_bazar_group_1',
    messId,
    cycleId,
    uid: 'u_sabbir',
    memberName: 'EH-004 Sabbir Hasan Shuvo',
    type: 'bazarExpense',
    fundType: 'meal',
    status: 'approved',
    title: 'Bulk Rice, Oil, Chicken & Groceries',
    originalAmountPoisha: 631000,
    approvedAmountPoisha: 631000,
    fundingSource: 'advance',
    personalCreditPoisha: 0,
    advanceAllocatedPoisha: 631000,
    purchaseDateIso: '2026-11-13',
    coBuyers: ['Mohammad Anayet', 'MD. Ismail Hossain'],
    submittedAtUtc: hoursAgoIso(12),
  });

  const exits = [
    {
      id: 'exit_ruhul_amin',
      messId,
      memberCode: 'X',
      displayName: 'Ruhul Amin',
      securityDepositPoisha: 250000,
      returnableDepositPoisha: 200000,
      dueAuntBillPoisha: 60000,
      foodDuePoisha: 8800,
      othersDuePoisha: 13000,
      totalDuesPoisha: 81800,
      paidPoisha: 0,
      netDuePoisha: -118200,
      notes: 'Exited settlement: 2,000 returnable - 818 dues = 1,182 BDT refund owed',
      settledAtUtc: nowIso,
    },
    {
      id: 'exit_salah_uddin',
      messId,
      memberCode: 'X',
      displayName: 'Salah Uddin',
      securityDepositPoisha: 200000,
      returnableDepositPoisha: 150000,
      dueAuntBillPoisha: 60000,
      foodDuePoisha: 10000,
      othersDuePoisha: 23000,
      totalDuesPoisha: 93000,
      paidPoisha: 0,
      netDuePoisha: -57000,
      notes: 'Exited settlement: 1,500 returnable - 930 dues = 570 BDT refund owed',
      settledAtUtc: nowIso,
    },
  ];
  for (const ex of exits) {
    await db.doc(`messes/${messId}/memberExits/${ex.id}`).set(ex);
  }

  const duckParty = {
    id: 'event_duck_party',
    messId,
    cycleId,
    title: 'Duck Party',
    eventDateIso: '2026-11-28',
    notes: 'Special group feast pool (separate from daily meal rate)',
    contributions: [
      { memberName: 'Farhan Shahariar', memberUid: 'u_farhan', amountPoisha: 50000 },
      { memberName: 'Juwel', memberUid: 'u_juwel', amountPoisha: 125000 },
      { memberName: 'Mehedi Hasan', memberUid: 'u_mehedi', amountPoisha: 150000 },
      { memberName: 'Ridom Shahariar', memberUid: 'u_ridom', amountPoisha: 100000 },
      { memberName: 'Saroar Bin Asir', memberUid: 'u_soroar', amountPoisha: 100000 },
    ],
    expenses: [
      { itemName: 'Duck', amountPoisha: 120000, buyerName: 'Saroar Bin Asir' },
      { itemName: 'Paratha / Naan', amountPoisha: 55000, buyerName: 'Farhan Shahariar' },
    ],
    totalCollectedPoisha: 525000,
    totalExpensePoisha: 175000,
    remainingBalancePoisha: 350000,
    status: 'open',
    createdAtUtc: nowIso,
  };
  await db.doc(`messes/${messId}/specialEvents/${duckParty.id}`).set(duckParty);

  const matrix = computeCycleSettlementMatrix({
    messId,
    cycleId,
    cycleLabel: 'Nov 10 – Dec 10, 2026',
    startDateIso: '2026-11-10',
    endDateIso: '2026-12-10',
    carryOverBazarPoisha: -150000,
    members: memberSeedsForMatrix,
    mealOrders: ordersForMatrix,
    submissions: subsForMatrix,
    sharedBazars,
    billAllocations: billAllocsForMatrix,
    memberExits: exits,
    specialEvents: [duckParty],
    computedAtUtc: nowIso,
  });
  await db.doc(`messes/${messId}/billingCycles/${cycleId}/settlementMatrix/current`).set(matrix);

  await db.doc(`messes/${messId}/billingCycles/${cycleId}/financialSummary/current`).set({
    messId,
    cycleId,
    cycleStatus: 'open',
    approvedBazarExpensePoisha: matrix.totalBazarPoisha,
    netCashCollectionPoisha: matrix.totalTakaPoisha,
    personalBazarCreditsPoisha: 0,
    collectionGapPoisha: matrix.cashInHandPoisha,
    reconciliationDiscrepancyPoisha: 0,
    outstandingAdvancesPoisha: 100000,
    pendingSubmissionsCount: 1,
    monthlyTargetPoisha: 2100000,
  });

  await db.doc(`messes/${messId}/financialAlerts/collection_gap_${cycleId}`).set({
    id: `collection_gap_${cycleId}`,
    messId,
    kind: 'collectionGap',
    deltaPoisha: matrix.cashInHandPoisha,
    isAcknowledged: true,
    acknowledgeNote: 'Positive Cash In Hand (1,725 BDT)',
    createdAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/auditEvents/audit_seed_1`).set({
    actorUid: 'u_superadmin',
    action: 'SEED_REAL_ROSTER',
    entity: `messes/${messId}`,
    reason: 'Seeded 9 active members (EH-001..EH-009), December itemized bills, Duck Party & Exits',
    createdAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/notices/notice_1`).set({
    id: 'notice_1',
    messId,
    title: 'Billing Cycle: 10th to 10th (Asia/Dhaka)',
    body: 'Meals lock daily before Dhaka cutoffs. Housing bills split by Seat Rent + Gas + Internet + Electricity + Khala.',
    version: 2,
    publishedAtUtc: nowIso,
  });

  await db.doc(`messes/${messId}/duties/duty_1`).set({
    id: 'duty_1',
    messId,
    title: 'Daily Bazar Coordination',
    assigneeName: 'Sabbir, Anayet, Ismail',
    scheduleLabel: '10th–10th Cycle Rotation',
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
    syncedCount: 12,
    lastSyncedAtUtc: nowIso,
    lastError: null,
    updatedAtUtc: nowIso,
    updatedBy: 'u_superadmin',
  });

  console.log(
    `Seeded ${REAL_MEMBERS.length} active members (Total Taka: ${matrix.totalTakaPoisha / 100}, Total Bazar: ${matrix.totalBazarPoisha / 100}, Meals: ${matrix.totalMeals}, Housing: ${matrix.housingTotals.housingTotalPoisha / 100}) for ${messId}`,
  );
}

seed().catch((err) => {
  console.error(err);
  process.exit(1);
});
