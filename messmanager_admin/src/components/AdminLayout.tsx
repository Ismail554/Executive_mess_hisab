import React from 'react';
import { NavLink, Outlet } from 'react-router-dom';
import {
  LayoutDashboard,
  UserPlus,
  Users,
  FileCheck2,
  ShieldAlert,
  Download,
  LogOut,
  Building2,
  Calculator,
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';

const navItems = [
  { to: '/', label: 'Dashboard', icon: LayoutDashboard, end: true },
  { to: '/settlement', label: 'Settlement & Bills', icon: Calculator },
  { to: '/provision', label: 'Create Account', icon: UserPlus },
  { to: '/members', label: 'Members & RBAC', icon: Users },
  { to: '/policies', label: 'Policies', icon: FileCheck2 },
  { to: '/audit', label: 'Audit & Alerts', icon: ShieldAlert },
  { to: '/exports', label: 'Exports', icon: Download },
];

export const AdminLayout: React.FC = () => {
  const { user, isSuperAdmin, activeMessId, setActiveMessId, signOut } = useAuth();

  return (
    <div className="min-h-screen flex flex-col md:flex-row bg-slate-50">
      <aside className="w-full md:w-64 bg-slate-900 text-slate-100 flex flex-col shrink-0">
        <div className="p-5 border-b border-slate-800">
          <div className="flex items-center gap-2.5">
            <div className="h-9 w-9 rounded-lg bg-teal-600 flex items-center justify-center font-bold text-white">
              EM
            </div>
            <div>
              <h1 className="text-sm font-bold tracking-tight">Executive Mess Hisab</h1>
              <p className="text-xs text-teal-300">Super Admin Console (V4)</p>
            </div>
          </div>

          <div className="mt-4">
            <label className="text-[11px] uppercase tracking-wider text-slate-400 flex items-center gap-1 mb-1">
              <Building2 className="w-3 h-3" /> Active Mess Scope
            </label>
            <input
              value={activeMessId}
              onChange={(e) => setActiveMessId(e.target.value.trim() || 'executive_mess_1')}
              className="w-full rounded-md bg-slate-800 border border-slate-700 px-2.5 py-1.5 text-xs text-slate-100 focus:outline-none focus:border-teal-500"
              placeholder="executive_mess_1"
            />
          </div>
        </div>

        <nav className="flex-1 p-3 space-y-1">
          {navItems.map((item) => {
            const Icon = item.icon;
            return (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.end}
                className={({ isActive }) =>
                  `flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-medium transition ${
                    isActive
                      ? 'bg-teal-600 text-white'
                      : 'text-slate-300 hover:bg-slate-800 hover:text-white'
                  }`
                }
              >
                <Icon className="w-4 h-4" />
                {item.label}
              </NavLink>
            );
          })}
        </nav>

        <div className="p-4 border-t border-slate-800 space-y-3">
          <div className="text-xs">
            <div className="font-medium text-slate-200 truncate">{user?.email}</div>
            <span
              className={`inline-block mt-1 px-2 py-0.5 rounded-full text-[10px] font-semibold ${
                isSuperAdmin ? 'bg-emerald-500/20 text-emerald-300' : 'bg-amber-500/20 text-amber-300'
              }`}
            >
              {isSuperAdmin ? 'SUPER ADMIN VERIFIED' : 'LIMITED / UNVERIFIED'}
            </span>
          </div>
          <button
            onClick={() => void signOut()}
            className="w-full flex items-center justify-center gap-2 px-3 py-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-xs font-medium text-slate-200 cursor-pointer"
          >
            <LogOut className="w-3.5 h-3.5" />
            Sign out
          </button>
        </div>
      </aside>

      <main className="flex-1 p-6 md:p-8 overflow-y-auto">
        {!isSuperAdmin && (
          <div className="mb-6 rounded-xl border border-amber-300 bg-amber-50 px-4 py-3 text-sm text-amber-900">
            Signed-in account does not carry active <code>superAdmin</code> claims or a{' '}
            <code>platformAdmins</code> record. Authoritative mutations will be denied server-side.
          </div>
        )}
        <Outlet />
      </main>
    </div>
  );
};
