export type AppRole = "admin" | "user" | "kunde" | "caller";

const ROLE_PRIORITY: AppRole[] = ["admin", "kunde", "caller", "user"];

export function resolveAppRole(rows: ReadonlyArray<{ role: string }>): AppRole | null {
  return ROLE_PRIORITY.find((role) => rows.some((row) => row.role === role)) ?? null;
}