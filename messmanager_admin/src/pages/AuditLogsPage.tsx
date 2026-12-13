import React, { useCallback, useEffect, useState } from 'react';
import { collection, getDocs, limit, orderBy, query } from 'firebase/firestore';
import { useAuth } from '../context/AuthContext';
import { formatBdtPoisha } from '../lib/bdtFormat';
import { callBackend } from '../lib/callableGateway';
import { db } from '../lib/firebase';
import { AuditEvent, FinancialAlert } from '../types/governance';

export const AuditLogsPage: React.FC = () => {
  const { activeMessId } = useAuth();
  const [audits, setAudits] = useState<AuditEvent[]>([]);
  const [alerts, setAlerts] = useState<FinancialAlert[]>([]);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const loadAll = useCallback(async () => {
    setErrorMsg(null);
    try {
      const [auditSnap, alertSnap] = await Promise.all([
        getDocs(query(collection(db, `messes/${activeMessId}/auditEvents`), orderBy('createdAtUtc', 'desc'), limit(40))),
        getDocs(query(collection(db, `messes/${activeMessId}/financialAlerts`), limit(20))),
      ]);
      setAudits(auditSnap.docs.map((d) => ({ id: d.id, ...d.data() }) as AuditEvent));
      setAlerts(alertSnap.docs.map((d) => ({ id: d.id, ...d.data() }) as FinancialAlert));
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to load audit logs.');
    }
  }, [activeMessId]);

  useEffect(() => {
    void loadAll();
  }, [loadAll]);

  const ack = async (alertId: string) => {
    setErrorMsg(null);
    try {
      await callBackend('acknowledgeFinancialAlert', activeMessId, { alertId, note: 'Acknowledged via Audit Console' });
      await loadAll();
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to acknowledge alert.');
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold text-slate-900">Append-Only Audit Trail & Alerts</h2>
        <p className="text-sm text-slate-500">
          Inspect immutable audit events and financial exceptions. Acknowledging does not erase discrepancies.
        </p>
      </div>

      {errorMsg && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-900">
          {errorMsg}
        </div>
      )}

      <div className="rounded-xl border border-slate-200 bg-white p-5 space-y-3">
        <h3 className="text-base font-bold text-slate-900">Financial Alerts</h3>
        {alerts.length === 0 ? (
          <p className="text-sm text-slate-500">No alerts recorded.</p>
        ) : (
          alerts.map((a) => (
            <div key={a.id} className="flex items-center justify-between border border-slate-200 rounded-lg px-4 py-2.5">
              <div>
                <div className="text-sm font-semibold">{a.kind} · {formatBdtPoisha(a.deltaPoisha)}</div>
                <div className="text-xs text-slate-500">
                  {a.isAcknowledged ? `Acknowledged (${a.acknowledgeNote || 'Yes'})` : 'Pending Review'}
                </div>
              </div>
              {!a.isAcknowledged && (
                <button
                  onClick={() => void ack(a.id)}
                  className="rounded-lg bg-amber-600 hover:bg-amber-700 text-white px-3 py-1.5 text-xs font-semibold cursor-pointer"
                >
                  Acknowledge
                </button>
              )}
            </div>
          ))
        )}
      </div>

      <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
        <table className="w-full text-left text-sm">
          <thead className="bg-slate-50 border-b border-slate-200 text-xs uppercase text-slate-500">
            <tr>
              <th className="px-4 py-3">Timestamp (UTC)</th>
              <th className="px-4 py-3">Action</th>
              <th className="px-4 py-3">Actor</th>
              <th className="px-4 py-3">Entity</th>
              <th className="px-4 py-3">Reason</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {audits.map((ev) => (
              <tr key={ev.id}>
                <td className="px-4 py-2.5 text-xs text-slate-500 whitespace-nowrap">{ev.createdAtUtc || '—'}</td>
                <td className="px-4 py-2.5 font-mono text-xs font-semibold text-slate-800">{ev.action}</td>
                <td className="px-4 py-2.5 text-xs text-slate-700">{ev.actorUid}</td>
                <td className="px-4 py-2.5 text-xs text-slate-700">{ev.entity}</td>
                <td className="px-4 py-2.5 text-xs text-slate-600">{ev.reason || '—'}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
};
