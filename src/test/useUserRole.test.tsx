import { act, renderHook, waitFor } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { useUserRole } from "@/hooks/useUserRole";

const mocks = vi.hoisted(() => ({
  user: null as { id: string } | null,
  query: vi.fn(),
}));
vi.mock("@/contexts/AuthContext", () => ({ useAuth: () => ({ user: mocks.user }) }));
vi.mock("@/integrations/supabase/client", () => ({
  supabase: { from: () => ({ select: () => ({ eq: mocks.query }) }) },
}));

describe("user role loading", () => {
  beforeEach(() => {
    mocks.user = { id: "admin-account" };
    mocks.query.mockReset();
  });

  it("loads all roles and resolves the admin account", async () => {
    mocks.query.mockResolvedValue({ data: [{ role: "user" }, { role: "admin" }], error: null });
    const { result } = renderHook(() => useUserRole());
    expect(result.current.loading).toBe(true);
    await waitFor(() => expect(result.current.isAdmin).toBe(true));
    expect(result.current.loading).toBe(false);
  });

  it("shows an error and permits retry without another sign-in", async () => {
    mocks.query.mockResolvedValueOnce({ data: null, error: { message: "failure" } })
      .mockResolvedValueOnce({ data: [{ role: "admin" }], error: null });
    const { result } = renderHook(() => useUserRole());
    await waitFor(() => expect(result.current.error).not.toBeNull());
    expect(result.current.role).toBeNull();
    act(() => result.current.retry());
    await waitFor(() => expect(result.current.role).toBe("admin"));
    expect(result.current.error).toBeNull();
  });

  it("does not apply a previous account's delayed roles", async () => {
    let finishOld: (value: unknown) => void;
    mocks.query.mockImplementationOnce(() => new Promise((resolve) => { finishOld = resolve; }))
      .mockResolvedValueOnce({ data: [{ role: "user" }], error: null });
    const { result, rerender } = renderHook(() => useUserRole());
    mocks.user = { id: "employee-account" };
    rerender();
    await waitFor(() => expect(result.current.role).toBe("user"));
    await act(async () => finishOld({ data: [{ role: "admin" }], error: null }));
    expect(result.current.role).toBe("user");
    expect(result.current.isAdmin).toBe(false);
  });

  it("resets role and starts loading when a user signs in", async () => {
    mocks.user = null;
    mocks.query.mockResolvedValue({ data: [{ role: "user" }], error: null });
    const { result, rerender } = renderHook(() => useUserRole());
    expect(result.current.loading).toBe(false);
    mocks.user = { id: "employee-account" };
    rerender();
    expect(result.current.loading).toBe(true);
    await waitFor(() => expect(result.current.role).toBe("user"));
  });
});