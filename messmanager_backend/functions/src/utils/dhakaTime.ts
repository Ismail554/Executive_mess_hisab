import { MealSlot } from '../types/domain';

const DHAKA_OFFSET_MS = 6 * 60 * 60 * 1000;

/** Default Dhaka slot cutoffs (UTC+6): Breakfast 06:00, Lunch 10:00, Dinner 16:00 on dateIso. */
const DEFAULT_CUTOFF_HOURS_DHAKA: Record<MealSlot, number> = {
  breakfast: 6,
  lunch: 10,
  dinner: 16,
};

export function computeSlotCutoffUtc(dateIso: string, slot: MealSlot): Date {
  const [year, month, day] = dateIso.split('-').map(Number);
  const dhakaMidnightUtcMs = Date.UTC(year, month - 1, day, 0, 0, 0) - DHAKA_OFFSET_MS;
  const cutoffHour = DEFAULT_CUTOFF_HOURS_DHAKA[slot];
  return new Date(dhakaMidnightUtcMs + cutoffHour * 60 * 60 * 1000);
}

export function isPastCutoff(dateIso: string, slot: MealSlot, now: Date = new Date()): boolean {
  return now.getTime() >= computeSlotCutoffUtc(dateIso, slot).getTime();
}
