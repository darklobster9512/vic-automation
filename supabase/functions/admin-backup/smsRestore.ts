type SmsRow = Record<string, unknown> & { id: string; event_type: string };

// Event type is the stable identity; generated IDs can differ between restores.
export function planSmsRestore(
  rows: SmsRow[],
  existing: { id: string; event_type: string }[],
  overwrite: boolean,
) {
  const ids = new Map(existing.map((row) => [row.event_type, row.id]));
  const unique = new Map<string, SmsRow>();
  for (const row of rows) {
    if (!overwrite && (ids.has(row.event_type) || unique.has(row.event_type))) continue;
    unique.set(row.event_type, { ...row, id: ids.get(row.event_type) ?? row.id });
  }
  return { rows: [...unique.values()], skipped: rows.length - unique.size };
}