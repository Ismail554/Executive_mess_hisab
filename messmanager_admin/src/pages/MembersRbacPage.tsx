import React, { useCallback, useEffect, useState } from 'react';
import { collection, getDocs } from 'firebase/firestore';
import { Search, Edit3 } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { formatBdtPoisha } from '../lib/bdtFormat';
import { callBackend } from '../lib/callableGateway';
import { db } from '../lib/firebase';
import { MessMembership } from '../types/governance';

export const MembersRbacPage: React.FC = () => {
  const { activeMessId } = useAuth();
  const [members, setMembers] = useState<MessMembership[]>([]);
  const [queryText, setQueryText] = useState('');
  const [editing, setEditing] = useState<MessMembership | null>(null);
  const [reason, setReason] = useState('');
  const [saving, setSaving] = useState(false);
  const [statusMsg, setStatusMsg] = useState<string | null>(null);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const loadMembers = useCallback(async () => {
    setErrorMsg(null);
    try {
      const snap = await getDocs(collection(db, `messes/${activeMessId}/memberships`));
      setMembers(snap.docs.map((d) => ({ uid: d.id, ...d.data() }) as MessMembership));
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to load members.');
    }
  }, [activeMessId]);

  useEffect(() => {
    void loadMembers();
  }, [loadMembers]);

  const filtered = members.filter((m) => {
    const q = queryText.toLowerCase();
    return m.displayName.toLowerCase().includes(q) || m.email.toLowerCase().includes(q) || m.uid.includes(q);
  });

  const saveEdit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!editing || reason.trim().length < 3) return;
    setSaving(true);
    setStatusMsg(null);
    setErrorMsg(null);
    try {
      await callBackend('updateMembershipPermissions', activeMessId, {
        targetUid: editing.uid,
        memberCode: editing.memberCode ?? '',
        defaultSeatRentPoisha: editing.defaultSeatRentPoisha ?? 0,
        securityDepositPoisha: editing.securityDepositPoisha ?? 0,
        foodMinimumPoisha: editing.foodMinimumPoisha ?? 0,
        isActive: editing.isActive,
        isResident: editing.isResident,
        isMealEligible: editing.isMealEligible,
        isBillEligible: editing.isBillEligible,
        isManager: editing.isManager,
        isTreasurer: editing.isTreasurer,
        isAuditor: editing.isAuditor,
        isCookView: editing.isCookView,
        reason: reason.trim(),
      });
      setStatusMsg(`Updated permissions for ${editing.displayName}`);
      setEditing(null);
      setReason('');
      await loadMembers();
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to update permissions.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h2 className="text-2xl font-bold text-slate-900">Members & RBAC Matrix</h2>
          <p className="text-sm text-slate-500">Manage residence eligibility and operational privileges per member.</p>
        </div>
        <div className="relative w-72">
          <Search className="w-4 h-4 text-slate-400 absolute left-3 top-2.5" />
          <input
            value={queryText}
            onChange={(e) => setQueryText(e.target.value)}
            placeholder="Search name, email, or UID..."
            className="w-full rounded-lg border border-slate-300 bg-white pl-9 pr-3 py-2 text-sm"
          />
        </div>
      </div>

      {statusMsg && (
        <div className="rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-900">
          {statusMsg}
        </div>
      )}
      {errorMsg && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-900">
          {errorMsg}
        </div>
      )}

      <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
        <table className="w-full text-left text-sm">
          <thead className="bg-slate-50 border-b border-slate-200 text-xs uppercase text-slate-500">
            <tr>
              <th className="px-4 py-3">Code</th>
              <th className="px-4 py-3">Member</th>
              <th className="px-4 py-3">Status</th>
              <th className="px-4 py-3">Seat Rent / (U) Paid</th>
              <th className="px-4 py-3">Eligibility</th>
              <th className="px-4 py-3">Operational Roles</th>
              <th className="px-4 py-3 text-right">Action</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {filtered.map((m) => (
              <tr key={m.uid}>
                <td className="px-4 py-3 font-mono text-xs font-semibold text-teal-800">
                  {m.memberCode || '—'}
                </td>
                <td className="px-4 py-3">
                  <div className="font-semibold text-slate-900">{m.displayName}</div>
                  <div className="text-xs text-slate-500">{m.email} · {m.uid}</div>
                </td>
                <td className="px-4 py-3">
                  <span
                    className={`px-2 py-0.5 rounded-full text-xs font-medium ${
                      m.isActive ? 'bg-emerald-100 text-emerald-800' : 'bg-slate-200 text-slate-700'
                    }`}
                  >
                    {m.isActive ? 'Active' : 'Inactive'}
                  </span>
                </td>
                <td className="px-4 py-3 text-xs text-slate-700">
                  <div>Rent: {formatBdtPoisha(m.defaultSeatRentPoisha ?? 0)}</div>
                  <div className="text-slate-500">(U): {formatBdtPoisha(m.securityDepositPoisha ?? 0)}</div>
                </td>
                <td className="px-4 py-3 text-xs text-slate-600">
                  {[m.isResident && 'Resident', m.isMealEligible && 'Meal', m.isBillEligible && 'Bill']
                    .filter(Boolean)
                    .join(', ') || 'None'}
                </td>
                <td className="px-4 py-3 text-xs font-medium text-slate-800">
                  {[
                    m.isManager && 'Manager',
                    m.isTreasurer && 'Treasurer',
                    m.isAuditor && 'Auditor',
                    m.isCookView && 'Cook View',
                  ]
                    .filter(Boolean)
                    .join(', ') || 'Member Only'}
                </td>
                <td className="px-4 py-3 text-right">
                  <button
                    onClick={() => setEditing({ ...m })}
                    className="inline-flex items-center gap-1 rounded-lg border border-slate-300 px-2.5 py-1 text-xs font-medium hover:bg-slate-50 cursor-pointer"
                  >
                    <Edit3 className="w-3.5 h-3.5" /> Edit
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {editing && (
        <div className="fixed inset-0 z-50 bg-slate-900/40 flex items-center justify-center p-4">
          <form onSubmit={(e) => void saveEdit(e)} className="w-full max-w-lg rounded-2xl bg-white p-6 space-y-4 shadow-xl">
            <h3 className="text-lg font-bold text-slate-900">Edit Permissions — {editing.displayName}</h3>
            <div className="grid grid-cols-2 gap-3 text-sm">
              <label className="flex items-center gap-2">
                <input
                  type="checkbox"
                  checked={editing.isActive}
                  onChange={(e) => setEditing({ ...editing, isActive: e.target.checked })}
                />
                Active Membership
              </label>
              <label className="flex items-center gap-2">
                <input
                  type="checkbox"
                  checked={editing.isResident}
                  onChange={(e) => setEditing({ ...editing, isResident: e.target.checked })}
                />
                Resident
              </label>
              <label className="flex items-center gap-2">
                <input
                  type="checkbox"
                  checked={editing.isMealEligible}
                  onChange={(e) => setEditing({ ...editing, isMealEligible: e.target.checked })}
                />
                Meal Eligible
              </label>
              <label className="flex items-center gap-2">
                <input
                  type="checkbox"
                  checked={editing.isBillEligible}
                  onChange={(e) => setEditing({ ...editing, isBillEligible: e.target.checked })}
                />
                Bill Eligible
              </label>
              <label className="flex items-center gap-2">
                <input
                  type="checkbox"
                  checked={editing.isManager}
                  onChange={(e) => setEditing({ ...editing, isManager: e.target.checked })}
                />
                Manager
              </label>
              <label className="flex items-center gap-2">
                <input
                  type="checkbox"
                  checked={editing.isTreasurer}
                  onChange={(e) => setEditing({ ...editing, isTreasurer: e.target.checked })}
                />
                Treasurer
              </label>
              <label className="flex items-center gap-2">
                <input
                  type="checkbox"
                  checked={editing.isAuditor}
                  onChange={(e) => setEditing({ ...editing, isAuditor: e.target.checked })}
                />
                Auditor
              </label>
              <label className="flex items-center gap-2">
                <input
                  type="checkbox"
                  checked={editing.isCookView}
                  onChange={(e) => setEditing({ ...editing, isCookView: e.target.checked })}
                />
                Cook View
              </label>
            </div>
            <div>
              <label className="block text-xs font-semibold text-slate-700 mb-1">
                Mandatory Audit Reason (min 3 chars)
              </label>
              <input
                required
                minLength={3}
                value={reason}
                onChange={(e) => setReason(e.target.value)}
                placeholder="e.g. Appointed cycle co-manager"
                className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
              />
            </div>
            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setEditing(null)}
                className="rounded-lg border border-slate-300 px-4 py-2 text-sm cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="submit"
                disabled={saving}
                className="rounded-lg bg-teal-700 hover:bg-teal-800 px-4 py-2 text-sm font-semibold text-white cursor-pointer"
              >
                {saving ? 'Saving...' : 'Save Changes'}
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
};
