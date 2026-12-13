import { describe, expect, it } from 'vitest';
import { buildSafeCsv, escapeCsvCell, formatBdtPoisha } from '../bdtFormat';

describe('bdtFormat & CSV safety', () => {
  it('formats integer poisha with South-Asian BDT grouping', () => {
    expect(formatBdtPoisha(0)).toBe('৳ 0');
    expect(formatBdtPoisha(12500000)).toBe('৳ 1,25,000');
    expect(formatBdtPoisha(-75000)).toBe('-৳ 750');
    expect(formatBdtPoisha(125050)).toBe('৳ 1,250.50');
  });

  it('neutralizes CSV spreadsheet formula-injection prefixes', () => {
    expect(escapeCsvCell('=CMD()')).toBe('"\'=CMD()"');
    expect(escapeCsvCell('+123')).toBe('"\'+123"');
    const csv = buildSafeCsv(['Name', 'Note'], [['Rahim', '@SUM(A1)']]);
    expect(csv).toBe('"Name","Note"\n"Rahim","\'@SUM(A1)"');
  });
});
