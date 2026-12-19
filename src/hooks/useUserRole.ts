import { useEffect, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/contexts/AuthContext";
import { resolveAppRole, type AppRole } from "@/lib/appRole";

export type { AppRole } from "@/lib/appRole";

export const useUserRole = () => {
  const { user } = useAuth();
  const [role, setRole] = useState<AppRole | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [attempt, setAttempt] = useState(0);

  useEffect(() => {
    let cancelled = false;
    setRole(null);
    setError(null);
    if (!user) {
      setLoading(false);
      return;
    }
    setLoading(true);

    const fetchRole = async () => {
      try {
        const { data, error: queryError } = await supabase
          .from("user_roles")
          .select("role")
          .eq("user_id", user.id);
        if (queryError) throw queryError;
        const resolvedRole = resolveAppRole(data ?? []);
        if (!resolvedRole) throw new Error("Keine Rolle vorhanden");
        if (!cancelled) setRole(resolvedRole);
      } catch {
        if (!cancelled) setError("Deine Zugriffsrechte konnten nicht geladen werden. Bitte versuche es erneut.");
      } finally {
        if (!cancelled) setLoading(false);
      }
    };

    fetchRole();
    return () => { cancelled = true; };
  }, [user?.id, attempt]);

  return { role, loading, error, retry: () => setAttempt((value) => value + 1), isAdmin: role === "admin", isKunde: role === "kunde", isCaller: role === "caller" };
};
