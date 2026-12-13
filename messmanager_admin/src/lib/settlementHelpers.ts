export interface ItemizedHousingDraftRow {
  uid: string;
  memberCode: string;
  memberName: string;
  seatRentBdt: number;
  gasBdt: number;
  internetBdt: number;
  electricityBdt: number;
  khalaBdt: number;
  previousDueBdt: number;
}

export function computeItemizedSharePoisha(row: ItemizedHousingDraftRow): number {
  const toPoisha = (v: number) => Math.max(0, Math.round((Number.isFinite(v) ? v : 0) * 100));
  return (
    toPoisha(row.seatRentBdt) +
    toPoisha(row.gasBdt) +
    toPoisha(row.internetBdt) +
    toPoisha(row.electricityBdt) +
    toPoisha(row.khalaBdt) +
    toPoisha(row.previousDueBdt)
  );
}

export function computeExitNetDuePoisha(params: {
  returnableDepositBdt: number;
  dueAuntBillBdt: number;
  foodDueBdt: number;
  othersDueBdt: number;
  paidBdt?: number;
}): number {
  const toPoisha = (v: number) => Math.round((Number.isFinite(v) ? v : 0) * 100);
  const dues = toPoisha(params.dueAuntBillBdt) + toPoisha(params.foodDueBdt) + toPoisha(params.othersDueBdt);
  return dues - toPoisha(params.returnableDepositBdt) + toPoisha(params.paidBdt ?? 0);
}
