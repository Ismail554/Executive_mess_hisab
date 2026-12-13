# AGENTS.md — Enforceable Engineering Rules (Executive Mess Hisab V4)

Read [docs/executive_mess_hisab_v4.md](docs/executive_mess_hisab_v4.md) before modifying production code.

## Non-Negotiable Rules

1. **Double-Entry Accounting & Integer `poisha` Money:**
   - All monetary amounts across Firestore, Cloud Functions, Admin Web, and Flutter MUST be integer minor units (`poisha`), never binary floating-point `double`/`float`.
   - Every financial journal MUST balance (`sum(debits) === sum(credits)`). Never edit or delete posted journals; reverse and replace instead.
2. **Strict Meal vs. Housing Fund Isolation:**
   - Meal Fund and Housing Fund are strictly isolated; never allow cross-fund offsets or automatic transfers.
3. **Firestore Transaction & Security Rules Discipline:**
   - Inside Cloud Function transactions, execute 100% of `tx.get()` reads BEFORE any `tx.set()`/`tx.update()`.
   - Clients never write directly to authoritative collections (`journals`, `accountBalances`, `memberships`, `memberViews`, `submissions`, `financialSummary`). All mutations go through idempotent Callable Cloud Functions.
4. **Operational Collection Gap vs. Cash Discrepancy:**
   - Keep operational collection gap (`D - C`) explicitly separate from cash reconciliation discrepancy (`countedCash - ledgerCash`).
5. **Bilingual Parity (`en` / `bn`) & Clean Flutter Architecture:**
   - Maintain 100% key parity between `messmanager_flutter/assets/translations/en.json` and `bn.json`.
   - Keep non-generated Dart files under 200 lines and enforce `UI -> Riverpod Notifier -> Repository -> Firestore/CallableGateway`.
6. **Zero Secrets or PII in Git:**
   - Never commit `.env`, service-account JSON keys, or real user credentials.
