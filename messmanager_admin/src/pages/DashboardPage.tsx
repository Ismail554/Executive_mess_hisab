import React, { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { collection, doc, getDoc, getDocs, limit, query } from 'firebase/firestore';
import { RefreshCw, UserPlus, AlertTriangle, CheckCircle2 } from 'lucide-react';
import { MetricCard } from '../components/MetricCard';
import { useAuth } from '../context/AuthContext';
import { formatBdtPoisha } from '../lib/bdtFormat';
import { callBackend } from '../lib/callableGateway';
import { db } from '../lib/firebase';
import { CycleFinancialSummary, FinancialAlert, MessMembership, MessRecord } from '../types/governance';

export const DashboardPage: React.FC = () => {
  const { activeMessId } = useAuth();
  const [mess, setMess] = useState<MessRecord | null>(null);
  const [summary, setSummary] = useState<CycleFinancialSummary | null>(null);
  const [alerts, setAlerts] = useState<FinancialAlert[]>([]);
  const [memberCount, setMemberCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const loadDashboard = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const messSnap = await getDoc(doc(db, `messes/${activeMessId}`));
      const messData = messSnap.exists() ? ({ id: messSnap.id, ...messSnap.data() } as MessRecord) : null;
      setMess(messData);

      const cycleId = messData?.activeCycleId || '2026-12';
      const [sumSnap, alertsSnap, membersSnap] = await Promise.all([
        getDoc(doc(db, `messes/${activeMessId}/billingCycles/${cycleId}/financialSummary/current`)),
        getDocs(query(collection(db, `messes/${activeMessId}/financialAlerts`), limit(10))),
        getDocs(collection(db, `messes/${activeMessId}/memberships`)),
      ]);

      setSummary(sumSnap.exists() ? (sumSnap.data() as CycleFinancialSummary) : null);
      setAlerts(alertsSnap.docs.map((d) => ({ id: d.id, ...d.data() }) as FinancialAlert));
      const activeMembers = membersSnap.docs
        .map((d) => d.data() as MessMembership)
        .filter((m) => m.isActive).length;
      setMemberCount(activeMembers);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load mess governance metrics.');
    } finally {
      setLoading(false);
    }
  }, [activeMessId]);

  useEffect(() => {
    void loadDashboard();
  }, [loadDashboard]);

  const acknowledgeAlert = async (alertId: string) => {
    try {
      await callBackend('acknowledgeFinancialAlert', activeMessId, {
        alertId,
        note: 'Reviewed by Super Admin',
      });
      await loadDashboard();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to acknowledge alert.');
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h2 className="text-2xl font-bold text-slate-900">
            {mess?.name || `Mess Governance Dashboard (${activeMessId})`}
          </h2>
          <p className="text-sm text-slate-500">
            Active Cycle: <span className="font-semibold text-slate-700">{mess?.activeCycleId || '2026-12'}</span> ·
            Currency: {mess?.currency || 'BDT'} · Timezone: {mess?.timeZone || 'Asia/Dhaka'}
          </p>
        </div>

        <div className="flex items-center gap-2.5">
          <button
            onClick={() => void loadDashboard()}
            className="inline-flex items-center gap-2 rounded-lg border border-slate-300 bg-white px-3.5 py-2 text-sm font-medium text-slate-700 hover:bg-slate-50 cursor-pointer"
          >
            <RefreshCw className={`w-4 h-4 ${loading ? 'animate-spin' : ''}`} />
            Refresh
          </button>
          <Link
            to="/provision"
            className="inline-flex items-center gap-2 rounded-lg bg-teal-700 hover:bg-teal-800 px-4 py-2 text-sm font-semibold text-white"
          >
            <UserPlus className="w-4 h-4" />
            Create Account
          </Link>
        </div>
      </div>

      {error && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-800">{error}</div>
      )}

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <MetricCard
          title="Net Cash Collection (D)"
          value={formatBdtPoisha(summary?.netCashCollectionPoisha ?? 0)}
          tone="emerald"
          subtitle="External cash deposits net of reversals"
        />
        <MetricCard
          title="Approved Bazar Expense (C)"
          value={formatBdtPoisha(summary?.approvedBazarExpensePoisha ?? 0)}
          tone="default"
          subtitle="Approved meal bazar invoices only"
        />
        <MetricCard
          title="Collection Gap (D - C)"
          value={formatBdtPoisha(summary?.collectionGapPoisha ?? 0)}
          tone={(summary?.collectionGapPoisha ?? 0) !== 0 ? 'amber' : 'emerald'}
          subtitle="Operational timing/non-cash difference — not missing cash"
        />
        <MetricCard
          title="Cash Discrepancy"
          value={formatBdtPoisha(summary?.reconciliationDiscrepancyPoisha ?? 0)}
          tone={(summary?.reconciliationDiscrepancyPoisha ?? 0) !== 0 ? 'rose' : 'emerald'}
          subtitle="Counted cash minus ledger cash"
        />
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
        <MetricCard
          title="Personal Bazar Credits (P)"
          value={formatBdtPoisha(summary?.personalBazarCreditsPoisha ?? 0)}
          tone="indigo"
          subtitle="Credited to purchaser meal fund (D + P = cycle contributions)"
        />
        <MetricCard
          title="Outstanding Advances"
          value={formatBdtPoisha(summary?.outstandingAdvancesPoisha ?? 0)}
          subtitle="Unreconciled cash advances held by members"
        />
        <MetricCard
          title="Active Members / Pending Reviews"
          value={`${memberCount} / ${summary?.pendingSubmissionsCount ?? 0}`}
          subtitle="Cycle status: open"
        />
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-5">
        <h3 className="text-base font-bold text-slate-900 mb-3">Financial & Integrity Alerts</h3>
        {alerts.length === 0 ? (
          <div className="flex items-center gap-2 text-sm text-emerald-700">
            <CheckCircle2 className="w-4 h-4" />
            No active financial alerts for this mess.
          </div>
        ) : (
          <div className="space-y-3">
            {alerts.map((alert) => (
              <div
                key={alert.id}
                className="flex flex-wrap items-center justify-between gap-3 rounded-lg border border-amber-200 bg-amber-50/60 px-4 py-3"
              >
                <div className="flex items-center gap-3">
                  <AlertTriangle className="w-5 h-5 text-amber-600 shrink-0" />
                  <div>
                    <div className="text-sm font-semibold text-slate-900">
                      {alert.kind} ({formatBdtPoisha(alert.deltaPoisha)})
                    </div>
                    <div className="text-xs text-slate-600">
                      {alert.isAcknowledged ? `Acknowledged: ${alert.acknowledgeNote || 'Yes'}` : 'Unacknowledged'}
                    </div>
                  </div>
                </div>
                {!alert.isAcknowledged && (
                  <button
                    onClick={() => void acknowledgeAlert(alert.id)}
                    className="rounded-lg bg-amber-600 hover:bg-amber-700 px-3 py-1.5 text-xs font-semibold text-white cursor-pointer"
                  >
                    Acknowledge
                  </button>
                )}
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
};
