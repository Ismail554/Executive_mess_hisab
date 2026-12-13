# Executive Mess Hisab — V4 Product & Development Specification

## 1. Product vision
Build **Executive Mess Hisab**, a mobile-first internal shared-living platform for managing meals, grocery shopping (bazar), funds, rent, utilities, occupancy and household operations. Prioritize transparent finances, fast everyday workflows, and reliable records over commercial SaaS complexity. Support one mess initially, while enforcing mess-scoped data and permissions throughout. Use BDT/poisha and Asia/Dhaka as configurable defaults.

### Interfaces and responsibilities
- **Member workspace:** one-tap meal scheduling, guest requests, payment and purchase submissions, personal balances and statements, bill payments, notices, duty roster and disputes.
- **Manager workspace:** same resident features if eligible, plus meal counts for the cook, bazar assignments, spending, submission review, bills, reconciliation and cycle close/handover.
- **Admin/governance web panel:** provision accounts, manage membership and effective-dated policies, assign permissions, inspect logs, review exceptions and export data.
- Optional Treasurer and Auditor permission presets; do not force separate roles on a small mess. Separate a user's operational privileges from residence, meal participation and bill eligibility. All permissions and scopes enforced server-side.

### Confirmed V4 business decisions (supersede previous defaults)
1. Any active member may purchase bazar at any time, without assignment or preauthorization; submit an itemized invoice (or manager-policy-permitted quick total) for review. Approved personal spending is always credited to the purchaser's meal fund, never automatically reimbursed in cash.
2. Managers may issue bazar advances, with explicit member custody and reconciliation. Mixed cash advance and personal funding is supported.
3. Managers can adjust and approve immediately with a mandatory reason and notification. Member acknowledgment is not a precondition; disputes are allowed after posting. Preserve original payload and approved revision.
4. Members see all approved mess bazar expenses through a sanitized shared view, but only their own balances, financial statements and private payment evidence. Managers see operational finances across the mess within their permissions.
5. Flexible concurrent managers; operational control includes monthly meal fund target, meals, spending, advances, approvals, bills, refunds, reconciliation, and closing. Super Admin provisions accounts, grants/revokes authority and provides governance. Manager control does not bypass server-side checks, immutable journals, privacy or closed-period protections. No self-elevation of permissions.
6. Managers set a different meal-fund target each cycle. Default proposed basis is net approved cycle contributions (cash deposits plus personal bazar credits, minus reversals/refunds attributable to those contributions); show opening balance and estimated available balance separately. Manager may choose available-balance target instead via versioned policy. Do not count carry-forward as a new cash collection.
7. At month-end, members choose refund (subject to verified available surplus and liquidity, with manager processing) or carry forward. Default if no choice is submitted: carry forward; configurable deadline and reminders. No automatic cash disbursement.
8. Start with one Executive Mess, using isolated multi-mess architecture. Meal funds and housing funds are separate; no cross-fund transfers or automatic offsets. BDT and Asia/Dhaka remain defaults.
9. Immediately alert managers when approved bazar cost and actual cycle meal cash collection differ, alongside a separate funding-coverage metric and actual accounting discrepancy alerts. Never manufacture a balancing entry just to remove a gap.

## 2. Daily operations and meal engine
- Configurable meal slots and integer-scaled weights (e.g., breakfast 0.5, lunch/dinner 1). Store rule versions with effective dates. Use server time for per-slot cutoffs; retain the local time zone. Never apply a new policy retroactively.
- Support recurring weekly preferences, date-specific overrides, vacation/date-range pause, bulk scheduling and guest quantities. Order precedence: explicit date override > vacation pause > recurring preference > default. A vacation cannot change already locked meals.
- Model meal orders as scheduled, locked, cancelled or chargeable/finalized. A no-show after cutoff remains chargeable under the configured policy unless a recorded exception is approved. Never infer chargeable units from physical attendance without a policy.
- Show tomorrow's planned counts, today's locked counts, guest counts and weighted chargeable counts separately. Give cook/meal coordinator a read-only count view without private balances.
- Post-cutoff manager overrides require reason, actor, timestamp and member notification. Preserve prior records. Offline actions display pending until server validation; reject late or stale changes.
- Display running meal rate as provisional; distinguish posted balance, estimated meal liability and forecast month-end balance. Use optional low-fund reminders and manual support arrangements, not automatic denial of meals.

## 3. Financial kernel
Use actual balanced double-entry journals, not mutable balance fields. Each posted journal contains immutable entries with account, debit/credit, amount in integer minor units, currency, mess ID, cycle ID, transaction ID and source reference. Debits equal credits within each journal. Use transaction boundaries, unique source event/idempotency constraints and a consistent sign convention. Reverse and replace erroneous posted journals; never edit or delete them. Pending submissions are not posted financial activity.

### Accounts and postings
Maintain per-member meal-fund and housing-fund liability subaccounts, member receivables for deficits, cash/bank/mobile-wallet accounts (including cash custodian), supplier payables, meal-cost clearing, housing-cost clearing, prepayments and a designated surplus/reserve account. A credit balance represents funds held for a member. Normalize debit balances into receivables in financial reporting as appropriate. Show user-facing net balance without obscuring the underlying account classification.

| Event | Debit | Credit |
|---|---|---|
| Approved member meal deposit | Actual cash/bank/wallet account | Member meal fund |
| Bazar from mess pool | Meal-cost clearing | Actual cash/bank/wallet |
| Approved member-funded bazar, credited to fund | Meal-cost clearing | Member meal fund |
| Bazar advance issued | Member bazar advance receivable | Actual cash account |
| Approved advance-funded portion of bazar | Meal-cost clearing | Member bazar advance receivable |
| Approved personal portion of mixed purchase | Meal-cost clearing | Member meal fund |
| Unspent advance physically returned and confirmed | Actual cash account | Member bazar advance receivable |
| Final meal allocation | Member meal fund / receivable | Meal-cost clearing |
| Rent/utility charge | Member housing fund / receivable | Housing-cost clearing |
| Approved housing deposit | Actual cash/bank/wallet | Member housing fund |
| Member fund refund | Member fund | Actual cash/bank/wallet |
| Manager cash handover | Incoming custodian cash | Outgoing custodian cash |

For housing expenses paid by the mess, debit housing-cost clearing and credit cash or supplier payable; settlement of a supplier payable debits payable and credits cash. For a prepaid recharge tracked by consumption, debit prepaid asset and credit cash; recognition debits housing-cost clearing and credits prepaid asset. In immediate recharge-split mode, allocate directly as an expense instead; never charge the same recharge again on consumption. Member receivables and supplier payables must remain visible until settled. Personal bazar spending is credited only to the meal fund; a later approved refund of available surplus is a separate transaction. Never credit the advance-funded portion or recognize the expense twice. Meal and housing funds cannot offset one another.

### Payment and purchase workflow
- `DEPOSIT_TOPUP`, `BAZAR_EXPENSE` (formerly `BAZAR_REIMBURSEMENT`), `HOUSING_PAYMENT`, `REFUND_REQUEST` are distinct submission types. Separate meal and housing payments and receipts; never automatically move money between funds.
- Original payload and receipt are retained, separate from approved revisions. Status: pending, needs clarification, approved, adjusted-approved, rejected, withdrawn (pre-posting only), reversed (with reversal reference).
- Record actual recipient/custodian, payment method, transfer reference, purchase date, posting date, allocation and receipt. Warn on duplicate payment references/receipts; use hard uniqueness only when references are reliable and correctly scoped.
- Manager adjustments require explanation and notify the member immediately after posting; members can dispute them, but approval does not wait for member confirmation. Proposed safeguard: where another approver exists, manager self-submissions require independent review. Single-manager exceptions are explicitly flagged for administrator review. Any authorized manager may approve another member’s invoice.
- Cash/bank reconciliation: compare journal balance with counted cash or external statement by custodian/account; record discrepancy and require an explicit adjustment review. No unexplained balance-reset button. Handover requires both parties' confirmation and preserves unresolved discrepancies.

### Meal rate and rounding
Define C = allocatable recognized meal expense (net of discounts/refunds), M = weighted chargeable resident meals, G = weighted chargeable guest meals.
- Equal guest mode: rate = C/(M+G). Guest charges go to host's meal account, with separate line items.
- Fixed guest mode: F = sum of fixed guest charges; when M > 0, rate = max(0,C-F)/M. Excess F-C is posted to explicit surplus under the agreed policy. If fixed guest charges are insufficient and M=0, send residual cost to a configured reserve or approved carry-forward allocation; do not erase the expense.
- Surcharge mode: S = sum of guest surcharges; if surcharges subsidize meal expense, rate = max(0,C-S)/(M+G). Guest charges = weighted base rate plus surcharge. If surcharge goes to a separate reserve instead, base rate = C/(M+G), with surcharge posted separately. Never recursively compute guest revenue from a rate that depends on that same revenue.
- If denominators are zero, show rate unavailable and require explicit treatment for nonzero costs before close. Handle net refunds/negative costs through a documented policy.
- Use exact integer/rational allocation with deterministic largest-remainder distribution at final settlement, or a declared rounding variance account. Sum of allocations plus explicit residual/surplus must reconcile exactly.
- During the month, show posted meal balance and estimated available balance (posted net balance minus unposted estimated charges). For the proposed default contribution target, suggested target top-up = max(0, monthly target - net approved cycle contributions); display the separate estimated available balance and projected deficit. For an available-balance target, suggested top-up = max(0, target - estimated available balance). Target changes require audit, effective dates and member notifications. Once final charges are posted, do not subtract those charges again. Housing funds and dues remain separate.

### Bazar advance and invoice lifecycle (V4)
- `issueBazarAdvance`: manager records actual disbursement, member, custodian, amount, date and reference; debit member advance receivable, credit actual cash. Advance status: OPEN, PARTIALLY_RECONCILED, RECONCILED; cancellation before disbursement only, otherwise record a return/reversal. Member confirms receipt or disputes it; do not infer cash transfer from a draft.
- `submitBazarInvoice`: any active member records purchase date, line items, quantity/unit/unit price, original total, personal or advance/mixed funding, advance reference(s), receipt and notes. No assignment required; pending invoices do not affect balances or expenses.
- `reviewBazarInvoice`: approve full amount, adjust-and-approve, reject or request clarification. Approved line items and approved funding allocation must sum to approved total. Preserve original immutable payload, decision reason, actor, timestamp and revisions. Adjusted amount alone must not silently change funding classification; explicitly review split and explain any reallocation. Cap allocation to outstanding confirmed advance; no negative credits. Approve once only, atomically post journal, update views and send notification via outbox.
- `recordAdvanceReturn`: manager verifies physical return; record separate cash receipt and reduce outstanding advance. Example: advance 2,000, approved purchase 1,750, returned cash 250 => 1,750 expense, zero meal-fund credit, zero outstanding advance. Advance 2,000 and approved expense 2,200 => 2,000 advance allocation and 200 personal credit. Unreturned cash remains a receivable; no automatic return posting. Allow multiple invoices/returns against the same advance; concurrent reconciliation must not overspend it.
- Members can view their own advance history, outstanding cash and invoice status. Manager can reconcile, dispute, investigate and document approved exceptions; no unexplained write-offs.

### Immediate financial mismatch and collection alerts (V4)
Maintain server-computed, cycle-scoped integer-poisha metrics after each committed relevant mutation:
- C = net recognized meal/bazar expense (approved only; exclude rent/utilities, exclude unspent advances).
- D = net approved external meal cash collections posted this cycle (actual deposits, net deposit reversals; display refunds separately, and show net cash after refunds). Do not include opening balance, personal bazar credits, advances or custodian transfers as cash collected.
- P = net approved personally funded bazar credits; show D + P as current-cycle meal contributions, not cash. Show net opening member fund balance, refunds, committed meal charges, cash availability, receivables/payables and advances separately. A funding comparison including prior-cycle funds should exclude nonspendable/reserved liabilities and clearly state its basis; never label funding as actual cash.
- Required direct comparison: collection gap = D - C. If nonzero, immediately enqueue a manager alert after commit, even if an expected timing or noncash difference. Negative = expense exceeds collection; positive = collection exceeds expense, not necessarily surplus available for refunds. Label this an operational collection difference, not missing money. Show cash collection, personal credit, expense, gap and contextual causes. Retain a persistent current alert and notify on opening, changed gap, sign change, or resolution; deduplicate retries and group notifications per committed event, never send a duplicate per listener/device. Proposed default: notify every distinct changed gap, configurable delivery grouping only if manager accepts it.
- Actual reconciliation discrepancy = verified physical cash/external account balance minus expected ledger cash for the same account and as-of time. Journal debits must equal credits; reject unbalanced journals before posting, log failures and alert on integrity-check failure. Compare balance projections to journals periodically and after relevant writes as practical. Outstanding advances, pending approvals and late bill accrual are separate indicators, not missing cash by themselves.
- Create/update alert and notification outbox record transactionally with invoice approval, deposit approval, reversal, refunds and any other relevant mutations. FCM after commit (best-effort delivery; durable in-app alert authoritative). Send to all currently authorized managers; deep-link to drill-down. No sensitive balances in lock-screen text by default. Record acknowledged/resolved timestamps, actors and notes; acknowledge does not erase discrepancy. Recalculate from authoritative journal data, never use stale client totals. Reconciliation discrepancy must be resolved or explicitly documented and approved before close; a normal nonzero collection gap alone does not block close.

## 4. Housing, occupancy and utility engine
- Manage rooms, seats, resident stay intervals, room changes, temporary absence, move-in/out and refundable security deposits. Security deposits are separate liabilities, not income or meal top-ups.
- Define eligibility independently for meals, rent and each bill. A non-eating resident can still owe rent. Absence does not automatically exempt rent or shared utilities.
- Split strategies: equal, pro-rata occupancy days, room/seat weighted, metered usage, fixed/percentage override and fixed personal add-ons. Apply personal add-ons first and split the remaining shared amount; validate exact totals, eligible participants, and nonnegative shares unless explicitly handling credits.
- Recurring bill templates for rent, Wi-Fi, cook, cleaning, maintenance and subscriptions. Templates generate reviewable drafts, not unchecked duplicate charges. Store service-period start/end, issue date, due date, payment state, recognition cycle and posting cycle separately.
- Late postpaid bills for a frozen period: use historical membership/room snapshot to determine shares, then post dated adjustments in the next open cycle referencing original service period. Never write into frozen cycles. Former members retain limited access to statements/dues or receive statements separately.
- Move-out settlement includes deposit returns, deductions with evidence and consent/review, remaining dues, unresolved later bills and refund status. Keep historical identity and participation records even when login is deactivated.

## 5. Cycle lifecycle and settlement
States: `DRAFT`, `OPEN`, `CLOSING`, `CLOSED` (immutable). Define state transition permissions and guards. Permit at most one open operating cycle per mess; allow future draft cycles. Freeze new writes while closing; in-flight financial events must serialize against the cycle state. A failed close rolls back cleanly; authorized cancellation of an unposted closing attempt restores OPEN and records the reason.
1. Validate locked meal quantities and policy versions.
2. Resolve pending submissions or explicitly defer eligible items with reason and reference. Reconcile recognized expense, advances and prepaid balances.
3. Verify rent/utilities and occupancy eligibility. Identify unbilled service periods and later-bill handling.
4. Reconcile cash, bank, custodian balances, payables and receivables; document accepted outstanding items.
5. Preview member meal and housing statements, guest charges, rounding, surplus, deposit liabilities and cash handover separately. Provide configurable review/dispute period.
6. Atomically post final journal entries and immutable settlement snapshots, then close the cycle when the operation fits Firestore transaction limits. Otherwise use the staged, resumable settlement protocol in Section 8; publish all final results through one atomic commit marker. Prevent duplicate close on retry. Carry ledger balances forward naturally, without duplicating money via opening-balance journals. Create the next cycle from applicable policies and eligibility.
7. Export statements and closing summary; future corrections are linked adjustment journals in an open cycle. Handover confirmation is a separate traceable custody event.

### Member refund/carry-forward choice
After final meal charges are known, members can choose carry forward or request a refund up to verified positive meal-fund balance; negative balances remain dues. Collect preferences before closing if useful, but validate the final amount only after settlement. Default carry forward if no choice is submitted. Manager checks available unreserved credit and sufficient liquidity (including liabilities), approves and reserves the amount in a transaction to prevent double spending. If payout is not yet made, status remains pending/approved-reserved; no cash reduction until confirmed disbursement. Record payout method, amount, custodian, reference, and date; post debit member meal fund and credit actual cash in the next open cycle with original-cycle reference when old cycle is frozen. Release reservation on rejection/cancellation; prevent duplicate payout. Carry-forward is the existing ledger balance, not a new deposit or journal. If cash is insufficient, explain delay and allow partial payout only with member agreement; no forced refund or cross-fund offsets. Member sees refund and remaining available balance separately.

## 6. Household operations and lightweight intelligence
- Shopping list and rotation, assign buyer/date, estimate and compare budget, item categories, optional receipt/quantity/unit price. Allow quick total-only logging for small purchases. Do not count a bazar task as an expense until a valid financial event is posted.
- Cook's daily meal-count view, cleaning/maintenance duty rotation, notices and household rules with version history, issue reporting, polls if useful.
- Expense trends, cost per weighted meal, month-over-month comparisons, top spending categories, budget warnings, upcoming bills and outstanding balances. Explain projections and never present an estimate as a final amount.
- Notifications for cutoff, changed meal, submitted/adjusted invoice, upcoming bill, duty, dispute response and settlement. Deliver from transactional outbox; deduplicate and allow preferences. Avoid exposing individual financial information in shared notices.
- Optional later: pantry/inventory with opening/closing stock and consumption-based costing (if enabled, do not count both purchases and consumption as expenses), receipt OCR as an editable draft, exports and read-only shared display. No automated AI-generated financial postings.

## 7. Mobile-first UX
Member bottom navigation: Home, Meals, Wallet, Bills, More. Home prioritizes next meal toggles, cutoff, available meal balance, suggested top-up, and upcoming housing dues. Wallet shows deposit, purchase submission, transaction history and separate meal/housing balances. Manager adds a role-based action workspace with today's locked counts, tomorrow's plan, pending invoices, bazar shortcuts, cash reconciliation and alerts, collection-gap breakdown, per-member monthly target status, outstanding advances and refund queue. Use clear empty/loading/error states, Bangla/English localization, BDT formatting, accessible contrast and touch targets. For financial writes show pending/confirmed state and preserve input on error. Never rely on UI hiding for security.

## 8. Implementation architecture — Firebase, Flutter and React

### Confirmed stack
- Mobile: Flutter (one role-adaptive Android/iOS app for managers and members).
- Admin: React + TypeScript web application. Suggested defaults: Vite, Tailwind CSS and Firebase Hosting.
- Backend: Firebase Authentication, Cloud Firestore, Cloud Functions for Firebase (TypeScript, 2nd gen), Cloud Storage for Firebase, Firebase Cloud Messaging, App Check and Cloud Scheduler for scheduled functions.
- Suggested mobile defaults: Riverpod, feature-first architecture, repository/service boundaries and immutable typed models.
- Use Firebase Emulator Suite for development and integration tests; separate development and production Firebase projects. Use BDT integer poisha, Asia/Dhaka local cutoff rules and UTC timestamps for storage. Verify billing requirements for deployed services; plan budgets and alerts (alerts are not spending caps).

### Data flow and authorization
Flutter and React authenticate with Firebase Auth and read authorized, scoped Firestore views in real time. All authoritative mutations (meal scheduling, permissions, invoice decisions, journal posting, cash reconciliation, cycle transitions) go through authenticated callable Cloud Functions. Clients cannot directly write journals, balances, approvals, audit records or settlement markers. Use callable request/response schemas and shared TypeScript validators, plus corresponding Dart models and contract tests. Use server-side UID, active membership, mess scope, current permissions and cycle state for every command. Custom claims may identify platform-wide privileges; dynamic mess permissions are checked against authoritative membership documents to avoid relying on stale token claims. Cloud Functions use Admin SDK which bypasses Security Rules, so explicitly enforce authorization inside every handler and restrict service account IAM privileges. App Check is supplementary, not authorization. Provision accounts server-side, never embed Admin SDK credentials in either client.

### Suggested Firestore structure
```text
users/{uid}
messes/{messId}
  memberships/{uid}
  roles/{roleId}
  policyVersions/{policyId}
  rooms/{roomId}
  occupancyIntervals/{intervalId}
  mealPreferences/{uid}
  accounts/{accountId}
  accountBalances/{accountId}
  journals/{journalId}
  bazarAdvances/{advanceId}
  advanceEvents/{eventId}
  refundRequests/{requestId}
  fundReservations/{reservationId}
  financialAlerts/{alertId}
  sharedBazarViews/{purchaseId}
  reconciliations/{reconciliationId}
  handovers/{handoverId}
  auditEvents/{eventId}
  commandReceipts/{idempotencyKeyHash}
  notificationOutbox/{eventId}
  memberViews/{uid}
  duties/{dutyId}
  notices/{noticeId}
  disputes/{disputeId}
  utilityTemplates/{templateId}
  billingCycles/{cycleId}
    mealOrders/{orderId}
    guestOrders/{orderId}
    submissions/{submissionId}
    purchases/{purchaseId}
    bills/{billId}
    billAllocations/{allocationId}
    meterReadings/{readingId}
    memberStatements/{uid}
    settlementRuns/{runId}
    financialSummary/current
    fundTargetVersions/{versionId}
```
Add subcollections for immutable revisions, attachments and settlement staging as necessary. Journals are mess-level with postingCycleId and servicePeriod/originalCycleId where relevant, so balances carry forward without copying funds. Keep each journal balanced and bounded; use embedded posting lines for ordinary small journals and bounded separate balanced journals for large allocations. Use deterministic document IDs for logical uniqueness (e.g., member/date/slot and approved submission/source event), explicit references and transaction checks in place of relational constraints. Validate scope and existence of references. Never embed an unbounded history in a single document. Define composite indexes for cycle, date, member, status and posting sequence queries; paginate historical records. Store private member data separately from shared meal counts and public activity summaries; rules cannot selectively redact fields of a readable document.

### Financial posting and concurrency
Implement a single server-side accounting service, using Firestore transactions for each financial event. Read current membership/permissions, cycle, submission/version, idempotency record and affected accounts before writes. Validate exact balanced integer journal entries, safe integer arithmetic or exact intermediate rational arithmetic, and domain constraints. Create deterministic journal/source and command receipt records; update authoritative account balance projections, submission state, audit event and notification outbox in the same transaction. A retry with the same command ID and payload returns the prior result; reject mismatched payload reuse. Transaction callbacks must have no external side effects because Firestore can retry them. Deliver FCM separately from the outbox, with deterministic event IDs and retry-safe delivery; never send notifications from inside a transaction callback. Do not accept client-side financial offline writes as authoritative. Reconcile projections against posted journals periodically. Do not let client cache values drive approvals or financial posting.

### Cycle closing under Firestore limits
For a small mess, use a bounded atomic transaction when verified within Firestore request/document/transaction limits. All relevant mutations read the cycle guard in their transaction; closing changes that guard so concurrent operations retry or reject. If the close exceeds safe limits, use a durable settlement run: freeze inputs via CLOSING state and a run ID, stage deterministic allocation journals and member statement snapshots in bounded chunks, validate exact aggregate totals and expected completeness, and atomically publish one commit marker plus CLOSED state. Staged journals must be invisible to authoritative balance queries, exports and client reads until publication; any derived balances must incorporate the committed run exactly once (or remain unavailable until rebuilt), never partially expose the new balances. Do not open the next cycle until verified publication and required projections are complete. Resume interrupted runs using the same deterministic IDs; cancel only before publication and clean up abandoned staging without touching posted history. For an initial small-mess implementation, prefer a bounded atomic close and explicitly reject oversized closes until the staged protocol is fully implemented and tested.

### Security, storage and operations
- Firestore Security Rules: default deny; allow only active mess membership and permission-scoped reads. Member statements, submissions, balances, advances, refunds and receipt evidence private to owner and authorized managers; all active members may read sanitized approved shared bazar views (purchase date, items, approved amounts and approved total, non-sensitive buyer display if mess policy permits). Do not expose member fund balances, private receipts, payment references or unapproved payloads in shared views. Managers can read financial alerts and full operational details within granted permissions. Deny direct client writes to authoritative collections. Test queries as well as individual reads against rules.
- Storage: private mess/owner-scoped receipt objects, authorized reads and constrained uploads to staging paths, server-side size/type/content validation as appropriate, immutable finalized receipt references and no public download links. Do not overwrite approved receipts.
- Append-only audit records with actor, scope, action, entity, before/after, reason, timestamp and correlation ID; no application edits/deletes. Privileged infrastructure administrators can still modify data: restrict IAM, keep protected backups/exports and optionally externally anchor audit hashes.
- Scheduled Cloud Functions: cutoff reminders, recurring bill drafts, reconciliation jobs and settlement reminders. Derive cutoff enforcement from server time regardless of job execution; make every scheduled job idempotent and safe for overlapping invocations.
- Use limited listeners on active-cycle and member dashboard projections; avoid streaming all journals or audit history. Paginate and archive logically. Configure indexes, logs, error monitoring, rate limits and budget alerts. Document backup/export and restoration tests. Do not assume Firebase provides a complete accounting integrity layer automatically.

### Repository structure (proposed)
```text
executive-mess-hisab/
  apps/mobile/          # Flutter
  apps/admin/           # React + TypeScript
  functions/            # Firebase Cloud Functions + domain services
  contracts/            # Request/response schemas and shared fixtures
  firebase.json
  firestore.rules
  firestore.indexes.json
  storage.rules
  tests/                # Rules, emulator integration, domain tests
  docs/
```
Official implementation references: [Firestore transactions](https://firebase.google.com/docs/firestore/manage-data/transactions), [security rules](https://firebase.google.com/docs/firestore/security/get-started), [scheduled functions](https://firebase.google.com/docs/functions/schedule-functions).

## 9. Delivery roadmap
**Phase 1 — Core:** membership/RBAC, meal scheduling and cutoff, daily count, bazar, deposits/personal bazar credits and advance reconciliation, ledger, reconciliation, settlement, basic statements, audit logs.
**Phase 2 — Housing:** occupancy, rent/utilities, late bills, security deposits, move-out, handovers, disputes and reports.
**Phase 3 — Convenience:** duty rotation, shopping lists, budgets, notifications/localization refinements, optional OCR/inventory and insights. Do not delay accurate core accounting for optional automation.

## 10. Acceptance tests and deliverables
V4 additional acceptance tests: any active member can submit bazar without assignment; adjusted approval posts and notifies without member consent while retaining original; approval of personal purchase credits fund exactly once; advance issue/return and mixed payment including concurrent allocations; rejected invoice has no financial effect; cash collection gap alerts both signs and zero resolution, retry-safe event deduplication, opening balance and personal-credit explanation, actual cash discrepancy independently detected; monthly target change and calculation basis; refund vs carry forward, no choice default, insufficient cash, reserved funds, duplicate payout, refund posted in next cycle; shared bazar visibility and denial of other-member balances/receipts; no meal/housing offsets; concurrent manager authorization and no self-elevation.

Before implementing the UI, deliver domain invariants, Firestore collection/document model, journal examples, permission matrix, callable function contracts and versioned data migration/seed strategy. Then implement flows in phases, with tests and sample data. Do not simulate production accounting using UI-only mock values.

Required tests: duplicate approval/retry; concurrent manager approval; stale edit; close racing an approval; post-cutoff offline retry; weight changes; zero meals with positive expense; guest-only meals; fixed guest surplus; surcharge rate; uneven minor-unit rounding; prepaid carryover; late bill after resident departure; mid-month room move; personal bazar credit versus advance-funded allocation; pending refund; cash discrepancy; unauthorized/cross-mess access; rollback of failed settlement; backup recovery; rules-denied direct writes; stale claims; safe transaction retries; staged settlement visibility if implemented. Include end-to-end tests for deposit → bazar → meal allocation → closing → next-cycle balance and move-out → late bill → settlement.

Deliver source code, reproducible local setup, Firestore schema versioning and migration scripts, seed data, callable function contracts, Firestore/Storage rules and indexes, Firebase emulator configuration, role-adaptive client, governance panel, test suite, deployment/backup runbook, and known limitations. Do not claim zero bugs or absolute tamper-proofing; demonstrate protections and reconciliation through tests.
