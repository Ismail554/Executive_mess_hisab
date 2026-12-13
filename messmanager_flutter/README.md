# Executive Mess Hisab (Flutter Client)

Bilingual (`en` / `bn`) Clean Architecture Flutter application for **Executive Mess Hisab (V4)**, paired with the sibling Firebase backend at `../messmanager_backend`.

See [ARCHITECTURE.md](ARCHITECTURE.md) for full layer rules, Firestore paths, and financial invariants.

## Local Setup & Running Against Firebase Emulators

1. **Start and seed the Firebase Backend** (in `../messmanager_backend`):
   ```bash
   cd ../messmanager_backend
   npm install --prefix functions
   npm run build
   npm test
   npx firebase emulators:start
   # In a separate terminal:
   npm run seed
   ```

2. **Generate code, analyze, and run the Flutter app**:
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   flutter analyze
   flutter test
   flutter run
   ```

### Demo Emulator Credentials
- **Manager**: `manager@mess.local` / `password123`
- **Member**: `rahim@mess.local` / `password123`
