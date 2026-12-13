import { httpsCallable } from 'firebase/functions';
import { functions } from './firebase';

export async function callBackend<TReq extends Record<string, unknown>, TRes = Record<string, unknown>>(
  functionName: string,
  messId: string,
  payload: TReq,
): Promise<TRes> {
  const callable = httpsCallable<TReq & { messId: string; idempotencyKey: string }, TRes>(
    functions,
    functionName,
  );
  const res = await callable({
    messId,
    idempotencyKey: crypto.randomUUID(),
    ...payload,
  });
  return res.data;
}
