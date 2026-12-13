import React, { useState } from 'react';
import { UserPlus, Building2 } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { callBackend } from '../lib/callableGateway';

export const ProvisionAccountPage: React.FC = () => {
  const { activeMessId, setActiveMessId } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('password123');
  const [displayName, setDisplayName] = useState('');
  const [phone, setPhone] = useState('');
  const [memberCode, setMemberCode] = useState('');
  const [seatRentBdt, setSeatRentBdt] = useState('3450');
  const [securityDepositBdt, setSecurityDepositBdt] = useState('2500');
  const [foodMinBdt, setFoodMinBdt] = useState('2500');

  // Separated V4 resident eligibility vs operational privileges
  const [isResident, setIsResident] = useState(true);
  const [isMealEligible, setIsMealEligible] = useState(true);
  const [isBillEligible, setIsBillEligible] = useState(true);
  const [isManager, setIsManager] = useState(false);
  const [isTreasurer, setIsTreasurer] = useState(false);
  const [isAuditor, setIsAuditor] = useState(false);
  const [isCookView, setIsCookView] = useState(false);

  const [submitting, setSubmitting] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  // Create New Mess form state
  const [newMessId, setNewMessId] = useState('');
  const [newMessName, setNewMessName] = useState('');
  const [initialCycleId, setInitialCycleId] = useState('2027-01');
  const [cycleLabel, setCycleLabel] = useState('January 2027');
  const [startDateIso, setStartDateIso] = useState('2026-12-11');
  const [endDateIso, setEndDateIso] = useState('2027-01-10');

  const handleProvision = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    setError(null);
    setMessage(null);
    try {
      const res = await callBackend<Record<string, unknown>, { uid: string; email: string }>(
        'provisionMemberAccount',
        activeMessId,
        {
          email,
          password,
          displayName,
          phone,
          memberCode,
          defaultSeatRentPoisha: Math.round((Number(seatRentBdt) || 0) * 100),
          securityDepositPoisha: Math.round((Number(securityDepositBdt) || 0) * 100),
          foodMinimumPoisha: Math.round((Number(foodMinBdt) || 0) * 100),
          isResident,
          isMealEligible,
          isBillEligible,
          isManager,
          isTreasurer,
          isAuditor,
          isCookView,
        },
      );
      setMessage(`Account provisioned: ${res.email} (UID: ${res.uid}) in mess ${activeMessId}`);
      setEmail('');
      setDisplayName('');
      setPhone('');
      setMemberCode('');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to provision account.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleCreateMess = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    setError(null);
    setMessage(null);
    try {
      const cleanId = newMessId.trim();
      await callBackend('createMessAndCycle', cleanId, {
        messName: newMessName,
        initialCycleId,
        cycleLabel,
        startDateIso,
        endDateIso,
      });
      setActiveMessId(cleanId);
      setMessage(`Created mess "${newMessName}" (${cleanId}) with open cycle ${initialCycleId}.`);
      setNewMessId('');
      setNewMessName('');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create mess.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="max-w-4xl space-y-8">
      <div>
        <h2 className="text-2xl font-bold text-slate-900">Super Admin Account Provisioning</h2>
        <p className="text-sm text-slate-500">
          Create Firebase Auth accounts and assign scoped membership inside <code>{activeMessId}</code>. Operational
          privileges are kept independent from residence, meal, and bill eligibility.
        </p>
      </div>

      {message && (
        <div className="rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-900">
          {message}
        </div>
      )}
      {error && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-900">{error}</div>
      )}

      <form onSubmit={(e) => void handleProvision(e)} className="rounded-xl border border-slate-200 bg-white p-6 space-y-5">
        <div className="flex items-center gap-2 text-base font-bold text-slate-900">
          <UserPlus className="w-5 h-5 text-teal-700" />
          Provision New Member / Operational Account
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Full Name</label>
            <input
              required
              value={displayName}
              onChange={(e) => setDisplayName(e.target.value)}
              placeholder="e.g. Mahmudul Hasan"
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Email</label>
            <input
              type="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="member@mess.local"
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Initial Password (min 6 chars)</label>
            <input
              type="text"
              required
              minLength={6}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Phone (BD)</label>
            <input
              value={phone}
              onChange={(e) => setPhone(e.target.value)}
              placeholder="01711000000"
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Member Code (EH-00X)</label>
            <input
              value={memberCode}
              onChange={(e) => setMemberCode(e.target.value)}
              placeholder="e.g. EH-010"
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Default Seat Rent (BDT)</label>
            <input
              type="number"
              min={0}
              value={seatRentBdt}
              onChange={(e) => setSeatRentBdt(e.target.value)}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Security Deposit (U) Paid (BDT)</label>
            <input
              type="number"
              min={0}
              value={securityDepositBdt}
              onChange={(e) => setSecurityDepositBdt(e.target.value)}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Food Minimum (BDT)</label>
            <input
              type="number"
              min={0}
              value={foodMinBdt}
              onChange={(e) => setFoodMinBdt(e.target.value)}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-6 pt-2">
          <div className="rounded-lg border border-slate-200 p-4 space-y-2">
            <div className="text-xs font-bold uppercase tracking-wide text-slate-500">Residence & Eligibility</div>
            <label className="flex items-center gap-2 text-sm">
              <input type="checkbox" checked={isResident} onChange={(e) => setIsResident(e.target.checked)} />
              Resident (occupies room/seat)
            </label>
            <label className="flex items-center gap-2 text-sm">
              <input type="checkbox" checked={isMealEligible} onChange={(e) => setIsMealEligible(e.target.checked)} />
              Meal Eligible (can schedule meals)
            </label>
            <label className="flex items-center gap-2 text-sm">
              <input type="checkbox" checked={isBillEligible} onChange={(e) => setIsBillEligible(e.target.checked)} />
              Bill Eligible (shared rent & utilities)
            </label>
          </div>

          <div className="rounded-lg border border-slate-200 p-4 space-y-2">
            <div className="text-xs font-bold uppercase tracking-wide text-slate-500">Operational Privileges</div>
            <label className="flex items-center gap-2 text-sm">
              <input type="checkbox" checked={isManager} onChange={(e) => setIsManager(e.target.checked)} />
              Manager (approvals, advances, cycle control)
            </label>
            <label className="flex items-center gap-2 text-sm">
              <input type="checkbox" checked={isTreasurer} onChange={(e) => setIsTreasurer(e.target.checked)} />
              Treasurer Preset (cash custody & reconciliation)
            </label>
            <label className="flex items-center gap-2 text-sm">
              <input type="checkbox" checked={isAuditor} onChange={(e) => setIsAuditor(e.target.checked)} />
              Auditor Preset (read-only financial inspection)
            </label>
            <label className="flex items-center gap-2 text-sm">
              <input type="checkbox" checked={isCookView} onChange={(e) => setIsCookView(e.target.checked)} />
              Cook Daily Count View (no private balances)
            </label>
          </div>
        </div>

        <button
          type="submit"
          disabled={submitting}
          className="rounded-lg bg-teal-700 hover:bg-teal-800 disabled:opacity-60 px-5 py-2.5 text-sm font-semibold text-white cursor-pointer"
        >
          {submitting ? 'Provisioning...' : 'Create Account & Membership'}
        </button>
      </form>

      <form onSubmit={(e) => void handleCreateMess(e)} className="rounded-xl border border-slate-200 bg-white p-6 space-y-4">
        <div className="flex items-center gap-2 text-base font-bold text-slate-900">
          <Building2 className="w-5 h-5 text-blue-700" />
          Initialize Additional Mess & Open Cycle
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <input
            required
            value={newMessId}
            onChange={(e) => setNewMessId(e.target.value)}
            placeholder="Mess ID (e.g. executive_mess_2)"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          />
          <input
            required
            value={newMessName}
            onChange={(e) => setNewMessName(e.target.value)}
            placeholder="Mess Name"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          />
          <input
            required
            value={initialCycleId}
            onChange={(e) => setInitialCycleId(e.target.value)}
            placeholder="Cycle ID (e.g. 2027-01)"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          />
          <input
            required
            value={cycleLabel}
            onChange={(e) => setCycleLabel(e.target.value)}
            placeholder="Cycle Label"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          />
          <input
            type="date"
            value={startDateIso}
            onChange={(e) => setStartDateIso(e.target.value)}
            aria-label="Cycle Start Date"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          />
          <input
            type="date"
            value={endDateIso}
            onChange={(e) => setEndDateIso(e.target.value)}
            aria-label="Cycle End Date"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          />
        </div>
        <button
          type="submit"
          disabled={submitting}
          className="rounded-lg bg-blue-700 hover:bg-blue-800 disabled:opacity-60 px-5 py-2 text-sm font-semibold text-white cursor-pointer"
        >
          Create Mess & Cycle
        </button>
      </form>
    </div>
  );
};
