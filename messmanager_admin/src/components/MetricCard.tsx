import React from 'react';

interface MetricCardProps {
  title: string;
  value: string;
  subtitle?: string;
  tone?: 'default' | 'emerald' | 'indigo' | 'amber' | 'rose';
}

const toneClasses: Record<NonNullable<MetricCardProps['tone']>, string> = {
  default: 'border-slate-200 bg-white',
  emerald: 'border-teal-200 bg-teal-50/60',
  indigo: 'border-blue-200 bg-blue-50/60',
  amber: 'border-amber-200 bg-amber-50/70',
  rose: 'border-rose-200 bg-rose-50/70',
};

export const MetricCard: React.FC<MetricCardProps> = ({
  title,
  value,
  subtitle,
  tone = 'default',
}) => {
  return (
    <div className={`rounded-xl border p-4 shadow-xs ${toneClasses[tone]}`}>
      <div className="text-xs font-medium text-slate-500 uppercase tracking-wide">{title}</div>
      <div className="mt-2 text-2xl font-bold text-slate-900 tabular-nums">{value}</div>
      {subtitle && <p className="mt-1.5 text-xs text-slate-600">{subtitle}</p>}
    </div>
  );
};
