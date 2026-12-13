import React, { createContext, useContext, useEffect, useState } from 'react';
import {
  User,
  onAuthStateChanged,
  signInWithEmailAndPassword,
  signOut as fbSignOut,
} from 'firebase/auth';
import { doc, getDoc } from 'firebase/firestore';
import { auth, db } from '../lib/firebase';

interface AuthContextValue {
  user: User | null;
  isSuperAdmin: boolean;
  loading: boolean;
  activeMessId: string;
  setActiveMessId: (messId: string) => void;
  signIn: (email: string, password: string) => Promise<void>;
  signOut: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [user, setUser] = useState<User | null>(null);
  const [isSuperAdmin, setIsSuperAdmin] = useState(false);
  const [loading, setLoading] = useState(true);
  const [activeMessId, setActiveMessId] = useState('executive_mess_1');

  useEffect(() => {
    return onAuthStateChanged(auth, async (nextUser) => {
      setUser(nextUser);
      if (!nextUser) {
        setIsSuperAdmin(false);
        setLoading(false);
        return;
      }
      try {
        const token = await nextUser.getIdTokenResult();
        if (token.claims.superAdmin === true) {
          setIsSuperAdmin(true);
        } else {
          const snap = await getDoc(doc(db, `platformAdmins/${nextUser.uid}`));
          const data = snap.data();
          setIsSuperAdmin(snap.exists() && data?.isSuperAdmin === true && data?.isActive === true);
        }
      } catch {
        setIsSuperAdmin(false);
      } finally {
        setLoading(false);
      }
    });
  }, []);

  const signIn = async (email: string, password: string) => {
    await signInWithEmailAndPassword(auth, email.trim(), password);
  };

  const signOut = async () => {
    await fbSignOut(auth);
  };

  return (
    <AuthContext.Provider
      value={{ user, isSuperAdmin, loading, activeMessId, setActiveMessId, signIn, signOut }}
    >
      {children}
    </AuthContext.Provider>
  );
};

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used inside AuthProvider');
  return ctx;
}
