## Summary
<!-- Briefly describe what changed and why. -->

## Scope
- [ ] `messmanager_backend/` (Cloud Functions, Rules, Indexes)
- [ ] `messmanager_admin/` (Super Admin Web Console)
- [ ] `messmanager_flutter/` (Flutter Mobile App)
- [ ] `docs/` or `.github/`

## V4 Invariants Checklist
- [ ] Monetary values use integer minor units (`poisha`), never floating-point `double`/`float`.
- [ ] Meal Fund and Housing Fund remain strictly isolated (no cross-fund offsets).
- [ ] All Cloud Function Firestore transactions execute 100% of `tx.get()` reads before `tx.set()`/`tx.update()`.
- [ ] Direct client writes remain denied in `firestore.rules`; mutations go through idempotent callables.
- [ ] Bilingual `en.json` and `bn.json` keys maintain 100% parity (if Flutter UI changed).
- [ ] New non-generated Dart files remain under 200 lines.

## Verification Run
- [ ] Backend: `npm run build && npm test`
- [ ] Admin Web: `npm run build && npm test`
- [ ] Flutter: `flutter analyze && flutter test`
