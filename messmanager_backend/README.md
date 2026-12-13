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
