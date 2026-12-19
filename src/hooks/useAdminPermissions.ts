import { useEffect, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/contexts/AuthContext";
import { useUserRole } from "@/hooks/useUserRole";

interface AdminPermissions {
  allowedPaths: string[] | null;
  loading: boolean;
  hasAccess: (path: string) => boolean;
}

export const useAdminPermissions = (): AdminPermissions => {
  const { user } = useAuth();
  const { role, loading: roleLoading, error: roleError } = useUserRole();
  const [allowedPaths, setAllowedPaths] = useState<string[] | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let cancelled = false;
    if (!user) {
      setAllowedPaths(null);
      setLoading(false);
      return;
    }
    setLoading(true);
    setAllowedPaths([]);
    if (roleLoading) return;
    if (roleError || !role) {
      setLoading(false);
      return;
    }

    const fetch = async () => {
      const { data, error } = await supabase.from("admin_permissions" as any).select("allowed_path").eq("user_id", user.id);
      if (cancelled) return;
      const isCaller = role === "caller";
      const CALLER_DEFAULT = ["/admin/bewerbungsgespraeche", "/admin/bewerbungen"];

      if (error) {
        console.error("Error fetching admin permissions:", error);
        setAllowedPaths(isCaller ? CALLER_DEFAULT : null);
      } else if (!data || data.length === 0) {
        // No entries = full access (never for callers)
        setAllowedPaths(isCaller ? CALLER_DEFAULT : null);
      } else {
        setAllowedPaths((data as any[]).map((d) => d.allowed_path));
      }
      setLoading(false);
    };

    fetch();
    return () => { cancelled = true; };
  }, [user?.id, role, roleLoading, roleError]);

  const hasAccess = (path: string): boolean => {
    if (loading || roleLoading || roleError) return false;
    if (allowedPaths === null) return true;
    return allowedPaths.includes(path);
  };

  return { allowedPaths, loading: loading || roleLoading, hasAccess };
};
