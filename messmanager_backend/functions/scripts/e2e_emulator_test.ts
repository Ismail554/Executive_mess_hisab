/**
 * Live end-to-end verification suite against running Firebase Emulator Suite:
 * - Auth Emulator:      http://127.0.0.1:9099
 * - Firestore Emulator: http://127.0.0.1:8080
 * - Functions Emulator: http://127.0.0.1:5001
 * - Project ID:         demo-executive-mess-hisab
 *
 * Uses pure fetch against REST/callable endpoints without touching executive_mess_1.
 */

const PROJECT_ID = 'demo-executive-mess-hisab';
const AUTH_BASE = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';
const FUNCTIONS_BASE = `http://127.0.0.1:5001/${PROJECT_ID}/us-central1`;
const FIRESTORE_DOCS_BASE = `http://127.0.0.1:8080/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

const RUN_TAG = `${Date.now()}_${Math.random().toString(36).slice(2, 8)}`;
const MESS_ID = `e2e_mess_${RUN_TAG}`;
const CYCLE_ID = '2026-12';

let seq = 0;
function nextKey(prefix: string): string {
  seq += 1;
  return `e2e_${RUN_TAG}_${prefix}_${seq}`;
}

interface AuthSession {
  email: string;
  uid: string;
  idToken: string;
}

interface CallableResponse<T = Record<string, unknown>> {
  ok: boolean;
  httpStatus: number;
  result?: T;
  errorStatus?: string;
  errorMessage?: string;
  raw: unknown;
}

interface AssertionRecord {
  passed: boolean;
  name: string;
  detail?: string;
}

const assertions: AssertionRecord[] = [];

function check(condition: boolean, name: string, detail?: string): void {
  assertions.push({ passed: condition, name, detail });
  const prefix = condition ? '[PASS]' : '[FAIL]';
  const suffix = detail ? ` — ${detail}` : '';
  console.log(`${prefix} ${name}${suffix}`);
  if (!condition) {
    throw new Error(`Assertion failed: ${name}${suffix}`);
  }
}

async function signIn(email: string, password: string): Promise<AuthSession> {
  const res = await fetch(`${AUTH_BASE}/accounts:signInWithPassword?key=fake-api-key`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password, returnSecureToken: true }),
  });
  const json = (await res.json()) as Record<string, unknown>;
  if (!res.ok || typeof json.idToken !== 'string' || typeof json.localId !== 'string') {
    throw new Error(`signIn failed for ${email}: HTTP ${res.status} ${JSON.stringify(json)}`);
  }
  return { email, uid: json.localId, idToken: json.idToken };
}

async function callFunction<T = Record<string, unknown>>(
  fnName: string,
  idToken: string,
  data: Record<string, unknown>,
): Promise<CallableResponse<T>> {
  const res = await fetch(`${FUNCTIONS_BASE}/${fnName}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${idToken}`,
    },
    body: JSON.stringify({ data }),
  });
  const raw = (await res.json().catch(() => ({}))) as Record<string, unknown>;
  if (res.ok && 'result' in raw) {
    return {
      ok: true,
      httpStatus: res.status,
      result: raw.result as T,
      raw,
    };
  }
  const errObj = (raw.error ?? {}) as Record<string, unknown>;
  return {
    ok: false,
    httpStatus: res.status,
    errorStatus: typeof errObj.status === 'string' ? errObj.status : undefined,
    errorMessage: typeof errObj.message === 'string' ? errObj.message : JSON.stringify(raw),
    raw,
  };
}

function decodeFirestoreValue(val: unknown): unknown {
  if (!val || typeof val !== 'object') return val;
  const v = val as Record<string, unknown>;
  if ('nullValue' in v) return null;
  if ('booleanValue' in v) return Boolean(v.booleanValue);
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return Number(v.doubleValue);
  if ('stringValue' in v) return String(v.stringValue);
  if ('timestampValue' in v) return String(v.timestampValue);
  if ('arrayValue' in v) {
    const arr = (v.arrayValue as { values?: unknown[] } | undefined)?.values ?? [];
    return arr.map(decodeFirestoreValue);
  }
  if ('mapValue' in v) {
    const fields = (v.mapValue as { fields?: Record<string, unknown> } | undefined)?.fields ?? {};
    const out: Record<string, unknown> = {};
    for (const [k, fv] of Object.entries(fields)) {
      out[k] = decodeFirestoreValue(fv);
    }
    return out;
  }
  return v;
}

function decodeFirestoreDoc(doc: Record<string, unknown>): Record<string, unknown> {
  const fields = (doc.fields ?? {}) as Record<string, unknown>;
  const out: Record<string, unknown> = {};
  for (const [k, fv] of Object.entries(fields)) {
    out[k] = decodeFirestoreValue(fv);
  }
  if (typeof doc.name === 'string') {
    out._docName = doc.name;
    out._docId = doc.name.split('/').pop();
  }
  return out;
}

async function firestoreGetDoc(
  docPath: string,
  idToken: string,
): Promise<{ ok: boolean; status: number; data?: Record<string, unknown>; raw: unknown }> {
  const res = await fetch(`${FIRESTORE_DOCS_BASE}/${docPath}`, {
    method: 'GET',
    headers: { Authorization: `Bearer ${idToken}` },
  });
  const raw = (await res.json().catch(() => ({}))) as Record<string, unknown>;
  if (!res.ok) {
    return { ok: false, status: res.status, raw };
  }
  return { ok: true, status: res.status, data: decodeFirestoreDoc(raw), raw };
}

async function firestoreListDocs(
  collectionPath: string,
  idToken: string,
): Promise<{ ok: boolean; status: number; docs: Array<Record<string, unknown>>; raw: unknown }> {
  const res = await fetch(`${FIRESTORE_DOCS_BASE}/${collectionPath}?pageSize=100`, {
    method: 'GET',
    headers: { Authorization: `Bearer ${idToken}` },
  });
  const raw = (await res.json().catch(() => ({}))) as Record<string, unknown>;
  if (!res.ok) {
    return { ok: false, status: res.status, docs: [], raw };
  }
  const documents = Array.isArray(raw.documents) ? (raw.documents as Array<Record<string, unknown>>) : [];
  return {
    ok: true,
    status: res.status,
    docs: documents.map(decodeFirestoreDoc),
    raw,
  };
}

async function firestoreWrite(
  method: 'POST' | 'PATCH',
  path: string,
  idToken: string,
  fields: Record<string, unknown>,
): Promise<{ ok: boolean; status: number; raw: unknown }> {
  const res = await fetch(`${FIRESTORE_DOCS_BASE}/${path}`, {
    method,
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${idToken}`,
    },
    body: JSON.stringify({ fields }),
  });
  const raw = await res.json().catch(() => ({}));
  return { ok: res.ok, status: res.status, raw };
}

function isErrorCode(resp: CallableResponse, expected: string): boolean {
  return !resp.ok && resp.errorStatus === expected;
}

async function main(): Promise<void> {
  console.log(`\n=== Executive Mess Hisab Live E2E Emulator Test (mess=${MESS_ID}, cycle=${CYCLE_ID}) ===\n`);

  // 1. Sign in as Super Admin & create isolated test mess e2e_mess_live
  console.log('--- 1. Super Admin Sign-In & Mess/Cycle Creation ---');
  const superAdmin = await signIn('superadmin@mess.local', 'superadmin123');
  check(Boolean(superAdmin.idToken && superAdmin.uid), 'Super Admin Auth sign-in', `uid=${superAdmin.uid}`);

  const createMessResp = await callFunction<{ messId: string; cycleId: string }>(
    'createMessAndCycle',
    superAdmin.idToken,
    {
      messId: MESS_ID,
      messName: 'E2E Live Test Mess',
      initialCycleId: CYCLE_ID,
      cycleLabel: 'December 2026',
      idempotencyKey: nextKey('create_mess'),
    },
  );
  check(
    createMessResp.ok &&
      createMessResp.result?.messId === MESS_ID &&
      createMessResp.result?.cycleId === CYCLE_ID,
    'createMessAndCycle creates e2e_mess_live with open cycle 2026-12',
    JSON.stringify(createMessResp.result ?? createMessResp.raw),
  );

  // 2. Provision 3 brand-new accounts in e2e_mess_live
  console.log('\n--- 2. Account Provisioning & Auth Verification ---');
  const provMgr1 = await callFunction<{ uid: string; email: string }>(
    'provisionMemberAccount',
    superAdmin.idToken,
    {
      messId: MESS_ID,
      email: 'e2e_mgr@mess.local',
      password: 'password123',
      displayName: 'E2E Manager 1',
      isManager: true,
      isTreasurer: true,
      idempotencyKey: nextKey('prov_mgr1'),
    },
  );
  check(provMgr1.ok && Boolean(provMgr1.result?.uid), 'Provision e2e_mgr@mess.local (isManager: true)', `uid=${provMgr1.result?.uid}`);

  const provMgr2 = await callFunction<{ uid: string; email: string }>(
    'provisionMemberAccount',
    superAdmin.idToken,
    {
      messId: MESS_ID,
      email: 'e2e_mgr2@mess.local',
      password: 'password123',
      displayName: 'E2E Manager 2',
      isManager: true,
      isTreasurer: true,
      idempotencyKey: nextKey('prov_mgr2'),
    },
  );
  check(provMgr2.ok && Boolean(provMgr2.result?.uid), 'Provision e2e_mgr2@mess.local (isManager: true)', `uid=${provMgr2.result?.uid}`);

  const provMember = await callFunction<{ uid: string; email: string }>(
    'provisionMemberAccount',
    superAdmin.idToken,
    {
      messId: MESS_ID,
      email: 'e2e_member@mess.local',
      password: 'password123',
      displayName: 'E2E Regular Member',
      isManager: false,
      idempotencyKey: nextKey('prov_member'),
    },
  );
  check(provMember.ok && Boolean(provMember.result?.uid), 'Provision e2e_member@mess.local (regular member)', `uid=${provMember.result?.uid}`);

  const mgr1 = await signIn('e2e_mgr@mess.local', 'password123');
  const mgr2 = await signIn('e2e_mgr2@mess.local', 'password123');
  const member = await signIn('e2e_member@mess.local', 'password123');
  check(
    member.uid === provMember.result?.uid && mgr1.uid === provMgr1.result?.uid && mgr2.uid === provMgr2.result?.uid,
    'Auth Emulator sign-in works for all 3 provisioned accounts',
    `member=${member.uid}, mgr1=${mgr1.uid}, mgr2=${mgr2.uid}`,
  );

  const memberShipDoc = await firestoreGetDoc(`messes/${MESS_ID}/memberships/${member.uid}`, member.idToken);
  const memberViewDoc = await firestoreGetDoc(`messes/${MESS_ID}/memberViews/${member.uid}`, member.idToken);
  check(
    memberShipDoc.ok && memberShipDoc.data?.isActive === true && memberShipDoc.data?.isManager === false,
    `memberships/${member.uid} exists and is active regular member`,
  );
  check(
    memberViewDoc.ok && memberViewDoc.data?.postedMealBalancePoisha === 0,
    `memberViews/${member.uid} exists with initial balance 0`,
  );

  // 3. Security Rules & Authorization checks
  console.log('\n--- 3. Security Rules & Authorization Checks ---');
  const unauthProvision = await callFunction('provisionMemberAccount', member.idToken, {
    messId: MESS_ID,
    email: 'intruder@mess.local',
    password: 'password123',
    displayName: 'Intruder',
    idempotencyKey: nextKey('unauth_prov'),
  });
  check(
    isErrorCode(unauthProvision, 'PERMISSION_DENIED'),
    'Regular member calling provisionMemberAccount fails with PERMISSION_DENIED',
    `got ${unauthProvision.errorStatus}`,
  );

  const writeJournals = await firestoreWrite('POST', `messes/${MESS_ID}/journals`, member.idToken, {
    tampered: { booleanValue: true },
  });
  check(writeJournals.status === 403, 'Direct Firestore POST to journals denied (403)', `status=${writeJournals.status}`);

  const writeMemberViews = await firestoreWrite('PATCH', `messes/${MESS_ID}/memberViews/${member.uid}`, member.idToken, {
    postedMealBalancePoisha: { integerValue: '999999' },
  });
  check(writeMemberViews.status === 403, 'Direct Firestore PATCH to memberViews denied (403)', `status=${writeMemberViews.status}`);

  const writeMemberships = await firestoreWrite('PATCH', `messes/${MESS_ID}/memberships/${member.uid}`, member.idToken, {
    isManager: { booleanValue: true },
  });
  check(writeMemberships.status === 403, 'Direct Firestore PATCH to memberships denied (403)', `status=${writeMemberships.status}`);

  const writeSubmissions = await firestoreWrite(
    'POST',
    `messes/${MESS_ID}/billingCycles/${CYCLE_ID}/submissions`,
    member.idToken,
    { status: { stringValue: 'approved' } },
  );
  check(writeSubmissions.status === 403, 'Direct Firestore POST to submissions denied (403)', `status=${writeSubmissions.status}`);

  const readOtherMemberView = await firestoreGetDoc(`messes/${MESS_ID}/memberViews/${mgr1.uid}`, member.idToken);
  check(
    readOtherMemberView.status === 403,
    "Regular member reading e2e_mgr's memberViews denied (403)",
    `status=${readOtherMemberView.status}`,
  );

  const readSharedBazar = await firestoreListDocs(`messes/${MESS_ID}/sharedBazarViews`, member.idToken);
  check(readSharedBazar.ok && readSharedBazar.status === 200, 'Regular member reading sharedBazarViews succeeds (200)');

  // 4. Idempotency
  console.log('\n--- 4. Idempotency Checks ---');
  const depositIdemKey = nextKey('deposit_300k');
  const dep1 = await callFunction<{ submissionId: string; status: string }>('submitDepositTopup', member.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    amountPoisha: 300000,
    paymentMethod: 'bKash',
    transferReference: 'E2E-BKASH-001',
    idempotencyKey: depositIdemKey,
  });
  const dep2 = await callFunction<{ submissionId: string; status: string }>('submitDepositTopup', member.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    amountPoisha: 300000,
    paymentMethod: 'bKash',
    transferReference: 'E2E-BKASH-001',
    idempotencyKey: depositIdemKey,
  });
  check(
    dep1.ok && dep2.ok && Boolean(dep1.result?.submissionId) && dep1.result?.submissionId === dep2.result?.submissionId,
    'submitDepositTopup with same idempotencyKey + payload returns same submissionId',
    `submissionId=${dep1.result?.submissionId}`,
  );
  const depositSubId = dep1.result!.submissionId;

  const depConflict = await callFunction('submitDepositTopup', member.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    amountPoisha: 350000,
    paymentMethod: 'bKash',
    transferReference: 'E2E-BKASH-001',
    idempotencyKey: depositIdemKey,
  });
  check(
    isErrorCode(depConflict, 'ALREADY_EXISTS'),
    'submitDepositTopup with same idempotencyKey + different amountPoisha fails with ALREADY_EXISTS',
    `got ${depConflict.errorStatus}`,
  );

  // 5. Meal scheduling & Dhaka cutoff
  console.log('\n--- 5. Meal Scheduling & Dhaka Cutoff ---');
  const schedBreakfast = await callFunction<{ orderId: string; status: string }>('scheduleMeal', member.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    dateIso: '2027-01-15',
    slot: 'breakfast',
    enabled: true,
    guestCount: 0,
    idempotencyKey: nextKey('sched_bk'),
  });
  const schedLunch = await callFunction<{ orderId: string; status: string }>('scheduleMeal', member.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    dateIso: '2027-01-15',
    slot: 'lunch',
    enabled: true,
    guestCount: 0,
    idempotencyKey: nextKey('sched_ln'),
  });
  check(
    schedBreakfast.ok &&
      schedBreakfast.result?.status === 'scheduled' &&
      schedLunch.ok &&
      schedLunch.result?.status === 'scheduled',
    'Schedule breakfast and lunch for future date 2027-01-15 succeeds',
  );

  const schedPast = await callFunction('scheduleMeal', member.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    dateIso: '2020-01-01',
    slot: 'lunch',
    enabled: true,
    guestCount: 0,
    idempotencyKey: nextKey('sched_past'),
  });
  check(
    isErrorCode(schedPast, 'FAILED_PRECONDITION'),
    'Schedule meal for past date 2020-01-01 fails with FAILED_PRECONDITION',
    `got ${schedPast.errorStatus}`,
  );

  // 6. Full V4 Accounting Lifecycle & Edge Cases
  console.log('\n--- 6. Full V4 Accounting Lifecycle & Edge Cases ---');

  // 6a. Approve member's 300000 deposit
  const approveDeposit = await callFunction<{ submissionId: string; status: string }>(
    'reviewSubmission',
    mgr1.idToken,
    {
      messId: MESS_ID,
      cycleId: CYCLE_ID,
      submissionId: depositSubId,
      decision: 'approve',
      idempotencyKey: nextKey('approve_dep'),
    },
  );
  check(
    approveDeposit.ok && approveDeposit.result?.status === 'approved',
    'Manager approves member 300000 deposit',
  );

  const summaryAfterDep = await firestoreGetDoc(
    `messes/${MESS_ID}/billingCycles/${CYCLE_ID}/financialSummary/current`,
    mgr1.idToken,
  );
  check(
    summaryAfterDep.ok && summaryAfterDep.data?.netCashCollectionPoisha === 300000,
    'financialSummary/current netCashCollectionPoisha === 300000',
    `actual=${summaryAfterDep.data?.netCashCollectionPoisha}`,
  );

  const mvAfterDep = await firestoreGetDoc(`messes/${MESS_ID}/memberViews/${member.uid}`, member.idToken);
  check(
    mvAfterDep.ok && mvAfterDep.data?.postedMealBalancePoisha === 300000,
    'memberViews postedMealBalancePoisha === 300000',
    `actual=${mvAfterDep.data?.postedMealBalancePoisha}`,
  );

  const journalsAfterDep = await firestoreListDocs(`messes/${MESS_ID}/journals`, mgr1.idToken);
  const depJournal = journalsAfterDep.docs.find((j) => j.sourceRef === depositSubId);
  const depLines = (depJournal?.lines as Array<{ side: string; amountPoisha: number }> | undefined) ?? [];
  const depDebits = depLines.filter((l) => l.side === 'debit').reduce((s, l) => s + l.amountPoisha, 0);
  const depCredits = depLines.filter((l) => l.side === 'credit').reduce((s, l) => s + l.amountPoisha, 0);
  check(
    Boolean(depJournal) && depLines.length >= 2 && depDebits === 300000 && depDebits === depCredits,
    'journals has balanced entry for approved deposit (debits === credits === 300000)',
    `debits=${depDebits}, credits=${depCredits}`,
  );

  // 6b. Duplicate approval on same submissionId
  const dupApprove = await callFunction('reviewSubmission', mgr1.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    submissionId: depositSubId,
    decision: 'approve',
    idempotencyKey: nextKey('dup_approve_dep'),
  });
  check(
    isErrorCode(dupApprove, 'FAILED_PRECONDITION'),
    'Duplicate approval on same submissionId fails with FAILED_PRECONDITION',
    `got ${dupApprove.errorStatus}`,
  );

  // 6c. Bazar advance + mixed bazar + collection gap alert + sharedBazarViews
  const issueAdv = await callFunction<{ advanceId: string; status: string }>('issueBazarAdvance', mgr1.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    memberUid: member.uid,
    amountPoisha: 200000,
    reference: 'E2E-ADV-001',
    idempotencyKey: nextKey('issue_adv'),
  });
  check(
    issueAdv.ok && Boolean(issueAdv.result?.advanceId) && issueAdv.result?.status === 'open',
    'Manager issues 200000 bazar advance to e2e_member',
    `advanceId=${issueAdv.result?.advanceId}`,
  );
  const advanceId = issueAdv.result!.advanceId;

  const submitMixedBazar = await callFunction<{ submissionId: string; status: string }>(
    'submitBazarInvoice',
    member.idToken,
    {
      messId: MESS_ID,
      cycleId: CYCLE_ID,
      title: 'E2E Mixed Bazar (Beef, Rice & Oil)',
      originalAmountPoisha: 220000,
      fundingSource: 'mixed',
      advanceId,
      advanceAllocatedPoisha: 200000,
      personalCreditPoisha: 20000,
      purchaseDateIso: '2026-12-12',
      notes: '200000 from advance + 20000 personal',
      idempotencyKey: nextKey('submit_mixed_bazar'),
    },
  );
  check(
    submitMixedBazar.ok && Boolean(submitMixedBazar.result?.submissionId),
    'e2e_member submits mixed bazar (220000 = 200000 advance + 20000 personal)',
    `submissionId=${submitMixedBazar.result?.submissionId}`,
  );
  const mixedSubId = submitMixedBazar.result!.submissionId;

  const approveMixedBazar = await callFunction<{ status: string; approvedAmountPoisha: number }>(
    'reviewBazarInvoice',
    mgr1.idToken,
    {
      messId: MESS_ID,
      cycleId: CYCLE_ID,
      submissionId: mixedSubId,
      decision: 'approve',
      idempotencyKey: nextKey('approve_mixed_bazar'),
    },
  );
  check(
    approveMixedBazar.ok && approveMixedBazar.result?.status === 'approved',
    'e2e_mgr approves mixed bazar invoice',
  );

  const advDoc = await firestoreGetDoc(`messes/${MESS_ID}/bazarAdvances/${advanceId}`, mgr1.idToken);
  check(
    advDoc.ok && advDoc.data?.status === 'reconciled',
    'Bazar advance status is reconciled',
    `status=${advDoc.data?.status}`,
  );

  const mvAfterBazar = await firestoreGetDoc(`messes/${MESS_ID}/memberViews/${member.uid}`, member.idToken);
  check(
    mvAfterBazar.ok && mvAfterBazar.data?.postedMealBalancePoisha === 320000,
    'Member postedMealBalancePoisha === 320000 (+20000 personal only, not 220000)',
    `actual=${mvAfterBazar.data?.postedMealBalancePoisha}`,
  );

  const summaryAfterBazar = await firestoreGetDoc(
    `messes/${MESS_ID}/billingCycles/${CYCLE_ID}/financialSummary/current`,
    mgr1.idToken,
  );
  check(
    summaryAfterBazar.ok &&
      summaryAfterBazar.data?.approvedBazarExpensePoisha === 220000 &&
      summaryAfterBazar.data?.collectionGapPoisha === 80000,
    'approvedBazarExpensePoisha === 220000 and collectionGapPoisha === 80000 (D - C = 300000 - 220000)',
    `expense=${summaryAfterBazar.data?.approvedBazarExpensePoisha}, gap=${summaryAfterBazar.data?.collectionGapPoisha}`,
  );

  const gapAlert = await firestoreGetDoc(
    `messes/${MESS_ID}/financialAlerts/collection_gap_${CYCLE_ID}`,
    mgr1.idToken,
  );
  check(
    gapAlert.ok && gapAlert.data?.deltaPoisha === 80000,
    `financialAlerts/collection_gap_${CYCLE_ID} exists with deltaPoisha === 80000`,
    `delta=${gapAlert.data?.deltaPoisha}`,
  );

  const sharedBazarList = await firestoreListDocs(`messes/${MESS_ID}/sharedBazarViews`, member.idToken);
  const foundShared = sharedBazarList.docs.find((d) => d.id === mixedSubId);
  check(
    sharedBazarList.ok && Boolean(foundShared) && foundShared?.approvedTotalPoisha === 220000,
    'sharedBazarViews contains approved mixed bazar',
    `foundId=${foundShared?.id}, total=${foundShared?.approvedTotalPoisha}`,
  );

  // 6d. Multi-manager self-approval safeguard
  const mgrBazarSub = await callFunction<{ submissionId: string }>('submitBazarInvoice', mgr1.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    title: 'E2E Manager Personal Bazar',
    originalAmountPoisha: 50000,
    fundingSource: 'personal',
    personalCreditPoisha: 50000,
    purchaseDateIso: '2026-12-12',
    idempotencyKey: nextKey('mgr_bazar_sub'),
  });
  check(mgrBazarSub.ok && Boolean(mgrBazarSub.result?.submissionId), 'e2e_mgr submits 50000 personal bazar invoice');
  const mgrBazarSubId = mgrBazarSub.result!.submissionId;

  const selfApprove = await callFunction('reviewBazarInvoice', mgr1.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    submissionId: mgrBazarSubId,
    decision: 'approve',
    idempotencyKey: nextKey('mgr_self_approve'),
  });
  check(
    isErrorCode(selfApprove, 'PERMISSION_DENIED'),
    'e2e_mgr self-approval blocked by multi-manager safeguard (PERMISSION_DENIED)',
    `got ${selfApprove.errorStatus}`,
  );

  const adjustNoReason = await callFunction('reviewBazarInvoice', mgr2.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    submissionId: mgrBazarSubId,
    decision: 'adjustApprove',
    approvedAmountPoisha: 45000,
    reason: '',
    idempotencyKey: nextKey('mgr2_adj_noreason'),
  });
  check(
    isErrorCode(adjustNoReason, 'INVALID_ARGUMENT'),
    'e2e_mgr2 adjustApprove without reason fails with INVALID_ARGUMENT',
    `got ${adjustNoReason.errorStatus}`,
  );

  const adjustWithReason = await callFunction<{
    submissionId: string;
    status: string;
    approvedAmountPoisha: number;
  }>('reviewBazarInvoice', mgr2.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    submissionId: mgrBazarSubId,
    decision: 'adjustApprove',
    approvedAmountPoisha: 45000,
    reason: 'Adjusted receipt',
    idempotencyKey: nextKey('mgr2_adj_ok'),
  });
  check(
    adjustWithReason.ok &&
      adjustWithReason.result?.status === 'adjustedApproved' &&
      adjustWithReason.result?.approvedAmountPoisha === 45000,
    'e2e_mgr2 adjustApprove with reason succeeds with status adjustedApproved',
  );

  const mgrSubDoc = await firestoreGetDoc(
    `messes/${MESS_ID}/billingCycles/${CYCLE_ID}/submissions/${mgrBazarSubId}`,
    mgr2.idToken,
  );
  check(
    mgrSubDoc.ok &&
      mgrSubDoc.data?.originalAmountPoisha === 50000 &&
      mgrSubDoc.data?.approvedAmountPoisha === 45000 &&
      mgrSubDoc.data?.status === 'adjustedApproved',
    'Adjusted submission preserves originalAmountPoisha === 50000',
    `original=${mgrSubDoc.data?.originalAmountPoisha}, approved=${mgrSubDoc.data?.approvedAmountPoisha}`,
  );

  // 6e. Housing bill isolation
  const housingBill = await callFunction<{ billId: string }>('createHousingBill', mgr1.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    title: 'E2E December Housing Bill',
    servicePeriodLabel: '2026-12-01 to 2026-12-31',
    totalAmountPoisha: 100000,
    dueDateIso: '2026-12-25',
    participantUids: [member.uid, mgr1.uid],
    idempotencyKey: nextKey('housing_bill'),
  });
  check(housingBill.ok && Boolean(housingBill.result?.billId), 'createHousingBill (100000 split across 2) succeeds');

  const mvAfterHousing = await firestoreGetDoc(`messes/${MESS_ID}/memberViews/${member.uid}`, member.idToken);
  check(
    mvAfterHousing.ok &&
      mvAfterHousing.data?.housingDuePoisha === 50000 &&
      mvAfterHousing.data?.postedMealBalancePoisha === 320000,
    'Housing bill isolation: e2e_member housingDuePoisha === 50000 and postedMealBalancePoisha unchanged (320000)',
    `housingDue=${mvAfterHousing.data?.housingDuePoisha}, mealBal=${mvAfterHousing.data?.postedMealBalancePoisha}`,
  );

  // 6f. Cash reconciliation & Cycle Close
  const recon = await callFunction<{ reconciliationId: string; discrepancyPoisha: number }>(
    'recordCashReconciliation',
    mgr1.idToken,
    {
      messId: MESS_ID,
      cycleId: CYCLE_ID,
      custodianUid: mgr1.uid,
      countedCashPoisha: 1000,
      notes: 'Intentional E2E mismatch',
      idempotencyKey: nextKey('recon'),
    },
  );
  check(
    recon.ok && typeof recon.result?.discrepancyPoisha === 'number' && recon.result.discrepancyPoisha !== 0,
    'recordCashReconciliation records non-zero discrepancy',
    `discrepancy=${recon.result?.discrepancyPoisha}`,
  );

  const summaryAfterRecon = await firestoreGetDoc(
    `messes/${MESS_ID}/billingCycles/${CYCLE_ID}/financialSummary/current`,
    mgr1.idToken,
  );
  check(
    summaryAfterRecon.ok && summaryAfterRecon.data?.reconciliationDiscrepancyPoisha !== 0,
    'financialSummary/current reconciliationDiscrepancyPoisha !== 0',
    `actual=${summaryAfterRecon.data?.reconciliationDiscrepancyPoisha}`,
  );

  const toClosing = await callFunction<{ status: string }>('transitionBillingCycle', mgr1.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    targetStatus: 'closing',
    idempotencyKey: nextKey('cycle_closing'),
  });
  check(
    toClosing.ok && toClosing.result?.status === 'closing',
    'transitionBillingCycle open -> closing succeeds',
  );

  const closeNoReason = await callFunction('transitionBillingCycle', mgr1.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    targetStatus: 'closed',
    reason: '',
    idempotencyKey: nextKey('cycle_close_noreason'),
  });
  check(
    isErrorCode(closeNoReason, 'FAILED_PRECONDITION'),
    'transitionBillingCycle closing -> closed without reason fails with FAILED_PRECONDITION',
    `got ${closeNoReason.errorStatus}`,
  );

  const closeWithReason = await callFunction<{ status: string }>('transitionBillingCycle', mgr1.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    targetStatus: 'closed',
    reason: 'Verified discrepancy accepted',
    idempotencyKey: nextKey('cycle_close_ok'),
  });
  check(
    closeWithReason.ok && closeWithReason.result?.status === 'closed',
    'transitionBillingCycle closing -> closed with reason succeeds',
  );

  const statementDoc = await firestoreGetDoc(
    `messes/${MESS_ID}/billingCycles/${CYCLE_ID}/memberStatements/${member.uid}`,
    member.idToken,
  );
  check(
    statementDoc.ok && statementDoc.data?.uid === member.uid && typeof statementDoc.data?.finalMealChargePoisha === 'number',
    `memberStatements/${member.uid} snapshot created on cycle close`,
    `charge=${statementDoc.data?.finalMealChargePoisha}`,
  );

  const closedDeposit = await callFunction('submitDepositTopup', member.idToken, {
    messId: MESS_ID,
    cycleId: CYCLE_ID,
    amountPoisha: 10000,
    paymentMethod: 'cash',
    idempotencyKey: nextKey('closed_dep'),
  });
  check(
    isErrorCode(closedDeposit, 'FAILED_PRECONDITION'),
    'Subsequent submitDepositTopup into closed cycle fails with FAILED_PRECONDITION',
    `got ${closedDeposit.errorStatus}`,
  );

  // 6g. Super Admin governance calls on e2e_mess_live
  const updatePerms = await callFunction<{ targetUid: string; updated: boolean }>(
    'updateMembershipPermissions',
    superAdmin.idToken,
    {
      messId: MESS_ID,
      targetUid: member.uid,
      isActive: true,
      isResident: true,
      isMealEligible: true,
      isBillEligible: true,
      isManager: false,
      isTreasurer: false,
      isAuditor: false,
      isCookView: true,
      reason: 'E2E governance permission update',
      idempotencyKey: nextKey('update_perms'),
    },
  );
  check(
    updatePerms.ok && updatePerms.result?.updated === true,
    'Super Admin updateMembershipPermissions succeeds on e2e_mess_live',
  );

  const createPolicy = await callFunction<{ policyId: string }>('createPolicyVersion', superAdmin.idToken, {
    messId: MESS_ID,
    effectiveFromIso: '2027-01-01',
    breakfastWeightUnits: 50,
    lunchWeightUnits: 100,
    dinnerWeightUnits: 100,
    guestMode: 'equal',
    refundDeadlineDay: 5,
    idempotencyKey: nextKey('create_policy'),
  });
  check(
    createPolicy.ok && Boolean(createPolicy.result?.policyId),
    'Super Admin createPolicyVersion succeeds on e2e_mess_live',
    `policyId=${createPolicy.result?.policyId}`,
  );

  const passedCount = assertions.filter((a) => a.passed).length;
  console.log(`\n=== ALL ${passedCount}/${assertions.length} E2E ASSERTIONS PASSED ===\n`);
}

main().catch((err) => {
  const passedCount = assertions.filter((a) => a.passed).length;
  console.error(`\nE2E TEST FAILED (${passedCount}/${assertions.length} passed before abort):`, err);
  process.exit(1);
});
