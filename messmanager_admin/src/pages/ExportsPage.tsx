import React, { useState } from 'react';
import { collection, getDocs } from 'firebase/firestore';
import { Download } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { GoogleSheetsSyncCard } from '../components/GoogleSheetsSyncCard';
import { buildSafeCsv } from '../lib/bdtFormat';
import { db } from '../lib/firebase';
import { AuditEvent, MessMembership, SharedBazarItem } from '../types/governance';

function downloadFile(filename: string, content: string, mime: string): void {
  const blob = new Blob([content], { type: mime });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = filename;
  link.click();
  URL.revokeObjectURL(url);
}

export const ExportsPage: React.FC = () => {
  const { activeMessId } = useAuth();
  const [busy, setBusy] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const exportMembersCsv = async () => {
    setBusy(true);
    setErrorMsg(null);
    try {
      const snap = await getDocs(collection(db, `messes/${activeMessId}/memberships`));
      const rows = snap.docs.map((d) => {
        const m = d.data() as MessMembership;
        return [d.id, m.displayName, m.email, m.isActive, m.isResident, m.isManager, m.isTreasurer, m.isAuditor];
      });
      const csv = buildSafeCsv(
        ['UID', 'DisplayName', 'Email', 'Active', 'Resident', 'Manager', 'Treasurer', 'Auditor'],
        rows,
      );
      downloadFile(`${activeMessId}_memberships.csv`, csv, 'text/csv;charset=utf-8');
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Export failed.');
    } finally {
      setBusy(false);
    }
  };

  const exportAuditCsv = async () => {
    setBusy(true);
    setErrorMsg(null);
    try {
      const snap = await getDocs(collection(db, `messes/${activeMessId}/auditEvents`));
      const rows = snap.docs.map((d) => {
        const a = d.data() as AuditEvent;
        return [d.id, a.createdAtUtc || '', a.action, a.actorUid, a.entity, a.reason || ''];
      });
      const csv = buildSafeCsv(['EventID', 'CreatedAtUtc', 'Action', 'ActorUid', 'Entity', 'Reason'], rows);
      downloadFile(`${activeMessId}_audit_events.csv`, csv, 'text/csv;charset=utf-8');
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Export failed.');
    } finally {
      setBusy(false);
    }
  };

  const exportSharedBazarCsv = async () => {
    setBusy(true);
    setErrorMsg(null);
    try {
      const snap = await getDocs(collection(db, `messes/${activeMessId}/sharedBazarViews`));
      const rows = snap.docs.map((d) => {
        const b = d.data() as SharedBazarItem;
        return [d.id, b.purchaseDateIso, b.summaryTitle, b.approvedTotalPoisha, b.buyerDisplayName];
      });
      const csv = buildSafeCsv(['PurchaseID', 'Date', 'Summary', 'ApprovedPoisha', 'Buyer'], rows);
      downloadFile(`${activeMessId}_shared_bazar.csv`, csv, 'text/csv;charset=utf-8');
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Export failed.');
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="max-w-3xl space-y-6">
      <div>
        <h2 className="text-2xl font-bold text-slate-900">Governance Data Exports</h2>
        <p className="text-sm text-slate-500">
          CSV exports sanitize formula-injection characters and preserve exact integer poisha amounts.
        </p>
      </div>

      {errorMsg && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-900">
          {errorMsg}
        </div>
      )}

      <GoogleSheetsSyncCard />

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <button
          disabled={busy}
          onClick={() => void exportMembersCsv()}
          className="rounded-xl border border-slate-200 bg-white p-5 text-left hover:border-teal-500 transition cursor-pointer"
        >
          <Download className="w-5 h-5 text-teal-700 mb-3" />
          <div className="font-semibold text-slate-900">Memberships CSV</div>
          <p className="text-xs text-slate-500 mt-1">Roster, residence eligibility & RBAC flags</p>
        </button>

        <button
          disabled={busy}
          onClick={() => void exportAuditCsv()}
          className="rounded-xl border border-slate-200 bg-white p-5 text-left hover:border-teal-500 transition cursor-pointer"
        >
          <Download className="w-5 h-5 text-teal-700 mb-3" />
          <div className="font-semibold text-slate-900">Audit Events CSV</div>
          <p className="text-xs text-slate-500 mt-1">Append-only governance & journal log</p>
        </button>

        <button
          disabled={busy}
          onClick={() => void exportSharedBazarCsv()}
          className="rounded-xl border border-slate-200 bg-white p-5 text-left hover:border-teal-500 transition cursor-pointer"
        >
          <Download className="w-5 h-5 text-teal-700 mb-3" />
          <div className="font-semibold text-slate-900">Shared Bazar CSV</div>
          <p className="text-xs text-slate-500 mt-1">Sanitized approved bazar ledger (poisha)</p>
        </button>
      </div>
    </div>
  );
};
