import { initializeApp } from 'firebase/app';
import { connectAuthEmulator, getAuth } from 'firebase/auth';
import { connectFirestoreEmulator, initializeFirestore } from 'firebase/firestore';
import { connectFunctionsEmulator, getFunctions } from 'firebase/functions';

const firebaseConfig = {
  apiKey: import.meta.env.VITE_FIREBASE_API_KEY || 'AIzaSyDemoExecutiveMessHisabWebKey000000',
  authDomain: import.meta.env.VITE_FIREBASE_AUTH_DOMAIN || 'demo-executive-mess-hisab.firebaseapp.com',
  projectId: import.meta.env.VITE_FIREBASE_PROJECT_ID || 'demo-executive-mess-hisab',
  storageBucket: import.meta.env.VITE_FIREBASE_STORAGE_BUCKET || 'demo-executive-mess-hisab.firebasestorage.app',
  messagingSenderId: import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID || '100000000000',
  appId: import.meta.env.VITE_FIREBASE_APP_ID || '1:100000000000:web:0000000000000000000000',
};

export const useEmulators = (import.meta.env.VITE_USE_FIREBASE_EMULATORS ?? 'true') === 'true';

export const firebaseApp = initializeApp(firebaseConfig);
export const auth = getAuth(firebaseApp);
export const db = initializeFirestore(firebaseApp, {
  experimentalForceLongPolling: useEmulators,
});
export const functions = getFunctions(firebaseApp);

let emulatorsConnected = false;
if (useEmulators && !emulatorsConnected) {
  const host = import.meta.env.VITE_EMULATOR_HOST || '127.0.0.1';
  connectAuthEmulator(auth, `http://${host}:${Number(import.meta.env.VITE_AUTH_EMULATOR_PORT || 9099)}`, {
    disableWarnings: true,
  });
  connectFirestoreEmulator(db, host, Number(import.meta.env.VITE_FIRESTORE_EMULATOR_PORT || 8080));
  connectFunctionsEmulator(functions, host, Number(import.meta.env.VITE_FUNCTIONS_EMULATOR_PORT || 5001));
  emulatorsConnected = true;
}
