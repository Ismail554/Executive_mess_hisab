/** Formats integer minor units (`poisha`) with South-Asian grouping (`৳ 1,25,000`). */
export function formatBdtPoisha(amountPoisha: number, showZeroPoysha = false): string {
  const isNegative = amountPoisha < 0;
  const abs = Math.abs(Math.trunc(amountPoisha));
  const taka = Math.floor(abs / 100);
  const poysha = abs % 100;

  const grouped = formatSouthAsianGrouping(taka);
  const poyshaPart = poysha > 0 || showZeroPoysha ? `.${String(poysha).padStart(2, '0')}` : '';
  return `${isNegative ? '-' : ''}৳ ${grouped}${poyshaPart}`;
}

function formatSouthAsianGrouping(value: number): string {
  const digits = String(value);
  if (digits.length <= 3) return digits;
  const lastThree = digits.slice(-3);
  let rest = digits.slice(0, -3);
  const groups: string[] = [];
  while (rest.length > 2) {
    groups.unshift(rest.slice(-2));
    rest = rest.slice(0, -2);
  }
  if (rest.length > 0) groups.unshift(rest);
  return `${groups.join(',')},${lastThree}`;
}

/** Neutralizes CSV formula-injection prefixes (=, +, -, @, tab, CR) and quotes fields safely. */
export function escapeCsvCell(raw: unknown): string {
  const text = raw === null || raw === undefined ? '' : String(raw);
  const neutralized = /^[=+\-@\t\r]/.test(text) ? `'${text}` : text;
  const escaped = neutralized.replace(/"/g, '""');
  return `"${escaped}"`;
}

export function buildSafeCsv(headers: string[], rows: Array<Array<unknown>>): string {
  const headLine = headers.map(escapeCsvCell).join(',');
  const bodyLines = rows.map((row) => row.map(escapeCsvCell).join(','));
  return [headLine, ...bodyLines].join('\n');
}
