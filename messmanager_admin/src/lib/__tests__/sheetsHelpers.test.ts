import { describe, expect, it } from 'vitest';
import { buildSpreadsheetUrl, extractSpreadsheetId } from '../sheetsHelpers';

describe('sheetsHelpers', () => {
  it('extracts spreadsheet ID from full Google Sheets URLs with hash/query params', () => {
    expect(
      extractSpreadsheetId(
        'https://docs.google.com/spreadsheets/d/17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0/edit#gid=0',
      ),
    ).toBe('17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0');
  });

  it('returns trimmed raw spreadsheet IDs and handles empty input', () => {
    expect(extractSpreadsheetId('  17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0  ')).toBe(
      '17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0',
    );
    expect(extractSpreadsheetId('   ')).toBe('');
  });

  it('builds canonical Google Sheets edit URLs', () => {
    expect(buildSpreadsheetUrl('17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0')).toBe(
      'https://docs.google.com/spreadsheets/d/17O_30Du9BgU-sKme6GfUNMmxYfY4aot100W9x95Rmr0/edit',
    );
    expect(buildSpreadsheetUrl('')).toBe('');
  });
});
