import { createSign } from 'crypto';

export type CellValue = string | number | boolean;

export interface SheetsTransport {
  appendRows(
    spreadsheetId: string,
    sheetName: string,
    headers: readonly string[],
    rows: CellValue[][],
  ): Promise<void>;
  upsertRowByKey(
    spreadsheetId: string,
    sheetName: string,
    headers: readonly string[],
    keyValue: string,
    row: CellValue[],
  ): Promise<void>;
  replaceSheetValues?(
    spreadsheetId: string,
    sheetName: string,
    rows: CellValue[][],
  ): Promise<void>;
}

const SHEETS_API_BASE = 'https://sheets.googleapis.com/v4/spreadsheets';
const SHEETS_SCOPE = 'https://www.googleapis.com/auth/spreadsheets';
const OAUTH_TOKEN_URL = 'https://oauth2.googleapis.com/token';
const METADATA_TOKEN_URL =
  'http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token';

let cachedToken: { token: string; expiresAtMs: number } | null = null;

/** Sanitizes a cell value against spreadsheet formula injection while keeping numbers numeric. */
export function sanitizeSheetCell(value: unknown): CellValue {
  if (typeof value === 'number') {
    return Number.isFinite(value) ? value : 0;
  }
  if (typeof value === 'boolean') {
    return value;
  }
  if (value === null || value === undefined) {
    return '';
  }
  const text = String(value);
  return /^[=+\-@\t\r]/.test(text) ? `'${text}` : text;
}

function base64UrlEncode(input: string | Buffer): string {
  return Buffer.from(input)
    .toString('base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');
}

/** Signs a Google OAuth2 service account JWT using Node crypto (zero external dependencies). */
export function createServiceAccountJwt(
  clientEmail: string,
  privateKey: string,
  nowSec = Math.floor(Date.now() / 1000),
): string {
  const header = base64UrlEncode(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const payload = base64UrlEncode(
    JSON.stringify({
      iss: clientEmail,
      scope: SHEETS_SCOPE,
      aud: OAUTH_TOKEN_URL,
      iat: nowSec,
      exp: nowSec + 3600,
    }),
  );
  const signingInput = `${header}.${payload}`;
  const signer = createSign('RSA-SHA256');
  signer.update(signingInput);
  signer.end();
  const signature = base64UrlEncode(signer.sign(privateKey.replace(/\\n/g, '\n')));
  return `${signingInput}.${signature}`;
}

interface ServiceAccountKey {
  client_email?: string;
  private_key?: string;
}

function parseServiceAccountFromEnv(): ServiceAccountKey | null {
  const raw = process.env.GOOGLE_SHEETS_SERVICE_ACCOUNT_JSON?.trim();
  if (!raw) return null;
  const decoded = raw.startsWith('{') ? raw : Buffer.from(raw, 'base64').toString('utf8');
  return JSON.parse(decoded) as ServiceAccountKey;
}

/** Obtains a Google OAuth2 access token from service account JSON env or GCP metadata ADC. */
export async function getGoogleAccessToken(): Promise<string> {
  const nowMs = Date.now();
  if (cachedToken && cachedToken.expiresAtMs - 60_000 > nowMs) {
    return cachedToken.token;
  }

  const sa = parseServiceAccountFromEnv();
  if (sa?.client_email && sa?.private_key) {
    const assertion = createServiceAccountJwt(sa.client_email, sa.private_key, Math.floor(nowMs / 1000));
    const body = new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    });
    const res = await fetch(OAUTH_TOKEN_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body,
    });
    if (!res.ok) {
      throw new Error(`OAuth token exchange failed (${res.status}): ${await res.text()}`);
    }
    const json = (await res.json()) as { access_token: string; expires_in?: number };
    cachedToken = {
      token: json.access_token,
      expiresAtMs: nowMs + (json.expires_in ?? 3600) * 1000,
    };
    return json.access_token;
  }

  try {
    const res = await fetch(METADATA_TOKEN_URL, {
      headers: { 'Metadata-Flavor': 'Google' },
    });
    if (res.ok) {
      const json = (await res.json()) as { access_token: string; expires_in?: number };
      cachedToken = {
        token: json.access_token,
        expiresAtMs: nowMs + (json.expires_in ?? 3600) * 1000,
      };
      return json.access_token;
    }
  } catch {
    // Metadata server unavailable outside GCP runtime.
  }

  throw new Error(
    'Google Sheets credentials unavailable. Set GOOGLE_SHEETS_SERVICE_ACCOUNT_JSON or configure Apps Script Webhook transport.',
  );
}

/** Direct Google Sheets REST API v4 transport using OAuth2 Service Account / ADC tokens. */
export class GoogleSheetsApiTransport implements SheetsTransport {
  async appendRows(
    spreadsheetId: string,
    sheetName: string,
    _headers: readonly string[],
    rows: CellValue[][],
  ): Promise<void> {
    if (rows.length === 0) return;
    const token = await getGoogleAccessToken();
    const range = encodeURIComponent(`${sheetName}!A1`);
    const url = `${SHEETS_API_BASE}/${encodeURIComponent(spreadsheetId)}/values/${range}:append?valueInputOption=USER_ENTERED&insertDataOption=INSERT_ROWS`;
    const res = await fetch(url, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ values: rows }),
    });
    if (!res.ok) {
      throw new Error(`Sheets appendRows failed (${res.status}): ${await res.text()}`);
    }
  }

  async upsertRowByKey(
    spreadsheetId: string,
    sheetName: string,
    headers: readonly string[],
    keyValue: string,
    row: CellValue[],
  ): Promise<void> {
    const token = await getGoogleAccessToken();
    const readRange = encodeURIComponent(`${sheetName}!A:A`);
    const readUrl = `${SHEETS_API_BASE}/${encodeURIComponent(spreadsheetId)}/values/${readRange}`;
    const readRes = await fetch(readUrl, {
      headers: { Authorization: `Bearer ${token}` },
    });
    if (!readRes.ok) {
      throw new Error(`Sheets column lookup failed (${readRes.status}): ${await readRes.text()}`);
    }
    const readJson = (await readRes.json()) as { values?: string[][] };
    const colValues = readJson.values ?? [];
    const matchIndex = colValues.findIndex((cols) => cols[0] === keyValue);

    if (matchIndex === -1) {
      await this.appendRows(spreadsheetId, sheetName, headers, [row]);
      return;
    }

    const rowNumber = matchIndex + 1;
    const updateRange = encodeURIComponent(`${sheetName}!A${rowNumber}`);
    const updateUrl = `${SHEETS_API_BASE}/${encodeURIComponent(spreadsheetId)}/values/${updateRange}?valueInputOption=USER_ENTERED`;
    const updateRes = await fetch(updateUrl, {
      method: 'PUT',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ values: [row] }),
    });
    if (!updateRes.ok) {
      throw new Error(`Sheets upsertRow failed (${updateRes.status}): ${await updateRes.text()}`);
    }
  }

  async replaceSheetValues(
    spreadsheetId: string,
    sheetName: string,
    rows: CellValue[][],
  ): Promise<void> {
    if (rows.length === 0) return;
    const token = await getGoogleAccessToken();
    const clearRange = encodeURIComponent(`${sheetName}!A1:Z500`);
    await fetch(`${SHEETS_API_BASE}/${encodeURIComponent(spreadsheetId)}/values/${clearRange}:clear`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
      body: '{}',
    });

    const writeRange = encodeURIComponent(`${sheetName}!A1`);
    const writeUrl = `${SHEETS_API_BASE}/${encodeURIComponent(spreadsheetId)}/values/${writeRange}?valueInputOption=USER_ENTERED`;
    const res = await fetch(writeUrl, {
      method: 'PUT',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ values: rows }),
    });
    if (!res.ok) {
      throw new Error(`Sheets replaceSheetValues failed (${res.status}): ${await res.text()}`);
    }
  }
}

/** Webhook transport posting row payloads to a deployed Google Apps Script web app. */
export class AppsScriptWebhookTransport implements SheetsTransport {
  constructor(
    private readonly webhookUrl: string,
    private readonly webhookSecret?: string,
  ) {}

  async appendRows(
    spreadsheetId: string,
    sheetName: string,
    headers: readonly string[],
    rows: CellValue[][],
  ): Promise<void> {
    if (rows.length === 0) return;
    await this.post({ action: 'append', spreadsheetId, sheetName, headers, rows });
  }

  async upsertRowByKey(
    spreadsheetId: string,
    sheetName: string,
    headers: readonly string[],
    keyValue: string,
    row: CellValue[],
  ): Promise<void> {
    await this.post({ action: 'upsert', spreadsheetId, sheetName, headers, keyValue, rows: [row] });
  }

  async replaceSheetValues(
    spreadsheetId: string,
    sheetName: string,
    rows: CellValue[][],
  ): Promise<void> {
    await this.post({ action: 'replace', spreadsheetId, sheetName, headers: rows[0] ?? [], rows });
  }

  private async post(payload: Record<string, unknown>): Promise<void> {
    const res = await fetch(this.webhookUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        ...payload,
        ...(this.webhookSecret ? { secret: this.webhookSecret } : {}),
      }),
    });
    if (!res.ok) {
      throw new Error(`Apps Script webhook failed (${res.status}): ${await res.text()}`);
    }
    const text = await res.text();
    if (text.trim().startsWith('{')) {
      const parsed = JSON.parse(text) as { ok?: boolean; error?: string };
      if (parsed.ok === false) {
        throw new Error(`Apps Script webhook error: ${parsed.error ?? 'Unknown error'}`);
      }
    }
  }
}
