const SPREADSHEET_URL_REGEX = /\/spreadsheets\/d\/([a-zA-Z0-9-_]+)/;

/** Extracts a clean Google Spreadsheet ID from either a full docs URL or raw ID string. */
export function extractSpreadsheetId(input: string): string {
  const trimmed = input.trim();
  if (!trimmed) return '';
  const match = trimmed.match(SPREADSHEET_URL_REGEX);
  if (match && match[1]) {
    return match[1];
  }
  return trimmed;
}

/** Builds the canonical Google Sheets edit URL for a given spreadsheet ID. */
export function buildSpreadsheetUrl(spreadsheetId: string): string {
  const cleanId = extractSpreadsheetId(spreadsheetId);
  if (!cleanId) return '';
  return `https://docs.google.com/spreadsheets/d/${encodeURIComponent(cleanId)}/edit`;
}
