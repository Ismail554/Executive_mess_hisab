import * as crypto from 'crypto';
import * as admin from 'firebase-admin';
import { HttpsError } from 'firebase-functions/v2/https';

export interface IdempotencyRecord {
  payloadHash: string;
  result: Record<string, unknown>;
}

function stableHash(value: unknown): string {
  const canonical = JSON.stringify(value, (_key, val) => {
    if (val && typeof val === 'object' && !Array.isArray(val)) {
      return Object.keys(val)
        .sort()
        .reduce<Record<string, unknown>>((acc, k) => {
          acc[k] = (val as Record<string, unknown>)[k];
          return acc;
        }, {});
    }
    return val;
  });
  return crypto.createHash('sha256').update(canonical).digest('hex');
}

export async function runIdempotent<T extends Record<string, unknown>>(
  db: admin.firestore.Firestore,
  messId: string,
  commandName: string,
  uid: string,
  idempotencyKey: string,
  payload: unknown,
  handler: (tx: admin.firestore.Transaction) => Promise<T>,
): Promise<T> {
  const receiptKey = crypto
    .createHash('sha256')
    .update(`${messId}:${commandName}:${uid}:${idempotencyKey}`)
    .digest('hex');
  const receiptRef = db.doc(`messes/${messId}/commandReceipts/${receiptKey}`);
  const payloadHash = stableHash({ commandName, uid, payload });

  return db.runTransaction(async (tx) => {
    const existing = await tx.get(receiptRef);
    if (existing.exists) {
      const data = existing.data() as IdempotencyRecord;
      if (data.payloadHash !== payloadHash) {
        throw new HttpsError(
          'already-exists',
          'Idempotency key reused with a different payload.',
        );
      }
      return data.result as T;
    }

    const result = await handler(tx);
    tx.set(receiptRef, {
      commandName,
      uid,
      payloadHash,
      result,
      createdAtUtc: new Date().toISOString(),
    });
    return result;
  });
}
