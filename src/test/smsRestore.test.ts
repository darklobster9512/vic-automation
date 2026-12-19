import { describe, expect, it } from "vitest";
import { planSmsRestore } from "../../supabase/functions/admin-backup/smsRestore";

const existing = [{ id: "current-id", event_type: "termin_gebucht" }];
const saved = { id: "backup-id", event_type: "termin_gebucht", message: "Gesicherter Text", label: "Termin" };
const missing = { id: "missing-id", event_type: "probetag_erinnerung", message: "Erinnerung", label: "Probetag" };

describe("SMS restore by event type", () => {
  it("merge leaves an existing event unchanged even when its backup ID differs", () => {
    expect(planSmsRestore([saved], existing, false)).toEqual({ rows: [], skipped: 1 });
  });
  it("overwrite restores contents while preserving the current ID", () => {
    expect(planSmsRestore([saved], existing, true)).toEqual({ rows: [{ ...saved, id: "current-id" }], skipped: 0 });
  });
  it.each([false, true])("adds missing event types in overwrite=%s", (overwrite) => {
    expect(planSmsRestore([missing], existing, overwrite)).toEqual({ rows: [missing], skipped: 0 });
  });
  it("merge keeps the first incoming event and reports duplicate input as skipped", () => {
    expect(planSmsRestore([missing, { ...missing, message: "Später" }], [], false)).toEqual({ rows: [missing], skipped: 1 });
  });
  it("overwrite uses the final incoming contents without creating duplicate events", () => {
    const last = { ...saved, message: "Letzter Stand" };
    expect(planSmsRestore([saved, last], existing, true)).toEqual({ rows: [{ ...last, id: "current-id" }], skipped: 1 });
  });
});