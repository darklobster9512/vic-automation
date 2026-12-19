import { describe, expect, it } from "vitest";
import { resolveAppRole } from "@/lib/appRole";

describe("effective application role", () => {
  it("keeps admin access when employee access also exists", () => {
    expect(resolveAppRole([{ role: "user" }, { role: "admin" }])).toBe("admin");
  });
  it.each(["admin", "kunde", "caller", "user"])("recognizes a single %s role", (role) => {
    expect(resolveAppRole([{ role }])).toBe(role);
  });
  it("keeps caller restrictions with an additional employee role", () => {
    expect(resolveAppRole([{ role: "user" }, { role: "caller" }])).toBe("caller");
  });
  it("prioritizes customer access over caller and employee access", () => {
    expect(resolveAppRole([{ role: "caller" }, { role: "user" }, { role: "kunde" }])).toBe("kunde");
  });
  it("does not grant access for missing or unknown roles", () => {
    expect(resolveAppRole([])).toBeNull();
    expect(resolveAppRole([{ role: "unknown" }])).toBeNull();
  });
});