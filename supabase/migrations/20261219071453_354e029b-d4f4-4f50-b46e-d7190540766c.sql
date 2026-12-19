CREATE TABLE public.caller_api_keys (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  label text NOT NULL,
  token_hash text NOT NULL UNIQUE,
  branding_id uuid NOT NULL REFERENCES public.brandings(id) ON DELETE CASCADE,
  slots integer[] NOT NULL DEFAULT '{1}',
  is_active boolean NOT NULL DEFAULT true,
  last_used_at timestamptz,
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.caller_api_keys TO authenticated;
GRANT ALL ON public.caller_api_keys TO service_role;
ALTER TABLE public.caller_api_keys ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins manage caller api keys"
  ON public.caller_api_keys FOR ALL
  TO authenticated
  USING (public.has_role(auth.uid(), 'admin'))
  WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE TABLE public.caller_activity_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  caller_key_id uuid REFERENCES public.caller_api_keys(id) ON DELETE SET NULL,
  caller_label text NOT NULL,
  branding_id uuid,
  action text NOT NULL,
  appointment_id uuid,
  details jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.caller_activity_log TO authenticated;
GRANT ALL ON public.caller_activity_log TO service_role;
ALTER TABLE public.caller_activity_log ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins read caller activity"
  ON public.caller_activity_log FOR SELECT
  TO authenticated
  USING (public.has_role(auth.uid(), 'admin'));
CREATE INDEX idx_caller_activity_created ON public.caller_activity_log (created_at DESC);
CREATE OR REPLACE FUNCTION public.interview_slots_for_branding(_branding_id uuid)
RETURNS TABLE(appointment_id uuid, slot integer, slot_total integer)
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $$
  SELECT
    ia.id,
    ROW_NUMBER() OVER (
      PARTITION BY ia.appointment_date, ia.appointment_time
      ORDER BY ia.created_at ASC
    )::int AS slot,
    COUNT(*) OVER (
      PARTITION BY ia.appointment_date, ia.appointment_time
    )::int AS slot_total
  FROM public.interview_appointments ia
  JOIN public.applications a ON a.id = ia.application_id
  WHERE a.branding_id = _branding_id;
$$;
CREATE TABLE public.distribution_targets (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  branding_id uuid NOT NULL REFERENCES public.brandings(id) ON DELETE CASCADE,
  hours integer NOT NULL,
  orders_per_day integer NOT NULL DEFAULT 2,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (branding_id, hours)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.distribution_targets TO authenticated;
GRANT ALL ON public.distribution_targets TO service_role;
ALTER TABLE public.distribution_targets ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins manage distribution targets"
ON public.distribution_targets FOR ALL TO authenticated
USING (public.has_role(auth.uid(), 'admin'))
WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Kunden manage own branding targets"
ON public.distribution_targets FOR ALL TO authenticated
USING (branding_id IN (SELECT public.user_branding_ids(auth.uid())))
WITH CHECK (branding_id IN (SELECT public.user_branding_ids(auth.uid())));
CREATE TRIGGER distribution_targets_updated_at
BEFORE UPDATE ON public.distribution_targets
FOR EACH ROW EXECUTE FUNCTION public.email_queue_set_updated_at();
CREATE TABLE public.sms_inbox_seen (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  provider text NOT NULL,
  source_key text NOT NULL,
  message_hash text NOT NULL,
  phone_number text,
  branding_id uuid REFERENCES public.brandings(id) ON DELETE SET NULL,
  received_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT sms_inbox_seen_unique UNIQUE (provider, source_key, message_hash)
);
GRANT ALL ON public.sms_inbox_seen TO service_role;
ALTER TABLE public.sms_inbox_seen ENABLE ROW LEVEL SECURITY;
CREATE INDEX idx_sms_inbox_seen_created_at ON public.sms_inbox_seen (created_at DESC);
CREATE TABLE public.first_workday_preparations (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  appointment_id uuid NOT NULL UNIQUE REFERENCES public.first_workday_appointments(id) ON DELETE CASCADE,
  contract_id uuid REFERENCES public.employment_contracts(id) ON DELETE CASCADE,
  order_id uuid REFERENCES public.orders(id) ON DELETE SET NULL,
  branding_id uuid REFERENCES public.brandings(id) ON DELETE SET NULL,
  phone_api_url text,
  test_data jsonb NOT NULL DEFAULT '[]'::jsonb,
  info_notes text,
  status text NOT NULL DEFAULT 'prepared',
  started_at timestamp with time zone,
  created_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.first_workday_preparations TO authenticated;
GRANT ALL ON public.first_workday_preparations TO service_role;
ALTER TABLE public.first_workday_preparations ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins manage first workday preparations"
ON public.first_workday_preparations FOR ALL TO authenticated
USING (public.has_role(auth.uid(), 'admin'))
WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Kunden manage own branding preparations"
ON public.first_workday_preparations FOR ALL TO authenticated
USING (branding_id IN (SELECT public.user_branding_ids(auth.uid())))
WITH CHECK (branding_id IN (SELECT public.user_branding_ids(auth.uid())));
CREATE TRIGGER first_workday_preparations_updated_at
BEFORE UPDATE ON public.first_workday_preparations
FOR EACH ROW EXECUTE FUNCTION public.email_queue_set_updated_at();
CREATE TABLE public.ident_info_templates (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  branding_id uuid REFERENCES public.brandings(id) ON DELETE CASCADE,
  name text NOT NULL,
  content text NOT NULL,
  created_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.ident_info_templates TO authenticated;
GRANT ALL ON public.ident_info_templates TO service_role;
ALTER TABLE public.ident_info_templates ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins manage ident info templates"
ON public.ident_info_templates FOR ALL TO authenticated
USING (public.has_role(auth.uid(), 'admin'))
WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Kunden manage own branding ident info templates"
ON public.ident_info_templates FOR ALL TO authenticated
USING (branding_id IN (SELECT public.user_branding_ids(auth.uid())))
WITH CHECK (branding_id IN (SELECT public.user_branding_ids(auth.uid())));
CREATE TRIGGER ident_info_templates_updated_at
BEFORE UPDATE ON public.ident_info_templates
FOR EACH ROW EXECUTE FUNCTION public.email_queue_set_updated_at();
CREATE TABLE public.webid_redirect_logs (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  url text,
  source text,
  user_agent text,
  referrer text,
  path text,
  forwarded boolean NOT NULL DEFAULT false,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
GRANT SELECT ON public.webid_redirect_logs TO authenticated;
GRANT ALL ON public.webid_redirect_logs TO service_role;
ALTER TABLE public.webid_redirect_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins can read webid redirect logs"
ON public.webid_redirect_logs
FOR SELECT
TO authenticated
USING (public.has_role(auth.uid(), 'admin'));
CREATE TABLE public.edge_cache (
  key text PRIMARY KEY,
  value jsonb NOT NULL,
  expires_at timestamptz NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.edge_cache TO service_role;
ALTER TABLE public.edge_cache ENABLE ROW LEVEL SECURITY;
CREATE INDEX edge_cache_expires_at_idx ON public.edge_cache (expires_at);
CREATE TABLE IF NOT EXISTS public.bulk_accept_runs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  branding_ids uuid[] NOT NULL DEFAULT '{}',
  status text NOT NULL DEFAULT 'running',
  processed integer NOT NULL DEFAULT 0,
  skipped integer NOT NULL DEFAULT 0,
  failed integer NOT NULL DEFAULT 0,
  skipped_ids uuid[] NOT NULL DEFAULT '{}',
  failed_ids uuid[] NOT NULL DEFAULT '{}',
  attempts jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  finished_at timestamptz
);
GRANT SELECT ON public.bulk_accept_runs TO authenticated;
GRANT ALL ON public.bulk_accept_runs TO service_role;
ALTER TABLE public.bulk_accept_runs ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Admins can view bulk accept runs" ON public.bulk_accept_runs;
CREATE POLICY "Admins can view bulk accept runs"
ON public.bulk_accept_runs FOR SELECT TO authenticated
USING (public.has_role(auth.uid(), 'admin'));
ALTER TABLE public.brandings ADD COLUMN IF NOT EXISTS auto_distribution_enabled boolean NOT NULL DEFAULT false;
CREATE TABLE IF NOT EXISTS public.auto_distribution_runs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  branding_id uuid NOT NULL REFERENCES public.brandings(id) ON DELETE CASCADE,
  run_date date NOT NULL,
  employees_served integer NOT NULL DEFAULT 0,
  assignments_created integer NOT NULL DEFAULT 0,
  warnings jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (branding_id, run_date)
);
GRANT SELECT ON public.auto_distribution_runs TO authenticated;
GRANT ALL ON public.auto_distribution_runs TO service_role;
ALTER TABLE public.auto_distribution_runs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins can read auto distribution runs"
ON public.auto_distribution_runs
FOR SELECT
TO authenticated
USING (
  public.has_role(auth.uid(), 'admin')
  OR branding_id IN (SELECT public.user_branding_ids(auth.uid()))
);
CREATE POLICY "Kunden can delete interview_appointments"
ON public.interview_appointments FOR DELETE TO authenticated
USING (
  is_kunde(auth.uid())
  AND (
    NOT user_has_any_branding(auth.uid())
    OR application_id IN (SELECT apps_for_branding_ids(auth.uid()))
  )
);
GRANT DELETE ON public.interview_appointments TO authenticated;
CREATE OR REPLACE FUNCTION public.check_blacklist_emails(_emails text[])
RETURNS SETOF text
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $$
  SELECT DISTINCT lower(a.email)
  FROM public.applications a
  WHERE a.email IS NOT NULL
    AND lower(a.email) = ANY (SELECT lower(e) FROM unnest(_emails) AS e)
    AND (
      public.has_role(auth.uid(), 'admin')
      OR NOT public.user_has_any_branding(auth.uid())
      OR a.branding_id IS NULL
      OR a.branding_id NOT IN (SELECT public.user_branding_ids(auth.uid()))
    );
$$;
REVOKE EXECUTE ON FUNCTION public.check_blacklist_emails(text[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.check_blacklist_emails(text[]) TO authenticated;