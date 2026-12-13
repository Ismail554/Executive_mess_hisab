import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';
import {
  DEFAULT_SHEETS_STREAMS,
  backfillMessToSheets,
} from '../services/sheetsSyncService';
import { baseCommandSchema } from '../types/domain';
import { requireSuperAdmin } from '../utils/auth';
import { runIdempotent } from '../utils/idempotency';

const db = () => admin.firestore();

export const configureSheetsSyncSchema = baseCommandSchema
  .extend({
    enabled: z.boolean(),
    spreadsheetId: z.string().trim(),
    transport: z.enum(['sheetsApi', 'appsScriptWebhook']).default('sheetsApi'),
    webhookUrl: z.string().trim().optional().default(''),
    streams: z
      .object({
        auditEvents: z.boolean().default(true),
        journals: z.boolean().default(true),
        meals: z.boolean().default(true),
        billsAndBazar: z.boolean().default(true),
        memberBalances: z.boolean().default(true),
      })
      .default(DEFAULT_SHEETS_STREAMS),
  })
  .superRefine((val, ctx) => {
    if (val.enabled && val.spreadsheetId.length < 10) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['spreadsheetId'],
        message: 'A valid Google Spreadsheet ID (min 10 chars) is required when sync is enabled.',
      });
    }
    if (val.transport === 'appsScriptWebhook') {
      if (!val.webhookUrl) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ['webhookUrl'],
          message: 'Apps Script webhook URL is required for appsScriptWebhook transport.',
        });
      } else {
        try {
          const parsed = new URL(val.webhookUrl);
          if (parsed.protocol !== 'https:' && parsed.protocol !== 'http:') {
            throw new Error('Invalid protocol');
          }
        } catch {
          ctx.addIssue({
            code: z.ZodIssueCode.custom,
            path: ['webhookUrl'],
            message: 'webhookUrl must be a valid HTTP/HTTPS URL.',
          });
        }
      }
    }
  });

export const configureGoogleSheetsSync = onCall(async (request) => {
  const actorUid = await requireSuperAdmin(request, db());
  const parsed = configureSheetsSyncSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  return runIdempotent(
    db(),
    data.messId,
    'configureGoogleSheetsSync',
    actorUid,
    data.idempotencyKey,
    data,
    async (tx) => {
      const nowIso = new Date().toISOString();
      const integrationRef = db().doc(`messes/${data.messId}/integrations/googleSheets`);
      tx.set(
        integrationRef,
        {
          enabled: data.enabled,
          spreadsheetId: data.spreadsheetId,
          transport: data.transport,
          webhookUrl: data.webhookUrl,
          streams: data.streams,
          lastError: null,
          updatedAtUtc: nowIso,
          updatedBy: actorUid,
        },
        { merge: true },
      );

      const auditRef = db().collection(`messes/${data.messId}/auditEvents`).doc();
      tx.set(auditRef, {
        actorUid,
        action: 'CONFIGURE_GOOGLE_SHEETS_SYNC',
        entity: `integrations/googleSheets`,
        reason: `enabled=${data.enabled}, transport=${data.transport}`,
        createdAtUtc: nowIso,
      });

      return {
        configured: true,
        enabled: data.enabled,
        spreadsheetId: data.spreadsheetId,
        transport: data.transport,
      };
    },
  );
});

export const triggerGoogleSheetsBackfill = onCall(async (request) => {
  const actorUid = await requireSuperAdmin(request, db());
  const parsed = baseCommandSchema.safeParse(request.data);
  if (!parsed.success) throw new HttpsError('invalid-argument', parsed.error.message);
  const data = parsed.data;

  const integrationSnap = await db().doc(`messes/${data.messId}/integrations/googleSheets`).get();
  if (!integrationSnap.exists || !integrationSnap.data()?.enabled || !integrationSnap.data()?.spreadsheetId) {
    throw new HttpsError(
      'failed-precondition',
      'Enable and save a valid Google Spreadsheet ID before running backfill.',
    );
  }

  const summary = await backfillMessToSheets(db(), data.messId);
  await db().collection(`messes/${data.messId}/auditEvents`).add({
    actorUid,
    action: 'TRIGGER_GOOGLE_SHEETS_BACKFILL',
    entity: 'integrations/googleSheets',
    reason: `synced=${summary.synced}, skipped=${summary.skipped}, failed=${summary.failed}`,
    createdAtUtc: new Date().toISOString(),
  });

  return summary;
});
