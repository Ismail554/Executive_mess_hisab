# Executive Mess Hisab — Firebase Backend (V4)

2nd-gen Firebase Cloud Functions, Firestore & Storage security rules, composite indexes, V4 double-entry accounting kernel, and Emulator Suite seed script.

## Quickstart (Local Emulator Suite)

```bash
cd functions && npm install && cd ..
npm run build
npm test

# Start Auth, Firestore, Functions & Storage emulators
npx firebase emulators:start

# In another terminal, seed demo users and sample cycle data
npm run seed
```

### Demo Accounts (Emulator Only)
- Manager: `manager@mess.local` / `password123`
- Member (Rahim): `rahim@mess.local` / `password123`
- Member (Karim): `karim@mess.local` / `password123`

## Google Sheets Live Sync

Firestore triggers in `functions/src/triggers/sheetsSyncTriggers.ts` automatically push/upsert changes to Google Sheets whenever logs are created or updated (`auditEvents` -> `Audit_Logs`, `journals` -> `Ledger_Journals`, `mealOrders` -> `Meals`, `bills` & `sharedBazarViews` -> `Bills_Bazar`, `memberViews` -> `Member_Balances`).

### Option A: Direct Google Sheets API v4 (Firebase Blaze / Service Account or ADC)
1. Share the target Google Sheet with your Cloud Functions runtime service account email (`<project>@appspot.gserviceaccount.com` or custom service account) as **Editor**.
2. Optionally set `GOOGLE_SHEETS_SERVICE_ACCOUNT_JSON` in Cloud Functions secrets/env when running outside GCP default metadata ADC.
3. Open the **Super Admin Console -> Governance Exports -> Google Sheets Live Sync**, paste the Spreadsheet ID/URL, pick **Google Sheets API v4**, and click **Save Sync Settings**.

### Option B: Google Apps Script Webhook / Scheduled Pull (Spark-Friendly)
1. Open **Extensions -> Apps Script** inside your Google Sheet and paste [scripts/google_apps_script_sync.gs](scripts/google_apps_script_sync.gs).
2. Deploy as a **Web app** (Execute as: *Me*, Access: *Anyone*) and copy the Web App URL into the **Super Admin Console** with transport set to **Apps Script Webhook** (optionally set `WEBHOOK_SECRET` in Apps Script Properties and `SHEETS_WEBHOOK_SECRET` in Functions env).
3. For a pure no-Functions Spark setup, configure `FIREBASE_PROJECT_ID` in Script Properties and attach a 1-minute or 5-minute time trigger to `syncFromFirestoreRest()`.
