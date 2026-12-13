# Executive Mess Hisab (V4)

A mobile-first, double-entry shared-living platform for managing daily meals, bazar expenses, cash advances, housing/utility bills, and transparent monthly settlements.

## Architecture Overview

```mermaid
flowchart LR
  Flutter["messmanager_flutter (Member + Manager App)"] -->|Auth + Scoped Reads| Firebase["Firebase Auth / Firestore / Storage"]
  Admin["messmanager_admin (Super Admin Console)"] -->|Auth + Scoped Reads| Firebase
  Flutter -->|Idempotent Callables| Functions["messmanager_backend (2nd-Gen Cloud Functions)"]
  Admin -->|Provisioning & Governance Callables| Functions
  Functions -->|Double-Entry Journals + Projections| Firebase
```

## Monorepo Structure

| Folder | Stack | Purpose | Docs |
| :--- | :--- | :--- | :--- |
| `messmanager_backend/` | Firebase, TypeScript 5, Cloud Functions v2, Vitest | Firestore/Storage rules, indexes, V4 double-entry accounting kernel, meal rate engine, Super Admin callables, Emulator seed | [Backend README](messmanager_backend/README.md) |
| `messmanager_admin/` | React 19, TypeScript, Vite, Tailwind CSS v4, Vitest | Super Admin Governance Web Panel: account provisioning, RBAC matrix, effective-dated policies, audit logs, financial alerts, safe CSV exports | [Admin App](messmanager_admin/src/App.tsx) |
| `messmanager_flutter/` | Flutter, Riverpod 3, Freezed 4, GoRouter, EasyLocalization (`en`/`bn`) | Role-adaptive mobile app (5 Member tabs: Home, Meals, Wallet, Bills, More + Manager Workspace) | [Flutter Architecture](messmanager_flutter/ARCHITECTURE.md) |
| `docs/` | Markdown | Full V4 product, accounting, and security specification | [V4 Spec](docs/executive_mess_hisab_v4.md) |
| `.github/` | GitHub Actions | Path-filtered CI pipelines (`ci-backend.yml`, `ci-admin.yml`, `ci-flutter.yml`), PR template, issue forms, `CODEOWNERS` | [.github](.github) |

## Local Quickstart (Firebase Emulator Suite)

```bash
# 1. Build & test backend, then start Firebase Emulators (Auth:9099, Firestore:8080, Functions:5001, Storage:9199, UI:4000)
cd messmanager_backend
npm install
npm install --prefix functions
npm run build
npm test
npx firebase emulators:start --project demo-executive-mess-hisab

# 2. Seed demo Super Admin, Manager, and Member accounts (separate terminal)
cd messmanager_backend
npm run seed

# 3. Start Super Admin Web Console (http://localhost:5173)
cd messmanager_admin
npm install
npm run dev

# 4. Run Flutter Mobile App
cd messmanager_flutter
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### Seeded Emulator Accounts
- **Super Admin (Web Console)**: `superadmin@mess.local` / `superadmin123`
- **Mess Manager (Mobile)**: `manager@mess.local` / `password123`
- **Member Rahim (Mobile)**: `rahim@mess.local` / `password123`
- **Member Karim (Mobile)**: `karim@mess.local` / `password123`

## CI Workflows
- **Backend CI** ([ci-backend.yml](.github/workflows/ci-backend.yml)): runs `npm ci`, `npm run build`, and `npm test` on changes under `messmanager_backend/**`.
- **Admin CI** ([ci-admin.yml](.github/workflows/ci-admin.yml)): runs `npm ci`, `npm run build`, and `npm test` on changes under `messmanager_admin/**`.
- **Flutter CI** ([ci-flutter.yml](.github/workflows/ci-flutter.yml)): runs `flutter pub get`, `flutter analyze`, `flutter test`, and `en.json`/`bn.json` key parity checks on changes under `messmanager_flutter/**`.
