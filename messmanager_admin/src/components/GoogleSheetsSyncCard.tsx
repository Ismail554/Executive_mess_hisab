import React, { useEffect, useState } from 'react';
import { doc, onSnapshot } from 'firebase/firestore';
import { ExternalLink, FileSpreadsheet, RefreshCw, Save } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { callBackend } from '../lib/callableGateway';
import { db } from '../lib/firebase';
import { buildSpreadsheetUrl, extractSpreadsheetId } from '../lib/sheetsHelpers';
import { GoogleSheetsSyncConfig, GoogleSheetsSyncStreams } from '../types/governance';

const DEFAULT_STREAMS: GoogleSheetsSyncStreams = {
  auditEvents: true,
  journals: true,
  meals: true,
  billsAndBazar: true,
  memberBalances: true,
};

const STREAM_LABELS: { key: keyof GoogleSheetsSyncStreams; label: string }[] = [
  { key: 'auditEvents', label: 'Audit Logs' },
  { key: 'journals', label: 'Ledger Journals' },
  { key: 'meals', label: 'Meals' },
  { key: 'billsAndBazar', label: 'Bills & Bazar' },
  { key: 'memberBalances', label: 'Member Balances' },
];

export const GoogleSheetsSyncCard: React.FC = () => {
  const { activeMessId } = useAuth();
  const [config, setConfig] = useState<GoogleSheetsSyncConfig | null>(null);
  const [spreadsheetInput, setSpreadsheetInput] = useState('');
  const [transport, setTransport] = useState<'sheetsApi' | 'appsScriptWebhook'>('sheetsApi');
  const [webhookUrl, setWebhookUrl] = useState('');
  const [enabled, setEnabled] = useState(true);
  const [streams, setStreams] = useState<GoogleSheetsSyncStreams>(DEFAULT_STREAMS);
  const [saving, setSaving] = useState(false);
  const [backfilling, setBackfilling] = useState(false);
  const [statusMsg, setStatusMsg] = useState<string | null>(null);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  useEffect(() => {
    const ref = doc(db, `messes/${activeMessId}/integrations/googleSheets`);
    const unsub = onSnapshot(
      ref,
      (snap) => {
        if (!snap.exists()) {
          setConfig(null);
          return;
        }
        const data = snap.data() as GoogleSheetsSyncConfig;
        setConfig(data);
        setSpreadsheetInput(data.spreadsheetId ?? '');
        setTransport(data.transport ?? 'sheetsApi');
        setWebhookUrl(data.webhookUrl ?? '');
        setEnabled(Boolean(data.enabled));
        setStreams({ ...DEFAULT_STREAMS, ...(data.streams ?? {}) });
      },
      (err) => {
        setErrorMsg(err.message);
      },
    );
    return () => unsub();
  }, [activeMessId]);

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setErrorMsg(null);
    setStatusMsg(null);
    try {
      const spreadsheetId = extractSpreadsheetId(spreadsheetInput);
      await callBackend('configureGoogleSheetsSync', activeMessId, {
        enabled,
        spreadsheetId,
        transport,
        webhookUrl: webhookUrl.trim(),
        streams,
      });
      setSpreadsheetInput(spreadsheetId);
      setStatusMsg('Saved live Google Sheets sync settings.');
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to save sync settings.');
    } finally {
      setSaving(false);
    }
  };

  const handleBackfill = async () => {
    setBackfilling(true);
    setErrorMsg(null);
    setStatusMsg(null);
    try {
      const res = await callBackend<Record<string, never>, { synced: number; skipped: number; failed: number }>(
        'triggerGoogleSheetsBackfill',
        activeMessId,
        {},
      );
      setStatusMsg(`Backfill complete: ${res.synced} synced, ${res.skipped} skipped, ${res.failed} failed.`);
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Backfill failed.');
    } finally {
      setBackfilling(false);
    }
  };

  const cleanSheetId = extractSpreadsheetId(spreadsheetInput || config?.spreadsheetId || '');
  const sheetUrl = cleanSheetId ? buildSpreadsheetUrl(cleanSheetId) : '';
  const isActive = Boolean(config?.enabled && config?.spreadsheetId);

  return (
    <section className="rounded-xl border border-slate-200 bg-white p-6 space-y-5">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="flex items-start gap-3">
          <div className="rounded-lg bg-teal-50 p-2.5 text-teal-700">
            <FileSpreadsheet className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2.5">
              <h3 className="text-lg font-semibold text-slate-900">Google Sheets Live Sync</h3>
              <span
                className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium ${
                  isActive ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-600'
                }`}
              >
                {isActive ? 'Auto-Sync Active' : 'Paused'}
              </span>
            </div>
            <p className="text-xs text-slate-500 mt-1">
              Streams audit events, double-entry journals, meal toggles, bills/bazar, and balances automatically.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-3 text-xs text-slate-600">
          <div className="text-right">
            <div className="font-medium text-slate-800">{config?.syncedCount ?? 0} rows synced</div>
            <div>
              {config?.lastSyncedAtUtc
                ? `Last synced ${config.lastSyncedAtUtc.replace('T', ' ').slice(0, 19)} UTC`
                : 'Not synced yet'}
            </div>
          </div>
          {sheetUrl && (
            <a
              href={sheetUrl}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 px-3 py-1.5 text-xs font-medium text-teal-700 hover:border-teal-500 transition"
            >
              Open Live Sheet
              <ExternalLink className="w-3.5 h-3.5" />
            </a>
          )}
        </div>
      </div>

      {(errorMsg || config?.lastError) && (
        <div className="rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-xs text-rose-900">
          {errorMsg || `Last sync error: ${config?.lastError}`}
        </div>
      )}
      {statusMsg && (
        <div className="rounded-lg border border-emerald-200 bg-emerald-50 px-3.5 py-2.5 text-xs text-emerald-900">
          {statusMsg}
        </div>
      )}

      <form onSubmit={(e) => void handleSave(e)} className="space-y-4">
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <label className="block space-y-1">
            <span className="text-xs font-medium text-slate-700">Google Spreadsheet ID or URL</span>
            <input
              type="text"
              value={spreadsheetInput}
              onChange={(e) => setSpreadsheetInput(extractSpreadsheetId(e.target.value))}
              placeholder="Paste spreadsheet URL or ID"
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm text-slate-900 focus:border-teal-600 focus:outline-none"
            />
          </label>

          <label className="block space-y-1">
            <span className="text-xs font-medium text-slate-700">Sync Transport</span>
            <select
              value={transport}
              onChange={(e) => setTransport(e.target.value as 'sheetsApi' | 'appsScriptWebhook')}
              className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:border-teal-600 focus:outline-none"
            >
              <option value="sheetsApi">Google Sheets API v4 (Service Account / ADC)</option>
              <option value="appsScriptWebhook">Apps Script Webhook (Spark-Friendly)</option>
            </select>
          </label>
        </div>

        {transport === 'appsScriptWebhook' && (
          <label className="block space-y-1">
            <span className="text-xs font-medium text-slate-700">Apps Script Web App URL</span>
            <input
              type="url"
              value={webhookUrl}
              onChange={(e) => setWebhookUrl(e.target.value)}
              placeholder="https://script.google.com/macros/s/.../exec"
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm text-slate-900 focus:border-teal-600 focus:outline-none"
            />
          </label>
        )}

        <div className="flex flex-wrap items-center gap-4 pt-1">
          <label className="inline-flex items-center gap-2 text-xs font-semibold text-slate-800 cursor-pointer">
            <input
              type="checkbox"
              checked={enabled}
              onChange={(e) => setEnabled(e.target.checked)}
              className="rounded border-slate-300 text-teal-700 focus:ring-teal-600"
            />
            Enable automatic sync
          </label>

          <div className="h-4 w-px bg-slate-200 hidden sm:block" />

          {STREAM_LABELS.map(({ key, label }) => (
            <label key={key} className="inline-flex items-center gap-1.5 text-xs text-slate-700 cursor-pointer">
              <input
                type="checkbox"
                checked={streams[key]}
                onChange={(e) => setStreams((prev) => ({ ...prev, [key]: e.target.checked }))}
                className="rounded border-slate-300 text-teal-700 focus:ring-teal-600"
              />
              {label}
            </label>
          ))}
        </div>

        <div className="flex flex-wrap items-center gap-3 pt-1">
          <button
            type="submit"
            disabled={saving || backfilling}
            className="inline-flex items-center gap-2 rounded-lg bg-teal-700 px-4 py-2 text-xs font-semibold text-white hover:bg-teal-800 disabled:opacity-50 transition cursor-pointer"
          >
            <Save className="w-3.5 h-3.5" />
            {saving ? 'Saving...' : 'Save Sync Settings'}
          </button>

          <button
            type="button"
            disabled={saving || backfilling || !cleanSheetId}
            onClick={() => void handleBackfill()}
            className="inline-flex items-center gap-2 rounded-lg border border-slate-300 bg-white px-4 py-2 text-xs font-semibold text-slate-800 hover:border-teal-600 disabled:opacity-50 transition cursor-pointer"
          >
            <RefreshCw className={`w-3.5 h-3.5 ${backfilling ? 'animate-spin' : ''}`} />
            {backfilling ? 'Syncing...' : 'Sync / Backfill Now'}
          </button>
        </div>
      </form>
    </section>
  );
};
