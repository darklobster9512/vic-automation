GRANT SELECT, INSERT, UPDATE, DELETE ON public.admin_permissions, public.kunde_brandings TO authenticated;
GRANT ALL ON public.admin_permissions, public.kunde_brandings TO service_role;
GRANT SELECT, UPDATE ON public.applications TO authenticated;
GRANT SELECT, UPDATE, DELETE ON public.interview_appointments TO authenticated;
GRANT SELECT ON public.trial_day_appointments TO authenticated;
DROP POLICY IF EXISTS "Callers can select assigned applications" ON public.applications;
CREATE POLICY "Callers can select assigned applications" ON public.applications FOR SELECT TO authenticated USING (public.is_caller(auth.uid()) AND branding_id IN (SELECT public.user_branding_ids(auth.uid())));
DROP POLICY IF EXISTS "Callers can update assigned applications" ON public.applications;
CREATE POLICY "Callers can update assigned applications" ON public.applications FOR UPDATE TO authenticated USING (public.is_caller(auth.uid()) AND branding_id IN (SELECT public.user_branding_ids(auth.uid()))) WITH CHECK (public.is_caller(auth.uid()) AND branding_id IN (SELECT public.user_branding_ids(auth.uid())));
DROP POLICY IF EXISTS "Callers can select assigned interview appointments" ON public.interview_appointments;
CREATE POLICY "Callers can select assigned interview appointments" ON public.interview_appointments FOR SELECT TO authenticated USING (public.is_caller(auth.uid()) AND application_id IN (SELECT public.apps_for_branding_ids(auth.uid())));
DROP POLICY IF EXISTS "Callers can update assigned interview appointments" ON public.interview_appointments;
CREATE POLICY "Callers can update assigned interview appointments" ON public.interview_appointments FOR UPDATE TO authenticated USING (public.is_caller(auth.uid()) AND application_id IN (SELECT public.apps_for_branding_ids(auth.uid()))) WITH CHECK (public.is_caller(auth.uid()) AND application_id IN (SELECT public.apps_for_branding_ids(auth.uid())));
DROP POLICY IF EXISTS "Callers can delete assigned interview appointments" ON public.interview_appointments;
CREATE POLICY "Callers can delete assigned interview appointments" ON public.interview_appointments FOR DELETE TO authenticated USING (public.is_caller(auth.uid()) AND application_id IN (SELECT public.apps_for_branding_ids(auth.uid())));
DROP POLICY IF EXISTS "Callers can select assigned trial day appointments" ON public.trial_day_appointments;
CREATE POLICY "Callers can select assigned trial day appointments" ON public.trial_day_appointments FOR SELECT TO authenticated USING (public.is_caller(auth.uid()) AND application_id IN (SELECT public.apps_for_branding_ids(auth.uid())));
CREATE SCHEMA IF NOT EXISTS private;
CREATE OR REPLACE FUNCTION private.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = auth.uid() AND role = 'admin'
  )
$$;
GRANT USAGE ON SCHEMA private TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_admin() TO authenticated;
REVOKE EXECUTE ON FUNCTION private.is_admin() FROM anon, public;
DROP POLICY IF EXISTS "branding_logos_read" ON storage.objects;
CREATE POLICY "branding_logos_read" ON storage.objects FOR SELECT USING (bucket_id = 'branding-logos');
DROP POLICY IF EXISTS "branding_logos_insert" ON storage.objects;
CREATE POLICY "branding_logos_insert" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'branding-logos' AND private.is_admin());
DROP POLICY IF EXISTS "branding_logos_update" ON storage.objects;
CREATE POLICY "branding_logos_update" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = 'branding-logos' AND private.is_admin());
DROP POLICY IF EXISTS "branding_logos_delete" ON storage.objects;
CREATE POLICY "branding_logos_delete" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'branding-logos' AND private.is_admin());
DROP POLICY IF EXISTS "avatars_read" ON storage.objects;
CREATE POLICY "avatars_read" ON storage.objects FOR SELECT USING (bucket_id = 'avatars');
DROP POLICY IF EXISTS "avatars_insert" ON storage.objects;
CREATE POLICY "avatars_insert" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'avatars' AND ((storage.foldername(name))[1] = auth.uid()::text OR private.is_admin()));
DROP POLICY IF EXISTS "avatars_update" ON storage.objects;
CREATE POLICY "avatars_update" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = 'avatars' AND ((storage.foldername(name))[1] = auth.uid()::text OR private.is_admin()));
DROP POLICY IF EXISTS "avatars_delete" ON storage.objects;
CREATE POLICY "avatars_delete" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'avatars' AND ((storage.foldername(name))[1] = auth.uid()::text OR private.is_admin()));
DROP POLICY IF EXISTS "contract_documents_read" ON storage.objects;
CREATE POLICY "contract_documents_read" ON storage.objects FOR SELECT USING (bucket_id = 'contract-documents');
DROP POLICY IF EXISTS "contract_documents_insert" ON storage.objects;
CREATE POLICY "contract_documents_insert" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'contract-documents');
DROP POLICY IF EXISTS "contract_documents_update" ON storage.objects;
CREATE POLICY "contract_documents_update" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = 'contract-documents');
DROP POLICY IF EXISTS "contract_documents_delete" ON storage.objects;
CREATE POLICY "contract_documents_delete" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'contract-documents');
DROP POLICY IF EXISTS "application_documents_read" ON storage.objects;
CREATE POLICY "application_documents_read" ON storage.objects FOR SELECT USING (bucket_id = 'application-documents');
DROP POLICY IF EXISTS "application_documents_insert" ON storage.objects;
CREATE POLICY "application_documents_insert" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'application-documents');
DROP POLICY IF EXISTS "application_documents_update" ON storage.objects;
CREATE POLICY "application_documents_update" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = 'application-documents' AND private.is_admin());
DROP POLICY IF EXISTS "application_documents_delete" ON storage.objects;
CREATE POLICY "application_documents_delete" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'application-documents' AND private.is_admin());
DROP POLICY IF EXISTS "chat_attachments_read" ON storage.objects;
CREATE POLICY "chat_attachments_read" ON storage.objects FOR SELECT USING (bucket_id = 'chat-attachments');
DROP POLICY IF EXISTS "chat_attachments_insert" ON storage.objects;
CREATE POLICY "chat_attachments_insert" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'chat-attachments');
DROP POLICY IF EXISTS "chat_attachments_update" ON storage.objects;
CREATE POLICY "chat_attachments_update" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = 'chat-attachments' AND private.is_admin());
DROP POLICY IF EXISTS "chat_attachments_delete" ON storage.objects;
CREATE POLICY "chat_attachments_delete" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'chat-attachments' AND private.is_admin());
DROP POLICY IF EXISTS "order_attachments_read" ON storage.objects;
CREATE POLICY "order_attachments_read" ON storage.objects FOR SELECT USING (bucket_id = 'order-attachments');
DROP POLICY IF EXISTS "order_attachments_insert" ON storage.objects;
CREATE POLICY "order_attachments_insert" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'order-attachments');
DROP POLICY IF EXISTS "order_attachments_update" ON storage.objects;
CREATE POLICY "order_attachments_update" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = 'order-attachments');
DROP POLICY IF EXISTS "order_attachments_delete" ON storage.objects;
CREATE POLICY "order_attachments_delete" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'order-attachments' AND private.is_admin());
CREATE INDEX IF NOT EXISTS idx_chat_messages_unread ON public.chat_messages (contract_id, sender_role, read);
CREATE INDEX IF NOT EXISTS idx_oa_contract_status ON public.order_assignments (contract_id, status);
CREATE INDEX IF NOT EXISTS idx_oa_status ON public.order_assignments (status);
CREATE INDEX IF NOT EXISTS idx_ec_user ON public.employment_contracts (user_id);
CREATE INDEX IF NOT EXISTS idx_ec_branding ON public.employment_contracts (branding_id);
CREATE INDEX IF NOT EXISTS idx_app_branding_status ON public.applications (branding_id, status);
CREATE INDEX IF NOT EXISTS idx_app_email ON public.applications (lower(email));
CREATE INDEX IF NOT EXISTS idx_app_phone ON public.applications (phone);
CREATE INDEX IF NOT EXISTS idx_ia_datetime ON public.interview_appointments (appointment_date, appointment_time);
CREATE INDEX IF NOT EXISTS idx_fwa_contract ON public.first_workday_appointments (contract_id);
CREATE INDEX IF NOT EXISTS idx_fwa_application ON public.first_workday_appointments (application_id);
CREATE INDEX IF NOT EXISTS idx_fwa_datetime ON public.first_workday_appointments (appointment_date, appointment_time);
CREATE INDEX IF NOT EXISTS idx_tda_application ON public.trial_day_appointments (application_id);
CREATE INDEX IF NOT EXISTS idx_is_phone ON public.ident_sessions (phone_api_url, updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_is_contract ON public.ident_sessions (contract_id);
CREATE INDEX IF NOT EXISTS idx_is_order ON public.ident_sessions (order_id);
CREATE INDEX IF NOT EXISTS idx_is_status ON public.ident_sessions (status);
CREATE INDEX IF NOT EXISTS idx_orders_branding ON public.orders (branding_id);
CREATE INDEX IF NOT EXISTS idx_kb_user ON public.kunde_brandings (user_id);
CREATE INDEX IF NOT EXISTS idx_ur_user ON public.user_roles (user_id);
CREATE INDEX IF NOT EXISTS idx_or_contract ON public.order_reviews (contract_id);
CREATE INDEX IF NOT EXISTS idx_or_order ON public.order_reviews (order_id);
CREATE INDEX IF NOT EXISTS idx_oatt_order_contract ON public.order_attachments (order_id, contract_id);
CREATE INDEX IF NOT EXISTS idx_eq_status_next ON public.email_queue (status, next_attempt_at);
CREATE INDEX IF NOT EXISTS idx_el_event ON public.email_logs (event_type);
CREATE INDEX IF NOT EXISTS idx_sl_event ON public.sms_logs (event_type);
CREATE INDEX IF NOT EXISTS idx_sis_created ON public.sms_inbox_seen (created_at);
CREATE INDEX IF NOT EXISTS idx_profiles_branding ON public.profiles (branding_id);
ALTER TABLE public.brandings ADD COLUMN IF NOT EXISTS karriere_iframe_url text;
ANALYZE;