import React, { useCallback, useEffect, useState } from 'react';
import { collection, getDocs } from 'firebase/firestore';
import { useAuth } from '../context/AuthContext';
import { callBackend } from '../lib/callableGateway';
import { db } from '../lib/firebase';
import { PolicyVersion } from '../types/governance';

export const PoliciesPage: React.FC = () => {
  const { activeMessId } = useAuth();
  const [policies, setPolicies] = useState<PolicyVersion[]>([]);
  const [effectiveFromIso, setEffectiveFromIso] = useState('2027-01-01');
  const [breakfastUnits, setBreakfastUnits] = useState(50);
  const [lunchUnits, setLunchUnits] = useState(100);
  const [dinnerUnits, setDinnerUnits] = useState(100);
  const [guestMode, setGuestMode] = useState<'equal' | 'fixed' | 'surcharge'>('equal');
  const [refundDeadlineDay, setRefundDeadlineDay] = useState(5);
  const [submitting, setSubmitting] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const loadPolicies = useCallback(async () => {
    setErrorMsg(null);
    try {
      const snap = await getDocs(collection(db, `messes/${activeMessId}/policyVersions`));
      setPolicies(snap.docs.map((d) => ({ id: d.id, ...d.data() }) as PolicyVersion));
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to load policies.');
    }
  }, [activeMessId]);

  useEffect(() => {
    void loadPolicies();
  }, [loadPolicies]);

  const publish = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    setErrorMsg(null);
    try {
      await callBackend('createPolicyVersion', activeMessId, {
        effectiveFromIso,
        breakfastWeightUnits: Number(breakfastUnits),
        lunchWeightUnits: Number(lunchUnits),
        dinnerWeightUnits: Number(dinnerUnits),
        guestMode,
        refundDeadlineDay: Number(refundDeadlineDay),
      });
      await loadPolicies();
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to publish policy version.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="max-w-4xl space-y-6">
      <div>
        <h2 className="text-2xl font-bold text-slate-900">Effective-Dated Policy Versions</h2>
        <p className="text-sm text-slate-500">
          Policies use integer-scaled meal weights (50 = 0.5, 100 = 1.0) and never apply retroactively.
        </p>
      </div>

      {errorMsg && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-900">
          {errorMsg}
        </div>
      )}

      <form onSubmit={(e) => void publish(e)} className="rounded-xl border border-slate-200 bg-white p-5 space-y-4">
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Effective From</label>
            <input
              type="date"
              required
              value={effectiveFromIso}
              onChange={(e) => setEffectiveFromIso(e.target.value)}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Guest Pricing Mode</label>
            <select
              value={guestMode}
              onChange={(e) => setGuestMode(e.target.value as 'equal' | 'fixed' | 'surcharge')}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            >
              <option value="equal">Equal Guest Rate</option>
              <option value="fixed">Fixed Guest Charge</option>
              <option value="surcharge">Surcharge Mode</option>
            </select>
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Refund Choice Deadline (Day)</label>
            <input
              type="number"
              min={1}
              max={28}
              value={refundDeadlineDay}
              onChange={(e) => setRefundDeadlineDay(Number(e.target.value))}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Breakfast Units</label>
            <input
              type="number"
              min={1}
              value={breakfastUnits}
              onChange={(e) => setBreakfastUnits(Number(e.target.value))}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Lunch Units</label>
            <input
              type="number"
              min={1}
              value={lunchUnits}
              onChange={(e) => setLunchUnits(Number(e.target.value))}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1">Dinner Units</label>
            <input
              type="number"
              min={1}
              value={dinnerUnits}
              onChange={(e) => setDinnerUnits(Number(e.target.value))}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
        </div>
        <button
          type="submit"
          disabled={submitting}
          className="rounded-lg bg-teal-700 hover:bg-teal-800 px-4 py-2 text-sm font-semibold text-white cursor-pointer"
        >
          {submitting ? 'Publishing...' : 'Publish New Policy Version'}
        </button>
      </form>

      <div className="space-y-3">
        {policies.map((p) => (
          <div key={p.id} className="rounded-xl border border-slate-200 bg-white p-4 flex flex-wrap justify-between gap-3">
            <div>
              <div className="font-semibold text-slate-900">
                Policy {p.id} · Effective {p.effectiveFromIso}
              </div>
              <div className="text-xs text-slate-600 mt-1">
                Weights (B/L/D): {p.breakfastWeightUnits}/{p.lunchWeightUnits}/{p.dinnerWeightUnits} · Guest:{' '}
                {p.guestMode} · Refund Deadline: Day {p.refundDeadlineDay}
              </div>
            </div>
            <span className="text-xs text-slate-500">By {p.createdBy || 'system'}</span>
          </div>
        ))}
      </div>
    </div>
  );
};
