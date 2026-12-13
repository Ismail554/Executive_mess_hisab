import React, { useCallback, useEffect, useState } from 'react';
import { doc, getDoc } from 'firebase/firestore';
import { Calculator, RefreshCw, Sparkles, UserMinus, FileSpreadsheet } from 'lucide-react';
import { MetricCard } from '../components/MetricCard';
import { useAuth } from '../context/AuthContext';
import { formatBdtPoisha } from '../lib/bdtFormat';
import { callBackend } from '../lib/callableGateway';
import { db } from '../lib/firebase';
import { computeExitNetDuePoisha, computeItemizedSharePoisha, ItemizedHousingDraftRow } from '../lib/settlementHelpers';
import { CycleSettlementMatrix } from '../types/governance';

export const SettlementBillsPage: React.FC = () => {
  const { activeMessId } = useAuth();
  const [matrix, setMatrix] = useState<CycleSettlementMatrix | null>(null);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [msg, setMsg] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const [billTitle, setBillTitle] = useState('Monthly Rent & Utilities');
  const [draftRows, setDraftRows] = useState<ItemizedHousingDraftRow[]>([]);

  const [exitName, setExitName] = useState('');
  const [exitDepositBdt, setExitDepositBdt] = useState('2500');
  const [exitReturnBdt, setExitReturnBdt] = useState('2000');
  const [exitAuntBdt, setExitAuntBdt] = useState('600');
  const [exitFoodBdt, setExitFoodBdt] = useState('0');
  const [exitOtherBdt, setExitOtherBdt] = useState('0');

  const [eventTitle, setEventTitle] = useState('');
  const [eventDateIso, setEventDateIso] = useState('2026-12-10');

  const loadMatrix = useCallback(async (recompute = false) => {
    setLoading(true);
    setError(null);
    try {
      let data: CycleSettlementMatrix | null = null;
      if (recompute) {
        data = await callBackend<Record<string, unknown>, CycleSettlementMatrix>('getCycleSettlementMatrix', activeMessId, {});
      } else {
        const messSnap = await getDoc(doc(db, `messes/${activeMessId}`));
        const cycleId = (messSnap.data()?.activeCycleId as string) || '2026-12';
        const snap = await getDoc(doc(db, `messes/${activeMessId}/billingCycles/${cycleId}/settlementMatrix/current`));
        data = snap.exists() ? (snap.data() as CycleSettlementMatrix) : null;
      }
      setMatrix(data);
      if (data) {
        setDraftRows(
          data.housingRows.map((h) => ({
            uid: h.uid,
            memberCode: h.memberCode,
            memberName: h.displayName,
            seatRentBdt: h.seatRentPoisha / 100 || 3200,
            gasBdt: h.gasPoisha / 100 || 415,
            internetBdt: h.internetPoisha / 100 || 123,
            electricityBdt: h.electricityPoisha / 100 || 333,
            khalaBdt: h.khalaBillPoisha / 100 || 600,
            previousDueBdt: h.previousDuePoisha / 100 || 0,
          })),
        );
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load settlement matrix.');
    } finally {
      setLoading(false);
    }
  }, [activeMessId]);

  useEffect(() => {
    void loadMatrix(false);
  }, [loadMatrix]);

  const handleGenerateVariableBill = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!matrix || draftRows.length === 0) return;
    setBusy(true);
    setMsg(null);
    setError(null);
    try {
      const breakdown = draftRows.map((r) => ({
        uid: r.uid,
        memberCode: r.memberCode,
        memberName: r.memberName,
        seatRentPoisha: Math.round(r.seatRentBdt * 100),
        gasPoisha: Math.round(r.gasBdt * 100),
        internetPoisha: Math.round(r.internetBdt * 100),
        electricityPoisha: Math.round(r.electricityBdt * 100),
        khalaBillPoisha: Math.round(r.khalaBdt * 100),
        previousDuePoisha: Math.round(r.previousDueBdt * 100),
      }));
      const totalAmountPoisha = draftRows.reduce((s, r) => s + computeItemizedSharePoisha(r), 0);
      await callBackend('createHousingBill', activeMessId, {
        cycleId: matrix.cycleId,
        title: billTitle,
        servicePeriodLabel: matrix.cycleLabel || matrix.cycleId,
        totalAmountPoisha,
        dueDateIso: matrix.endDateIso || '2026-12-10',
        memberBreakdown: breakdown,
      });
      await loadMatrix(true);
      setMsg(`Issued itemized housing bill "${billTitle}" (${formatBdtPoisha(totalAmountPoisha)}).`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create itemized bill.');
    } finally {
      setBusy(false);
    }
  };

  const handleRecordExit = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setMsg(null);
    setError(null);
    try {
      await callBackend('recordMemberExitSettlement', activeMessId, {
        displayName: exitName,
        securityDepositPoisha: Math.round((Number(exitDepositBdt) || 0) * 100),
        returnableDepositPoisha: Math.round((Number(exitReturnBdt) || 0) * 100),
        dueAuntBillPoisha: Math.round((Number(exitAuntBdt) || 0) * 100),
        foodDuePoisha: Math.round((Number(exitFoodBdt) || 0) * 100),
        othersDuePoisha: Math.round((Number(exitOtherBdt) || 0) * 100),
        paidPoisha: 0,
      });
      setExitName('');
      await loadMatrix(true);
      setMsg(`Recorded exit settlement for ${exitName}.`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to record exit settlement.');
    } finally {
      setBusy(false);
    }
  };

  const handleCreateEvent = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!matrix) return;
    setBusy(true);
    setMsg(null);
    setError(null);
    try {
      await callBackend('createSpecialEvent', activeMessId, {
        cycleId: matrix.cycleId,
        title: eventTitle,
        eventDateIso,
      });
      setEventTitle('');
      await loadMatrix(true);
      setMsg(`Created special event "${eventTitle}".`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create special event.');
    } finally {
      setBusy(false);
    }
  };

  const previewNet = computeExitNetDuePoisha({
    returnableDepositBdt: Number(exitReturnBdt) || 0,
    dueAuntBillBdt: Number(exitAuntBdt) || 0,
    foodDueBdt: Number(exitFoodBdt) || 0,
    othersDueBdt: Number(exitOtherBdt) || 0,
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h2 className="text-2xl font-bold text-slate-900">Monthly Settlement & Variable Bills</h2>
          <p className="text-sm text-slate-500">
            Cycle: <span className="font-semibold text-slate-700">{matrix?.cycleLabel || '2026-12'}</span>
            {matrix?.startDateIso && matrix?.endDateIso ? ` (${matrix.startDateIso} to ${matrix.endDateIso})` : ''}
          </p>
        </div>
        <button
          disabled={loading || busy}
          onClick={() => void loadMatrix(true)}
          className="inline-flex items-center gap-2 rounded-lg bg-teal-700 hover:bg-teal-800 px-4 py-2 text-sm font-semibold text-white cursor-pointer"
        >
          <RefreshCw className={`w-4 h-4 ${loading ? 'animate-spin' : ''}`} />
          Recompute Matrix
        </button>
      </div>

      {msg && <div className="rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-900">{msg}</div>}
      {error && <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-900">{error}</div>}

      {matrix && (
        <>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            <MetricCard title="Total Taka (Food Pay)" value={formatBdtPoisha(matrix.totalTakaPoisha)} tone="emerald" />
            <MetricCard title="Total Bazar (Net)" value={formatBdtPoisha(matrix.totalBazarPoisha)} tone="default" />
            <MetricCard title="Cash In Hand" value={formatBdtPoisha(matrix.cashInHandPoisha)} tone="indigo" />
            <MetricCard title={`Meal Rate (${matrix.totalMeals} meals)`} value={`৳${matrix.mealRateExactBdt.toFixed(2)}`} tone="amber" />
          </div>

          <section className="rounded-xl border border-slate-200 bg-white overflow-x-auto">
            <div className="px-5 py-4 border-b border-slate-200 flex items-center gap-2 font-bold text-slate-900">
              <FileSpreadsheet className="w-4 h-4 text-teal-700" /> Foods Calculation (Monthly Matrix)
            </div>
            <table className="w-full text-left text-sm">
              <thead className="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                <tr>
                  <th className="px-4 py-3">Code</th>
                  <th className="px-4 py-3">Member</th>
                  <th className="px-4 py-3 text-right">Total Pay</th>
                  <th className="px-4 py-3 text-right">Meals</th>
                  <th className="px-4 py-3 text-right">Meal Cost</th>
                  <th className="px-4 py-3 text-right">Owed / Due</th>
                  <th className="px-4 py-3 text-right">Food Min</th>
                  <th className="px-4 py-3 text-right">Mill ADV</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {matrix.foodRows.map((row) => (
                  <tr key={row.uid}>
                    <td className="px-4 py-2.5 font-mono text-xs text-teal-800">{row.memberCode}</td>
                    <td className="px-4 py-2.5 font-medium text-slate-900">{row.displayName}</td>
                    <td className="px-4 py-2.5 text-right">{formatBdtPoisha(row.totalPayPoisha)}</td>
                    <td className="px-4 py-2.5 text-right">{row.totalMeals}</td>
                    <td className="px-4 py-2.5 text-right">{formatBdtPoisha(row.totalCostPoisha)}</td>
                    <td className={`px-4 py-2.5 text-right font-semibold ${row.owedOrDuePoisha < 0 ? 'text-rose-700' : 'text-emerald-700'}`}>
                      {formatBdtPoisha(row.owedOrDuePoisha)}
                    </td>
                    <td className="px-4 py-2.5 text-right text-slate-600">{formatBdtPoisha(row.foodMinimumPoisha)}</td>
                    <td className="px-4 py-2.5 text-right text-slate-600">{formatBdtPoisha(row.mealAdvancePoisha)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </section>

          <section className="rounded-xl border border-slate-200 bg-white overflow-x-auto">
            <div className="px-5 py-4 border-b border-slate-200 flex items-center justify-between gap-4">
              <div className="flex items-center gap-2 font-bold text-slate-900">
                <Calculator className="w-4 h-4 text-blue-700" /> All Calculation — Variable Rent, Utilities & Khala
              </div>
              <div className="text-sm font-semibold text-slate-700">
                Total: {formatBdtPoisha(matrix.housingTotals.housingTotalPoisha)} (Rent {formatBdtPoisha(matrix.housingTotals.seatRentPoisha)} · Util {formatBdtPoisha(matrix.housingTotals.utilityTotalPoisha)} · Khala {formatBdtPoisha(matrix.housingTotals.khalaBillPoisha)})
              </div>
            </div>
            <table className="w-full text-left text-sm">
              <thead className="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                <tr>
                  <th className="px-3 py-3">Code</th>
                  <th className="px-3 py-3">Member</th>
                  <th className="px-3 py-3 text-right">Rent</th>
                  <th className="px-3 py-3 text-right">Gas</th>
                  <th className="px-3 py-3 text-right">Net</th>
                  <th className="px-3 py-3 text-right">Elec</th>
                  <th className="px-3 py-3 text-right">Utility</th>
                  <th className="px-3 py-3 text-right">Khala</th>
                  <th className="px-3 py-3 text-right">Total</th>
                  <th className="px-3 py-3 text-right">Due</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {matrix.housingRows.map((h) => (
                  <tr key={h.uid}>
                    <td className="px-3 py-2.5 font-mono text-xs text-blue-800">{h.memberCode}</td>
                    <td className="px-3 py-2.5 font-medium text-slate-900">{h.displayName}</td>
                    <td className="px-3 py-2.5 text-right">{formatBdtPoisha(h.seatRentPoisha)}</td>
                    <td className="px-3 py-2.5 text-right">{formatBdtPoisha(h.gasPoisha)}</td>
                    <td className="px-3 py-2.5 text-right">{formatBdtPoisha(h.internetPoisha)}</td>
                    <td className="px-3 py-2.5 text-right">{formatBdtPoisha(h.electricityPoisha)}</td>
                    <td className="px-3 py-2.5 text-right">{formatBdtPoisha(h.utilityTotalPoisha)}</td>
                    <td className="px-3 py-2.5 text-right">{formatBdtPoisha(h.khalaBillPoisha)}</td>
                    <td className="px-3 py-2.5 text-right font-semibold">{formatBdtPoisha(h.housingTotalPoisha)}</td>
                    <td className="px-3 py-2.5 text-right text-rose-700 font-semibold">{formatBdtPoisha(h.housingDuePoisha)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </section>

          <form onSubmit={(e) => void handleGenerateVariableBill(e)} className="rounded-xl border border-slate-200 bg-white p-5 space-y-4">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <h3 className="text-base font-bold text-slate-900">Generate Variable Monthly Housing Bill</h3>
              <input
                required
                value={billTitle}
                onChange={(e) => setBillTitle(e.target.value)}
                className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm w-64"
              />
            </div>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-3 max-h-64 overflow-y-auto">
              {draftRows.map((row, idx) => (
                <div key={row.uid} className="rounded-lg border border-slate-200 p-3 text-xs space-y-2">
                  <div className="font-semibold text-slate-800">{row.memberCode} · {row.memberName}</div>
                  <div className="grid grid-cols-3 gap-1.5">
                    <input
                      type="number"
                      aria-label={`${row.memberName} rent`}
                      value={row.seatRentBdt}
                      onChange={(e) => {
                        const next = [...draftRows];
                        next[idx] = { ...row, seatRentBdt: Number(e.target.value) || 0 };
                        setDraftRows(next);
                      }}
                      className="rounded border border-slate-300 px-2 py-1"
                    />
                    <input
                      type="number"
                      aria-label={`${row.memberName} gas`}
                      value={row.gasBdt}
                      onChange={(e) => {
                        const next = [...draftRows];
                        next[idx] = { ...row, gasBdt: Number(e.target.value) || 0 };
                        setDraftRows(next);
                      }}
                      className="rounded border border-slate-300 px-2 py-1"
                    />
                    <input
                      type="number"
                      aria-label={`${row.memberName} khala`}
                      value={row.khalaBdt}
                      onChange={(e) => {
                        const next = [...draftRows];
                        next[idx] = { ...row, khalaBdt: Number(e.target.value) || 0 };
                        setDraftRows(next);
                      }}
                      className="rounded border border-slate-300 px-2 py-1"
                    />
                  </div>
                </div>
              ))}
            </div>
            <button disabled={busy} type="submit" className="rounded-lg bg-blue-700 hover:bg-blue-800 px-4 py-2 text-sm font-semibold text-white cursor-pointer">
              Issue Variable Bill ({formatBdtPoisha(draftRows.reduce((s, r) => s + computeItemizedSharePoisha(r), 0))})
            </button>
          </form>

          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            <section className="rounded-xl border border-slate-200 bg-white p-5 space-y-4">
              <div className="flex items-center gap-2 font-bold text-slate-900">
                <UserMinus className="w-4 h-4 text-rose-700" /> Exited Members (X) Settlement
              </div>
              {matrix.memberExits.map((ex, i) => (
                <div key={ex.id || i} className="rounded-lg bg-slate-50 border border-slate-200 p-3 flex items-center justify-between text-sm">
                  <div>
                    <div className="font-semibold text-slate-900">X · {ex.displayName}</div>
                    <div className="text-xs text-slate-500">
                      (U) {formatBdtPoisha(ex.securityDepositPoisha)} · Return {formatBdtPoisha(ex.returnableDepositPoisha)} · Dues {formatBdtPoisha(ex.totalDuesPoisha)}
                    </div>
                  </div>
                  <div className="font-bold text-rose-700">{formatBdtPoisha(ex.netDuePoisha)}</div>
                </div>
              ))}
              <form onSubmit={(e) => void handleRecordExit(e)} className="grid grid-cols-2 gap-2 pt-2 border-t border-slate-200 text-xs">
                <input required placeholder="Exited member name" value={exitName} onChange={(e) => setExitName(e.target.value)} className="col-span-2 rounded border border-slate-300 px-2.5 py-1.5" />
                <input type="number" placeholder="(U) Deposit" value={exitDepositBdt} onChange={(e) => setExitDepositBdt(e.target.value)} className="rounded border border-slate-300 px-2.5 py-1.5" />
                <input type="number" placeholder="Returnable" value={exitReturnBdt} onChange={(e) => setExitReturnBdt(e.target.value)} className="rounded border border-slate-300 px-2.5 py-1.5" />
                <input type="number" placeholder="Aunt Due" value={exitAuntBdt} onChange={(e) => setExitAuntBdt(e.target.value)} className="rounded border border-slate-300 px-2.5 py-1.5" />
                <input type="number" placeholder="Food Due" value={exitFoodBdt} onChange={(e) => setExitFoodBdt(e.target.value)} className="rounded border border-slate-300 px-2.5 py-1.5" />
                <input type="number" placeholder="Other Due" value={exitOtherBdt} onChange={(e) => setExitOtherBdt(e.target.value)} className="rounded border border-slate-300 px-2.5 py-1.5" />
                <button disabled={busy} type="submit" className="rounded bg-rose-700 text-white font-semibold px-3 py-1.5 cursor-pointer">
                  Save Exit ({formatBdtPoisha(previewNet)})
                </button>
              </form>
            </section>

            <section className="rounded-xl border border-slate-200 bg-white p-5 space-y-4">
              <div className="flex items-center gap-2 font-bold text-slate-900">
                <Sparkles className="w-4 h-4 text-amber-600" /> Special Events & Party Pools
              </div>
              {matrix.specialEvents.map((ev) => (
                <div key={ev.id} className="rounded-lg bg-amber-50/70 border border-amber-200 p-3 text-sm space-y-1">
                  <div className="flex justify-between font-semibold text-slate-900">
                    <span>{ev.title} ({ev.eventDateIso})</span>
                    <span>Bal: {formatBdtPoisha(ev.remainingBalancePoisha)}</span>
                  </div>
                  <div className="text-xs text-slate-600">
                    Collected {formatBdtPoisha(ev.totalCollectedPoisha)} · Expense {formatBdtPoisha(ev.totalExpensePoisha)}
                  </div>
                </div>
              ))}
              <form onSubmit={(e) => void handleCreateEvent(e)} className="flex gap-2 pt-2 border-t border-slate-200 text-xs">
                <input required placeholder="Event title (e.g. Duck Party)" value={eventTitle} onChange={(e) => setEventTitle(e.target.value)} className="flex-1 rounded border border-slate-300 px-2.5 py-1.5" />
                <input type="date" value={eventDateIso} onChange={(e) => setEventDateIso(e.target.value)} className="rounded border border-slate-300 px-2.5 py-1.5" />
                <button disabled={busy} type="submit" className="rounded bg-amber-600 text-white font-semibold px-3 py-1.5 cursor-pointer">
                  Create Event
                </button>
              </form>
            </section>
          </div>
        </>
      )}
    </div>
  );
};
