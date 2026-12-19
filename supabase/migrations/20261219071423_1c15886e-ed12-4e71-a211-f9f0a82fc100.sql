CREATE OR REPLACE FUNCTION public.update_own_contract_details(
  _phone text,
  _street text,
  _zip_code text,
  _city text,
  _iban text,
  _bic text,
  _bank_name text
) RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_id uuid;
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Nicht angemeldet';
  END IF;
  SELECT id INTO v_id
  FROM public.employment_contracts
  WHERE user_id = auth.uid()
  ORDER BY created_at DESC
  LIMIT 1;
  IF v_id IS NULL THEN
    RAISE EXCEPTION 'Kein Vertrag gefunden';
  END IF;
  UPDATE public.employment_contracts
  SET phone = NULLIF(trim(_phone), ''),
      street = NULLIF(trim(_street), ''),
      zip_code = NULLIF(trim(_zip_code), ''),
      city = NULLIF(trim(_city), ''),
      iban = NULLIF(upper(replace(coalesce(_iban,''), ' ', '')), ''),
      bic = NULLIF(upper(trim(coalesce(_bic,''))), ''),
      bank_name = NULLIF(trim(coalesce(_bank_name,'')), '')
  WHERE id = v_id;
END;
$$;
REVOKE ALL ON FUNCTION public.update_own_contract_details(text,text,text,text,text,text,text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_own_contract_details(text,text,text,text,text,text,text) TO authenticated;
CREATE OR REPLACE FUNCTION public.fw_calendar_branding_ids(_branding_id uuid)
RETURNS SETOF uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT unnest(
    CASE
      WHEN _branding_id IN (
        '086e5c75-5ae6-439d-8ff4-a3b63bdaed3c'::uuid,
        '7acd3258-1288-4778-930c-35d60f4f46ec'::uuid,
        'd1d0efc1-884c-43f9-af0a-82bb5899882d'::uuid,
        'f8cc2f90-9b89-41d6-ba41-94597773285b'::uuid,
        '2de5a23d-72e1-48bc-bc0f-9e8c11f3181c'::uuid,
        'c8b88da1-4d0e-468d-ac60-9206aae888ac'::uuid
      )
        THEN ARRAY[
          '086e5c75-5ae6-439d-8ff4-a3b63bdaed3c'::uuid,
          '7acd3258-1288-4778-930c-35d60f4f46ec'::uuid,
          'd1d0efc1-884c-43f9-af0a-82bb5899882d'::uuid,
          'f8cc2f90-9b89-41d6-ba41-94597773285b'::uuid,
          '2de5a23d-72e1-48bc-bc0f-9e8c11f3181c'::uuid,
          'c8b88da1-4d0e-468d-ac60-9206aae888ac'::uuid
        ]
      ELSE ARRAY[_branding_id]
    END
  );
$$;
CREATE OR REPLACE FUNCTION public.sync_profile_branding_from_contract()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  _branding uuid;
BEGIN
  IF NEW.user_id IS NULL THEN
    RETURN NEW;
  END IF;
  _branding := NEW.branding_id;
  IF _branding IS NULL AND NEW.application_id IS NOT NULL THEN
    SELECT a.branding_id INTO _branding FROM public.applications a WHERE a.id = NEW.application_id;
  END IF;
  IF _branding IS NOT NULL THEN
    UPDATE public.profiles
       SET branding_id = _branding
     WHERE id = NEW.user_id
       AND branding_id IS DISTINCT FROM _branding
       AND branding_id IS NULL;
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS sync_profile_branding_from_contract_trg ON public.employment_contracts;
CREATE TRIGGER sync_profile_branding_from_contract_trg
AFTER INSERT OR UPDATE OF branding_id, user_id, application_id ON public.employment_contracts
FOR EACH ROW
EXECUTE FUNCTION public.sync_profile_branding_from_contract();
CREATE SEQUENCE IF NOT EXISTS public.support_ticket_number_seq START 1;
CREATE TABLE public.support_tickets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_number text NOT NULL UNIQUE,
  contract_id uuid REFERENCES public.employment_contracts(id) ON DELETE SET NULL,
  user_id uuid NOT NULL,
  branding_id uuid REFERENCES public.brandings(id) ON DELETE SET NULL,
  subject text NOT NULL,
  category text NOT NULL DEFAULT 'sonstiges',
  priority text NOT NULL DEFAULT 'normal',
  status text NOT NULL DEFAULT 'offen',
  assigned_to uuid,
  last_message_at timestamptz NOT NULL DEFAULT now(),
  unread_for_admin boolean NOT NULL DEFAULT true,
  unread_for_user boolean NOT NULL DEFAULT false,
  closed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.support_ticket_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_id uuid NOT NULL REFERENCES public.support_tickets(id) ON DELETE CASCADE,
  sender_role text NOT NULL,
  created_by uuid,
  content text NOT NULL DEFAULT '',
  attachment_url text,
  is_internal boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_support_tickets_user ON public.support_tickets(user_id);
CREATE INDEX idx_support_tickets_branding ON public.support_tickets(branding_id);
CREATE INDEX idx_support_tickets_status ON public.support_tickets(status);
CREATE INDEX idx_support_tickets_last_msg ON public.support_tickets(last_message_at DESC);
CREATE INDEX idx_support_ticket_messages_ticket ON public.support_ticket_messages(ticket_id, created_at);
GRANT SELECT, INSERT, UPDATE ON public.support_tickets TO authenticated;
GRANT ALL ON public.support_tickets TO service_role;
GRANT SELECT, INSERT ON public.support_ticket_messages TO authenticated;
GRANT ALL ON public.support_ticket_messages TO service_role;
GRANT USAGE ON SEQUENCE public.support_ticket_number_seq TO authenticated, service_role;
ALTER TABLE public.support_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.support_ticket_messages ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own tickets" ON public.support_tickets
FOR SELECT TO authenticated USING (user_id = auth.uid());
CREATE POLICY "Users can create own tickets" ON public.support_tickets
FOR INSERT TO authenticated WITH CHECK (user_id = auth.uid());
CREATE POLICY "Users can update own tickets" ON public.support_tickets
FOR UPDATE TO authenticated USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
CREATE POLICY "Admins can view all tickets" ON public.support_tickets
FOR SELECT TO authenticated USING (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins can update all tickets" ON public.support_tickets
FOR UPDATE TO authenticated USING (public.has_role(auth.uid(), 'admin')) WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins can insert tickets" ON public.support_tickets
FOR INSERT TO authenticated WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Kunden can view branding tickets" ON public.support_tickets
FOR SELECT TO authenticated USING (
  public.is_kunde(auth.uid()) AND branding_id IN (SELECT public.user_branding_ids(auth.uid()))
);
CREATE POLICY "Kunden can update branding tickets" ON public.support_tickets
FOR UPDATE TO authenticated USING (
  public.is_kunde(auth.uid()) AND branding_id IN (SELECT public.user_branding_ids(auth.uid()))
) WITH CHECK (
  public.is_kunde(auth.uid()) AND branding_id IN (SELECT public.user_branding_ids(auth.uid()))
);
CREATE POLICY "Users can view own ticket messages" ON public.support_ticket_messages
FOR SELECT TO authenticated USING (
  is_internal = false
  AND ticket_id IN (SELECT id FROM public.support_tickets WHERE user_id = auth.uid())
);
CREATE POLICY "Users can write own ticket messages" ON public.support_ticket_messages
FOR INSERT TO authenticated WITH CHECK (
  sender_role = 'user'
  AND is_internal = false
  AND created_by = auth.uid()
  AND ticket_id IN (SELECT id FROM public.support_tickets WHERE user_id = auth.uid())
);
CREATE POLICY "Admins can view all ticket messages" ON public.support_ticket_messages
FOR SELECT TO authenticated USING (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins can write ticket messages" ON public.support_ticket_messages
FOR INSERT TO authenticated WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Kunden can view branding ticket messages" ON public.support_ticket_messages
FOR SELECT TO authenticated USING (
  public.is_kunde(auth.uid())
  AND ticket_id IN (
    SELECT id FROM public.support_tickets
    WHERE branding_id IN (SELECT public.user_branding_ids(auth.uid()))
  )
);
CREATE POLICY "Kunden can write branding ticket messages" ON public.support_ticket_messages
FOR INSERT TO authenticated WITH CHECK (
  public.is_kunde(auth.uid())
  AND ticket_id IN (
    SELECT id FROM public.support_tickets
    WHERE branding_id IN (SELECT public.user_branding_ids(auth.uid()))
  )
);
CREATE OR REPLACE FUNCTION public.support_ticket_before_insert()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_contract record;
BEGIN
  IF NEW.ticket_number IS NULL OR NEW.ticket_number = '' THEN
    NEW.ticket_number := 'TCK-' || lpad(nextval('public.support_ticket_number_seq')::text, 5, '0');
  END IF;
  IF NEW.contract_id IS NULL OR NEW.branding_id IS NULL THEN
    SELECT ec.id, ec.branding_id INTO v_contract
    FROM public.employment_contracts ec
    WHERE ec.user_id = NEW.user_id
    ORDER BY ec.created_at DESC
    LIMIT 1;
    IF FOUND THEN
      NEW.contract_id := COALESCE(NEW.contract_id, v_contract.id);
      NEW.branding_id := COALESCE(NEW.branding_id, v_contract.branding_id);
    END IF;
  END IF;
  IF NEW.branding_id IS NULL THEN
    SELECT p.branding_id INTO NEW.branding_id FROM public.profiles p WHERE p.id = NEW.user_id;
  END IF;
  RETURN NEW;
END;
$$;
CREATE TRIGGER trg_support_ticket_before_insert
BEFORE INSERT ON public.support_tickets
FOR EACH ROW EXECUTE FUNCTION public.support_ticket_before_insert();
CREATE TRIGGER trg_support_tickets_updated_at
BEFORE UPDATE ON public.support_tickets
FOR EACH ROW EXECUTE FUNCTION public.email_queue_set_updated_at();
CREATE OR REPLACE FUNCTION public.support_ticket_message_after_insert()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.is_internal THEN
    RETURN NEW;
  END IF;
  IF NEW.sender_role = 'user' THEN
    UPDATE public.support_tickets
    SET last_message_at = NEW.created_at,
        unread_for_admin = true,
        status = CASE WHEN status IN ('geschlossen','geloest') THEN 'offen'
                      WHEN status = 'wartet_auf_mitarbeiter' THEN 'in_bearbeitung'
                      ELSE status END,
        closed_at = CASE WHEN status IN ('geschlossen','geloest') THEN NULL ELSE closed_at END
    WHERE id = NEW.ticket_id;
  ELSE
    UPDATE public.support_tickets
    SET last_message_at = NEW.created_at,
        unread_for_user = true,
        unread_for_admin = false,
        status = CASE WHEN status = 'offen' THEN 'wartet_auf_mitarbeiter' ELSE status END
    WHERE id = NEW.ticket_id;
  END IF;
  RETURN NEW;
END;
$$;
CREATE TRIGGER trg_support_ticket_message_after_insert
AFTER INSERT ON public.support_ticket_messages
FOR EACH ROW EXECUTE FUNCTION public.support_ticket_message_after_insert();
ALTER TABLE public.support_tickets REPLICA IDENTITY FULL;
ALTER TABLE public.support_ticket_messages REPLICA IDENTITY FULL;
ALTER PUBLICATION supabase_realtime ADD TABLE public.support_tickets;
ALTER PUBLICATION supabase_realtime ADD TABLE public.support_ticket_messages;
CREATE POLICY "Ticket attachments upload by authenticated"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'chat-attachments' AND (storage.foldername(name))[1] = 'tickets');
CREATE POLICY "Ticket attachments read by authenticated"
ON storage.objects FOR SELECT TO authenticated
USING (bucket_id = 'chat-attachments' AND (storage.foldername(name))[1] = 'tickets');
CREATE OR REPLACE FUNCTION public.support_ticket_before_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_contract record;
  v_candidate text;
  v_tries int := 0;
BEGIN
  IF NEW.ticket_number IS NULL OR NEW.ticket_number = '' THEN
    LOOP
      v_tries := v_tries + 1;
      v_candidate := 'TICKET-' || (10000 + floor(random() * 90000)::int)::text;
      EXIT WHEN NOT EXISTS (
        SELECT 1 FROM public.support_tickets st WHERE st.ticket_number = v_candidate
      );
      IF v_tries > 50 THEN
        v_candidate := 'TICKET-' || (10000 + floor(random() * 90000)::int)::text || '-' || substr(md5(random()::text), 1, 4);
        EXIT;
      END IF;
    END LOOP;
    NEW.ticket_number := v_candidate;
  END IF;
  IF NEW.contract_id IS NULL OR NEW.branding_id IS NULL THEN
    SELECT ec.id, ec.branding_id INTO v_contract
    FROM public.employment_contracts ec
    WHERE ec.user_id = NEW.user_id
    ORDER BY ec.created_at DESC
    LIMIT 1;
    IF FOUND THEN
      NEW.contract_id := COALESCE(NEW.contract_id, v_contract.id);
      NEW.branding_id := COALESCE(NEW.branding_id, v_contract.branding_id);
    END IF;
  END IF;
  IF NEW.branding_id IS NULL THEN
    SELECT p.branding_id INTO NEW.branding_id FROM public.profiles p WHERE p.id = NEW.user_id;
  END IF;
  RETURN NEW;
END;
$function$;
DROP SEQUENCE IF EXISTS public.support_ticket_number_seq;
CREATE TABLE public.order_review_drafts (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  order_id uuid NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  contract_id uuid NOT NULL REFERENCES public.employment_contracts(id) ON DELETE CASCADE,
  answers jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  UNIQUE (order_id, contract_id)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.order_review_drafts TO authenticated;
GRANT ALL ON public.order_review_drafts TO service_role;
ALTER TABLE public.order_review_drafts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users and admins can select review drafts"
ON public.order_review_drafts FOR SELECT TO authenticated
USING (
  has_role(auth.uid(), 'admin'::app_role)
  OR contract_id IN (SELECT ec.id FROM public.employment_contracts ec WHERE ec.user_id = auth.uid())
);
CREATE POLICY "Users can insert own review drafts"
ON public.order_review_drafts FOR INSERT TO authenticated
WITH CHECK (
  has_role(auth.uid(), 'admin'::app_role)
  OR contract_id IN (SELECT ec.id FROM public.employment_contracts ec WHERE ec.user_id = auth.uid())
);
CREATE POLICY "Users can update own review drafts"
ON public.order_review_drafts FOR UPDATE TO authenticated
USING (
  has_role(auth.uid(), 'admin'::app_role)
  OR contract_id IN (SELECT ec.id FROM public.employment_contracts ec WHERE ec.user_id = auth.uid())
)
WITH CHECK (
  has_role(auth.uid(), 'admin'::app_role)
  OR contract_id IN (SELECT ec.id FROM public.employment_contracts ec WHERE ec.user_id = auth.uid())
);
CREATE POLICY "Users can delete own review drafts"
ON public.order_review_drafts FOR DELETE TO authenticated
USING (
  has_role(auth.uid(), 'admin'::app_role)
  OR contract_id IN (SELECT ec.id FROM public.employment_contracts ec WHERE ec.user_id = auth.uid())
);
CREATE OR REPLACE FUNCTION public.order_review_drafts_set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;
CREATE TRIGGER order_review_drafts_updated_at
BEFORE UPDATE ON public.order_review_drafts
FOR EACH ROW EXECUTE FUNCTION public.order_review_drafts_set_updated_at();
CREATE OR REPLACE FUNCTION public.fw_appointment_no_double_booking()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_branding_id uuid;
BEGIN
  IF TG_OP = 'UPDATE'
     AND NEW.appointment_date = OLD.appointment_date
     AND NEW.appointment_time = OLD.appointment_time
     AND NEW.contract_id IS NOT DISTINCT FROM OLD.contract_id
     AND NEW.application_id IS NOT DISTINCT FROM OLD.application_id THEN
    RETURN NEW;
  END IF;
  IF lower(coalesce(NEW.status, '')) IN ('abgesagt', 'storniert', 'cancelled') THEN
    RETURN NEW;
  END IF;
  SELECT ec.branding_id INTO v_branding_id
  FROM employment_contracts ec
  WHERE ec.id = NEW.contract_id;
  IF v_branding_id IS NULL THEN
    SELECT a.branding_id INTO v_branding_id
    FROM applications a
    WHERE a.id = NEW.application_id;
  END IF;
  IF v_branding_id IS NULL THEN
    RETURN NEW;
  END IF;
  PERFORM 1
  FROM first_workday_appointments fa
  LEFT JOIN employment_contracts ec ON ec.id = fa.contract_id
  LEFT JOIN applications a ON a.id = fa.application_id
  WHERE fa.id IS DISTINCT FROM NEW.id
    AND fa.appointment_date = NEW.appointment_date
    AND fa.appointment_time = NEW.appointment_time
    AND lower(coalesce(fa.status, '')) NOT IN ('abgesagt', 'storniert', 'cancelled')
    AND COALESCE(ec.branding_id, a.branding_id) IN (
      SELECT fw_calendar_branding_ids(v_branding_id)
    )
  FOR UPDATE OF fa;
  IF FOUND THEN
    RAISE EXCEPTION 'Dieser Termin ist bereits vergeben'
      USING ERRCODE = 'P0101';
  END IF;
  IF EXISTS (
    SELECT 1 FROM first_workday_blocked_slots b
    WHERE b.blocked_date = NEW.appointment_date
      AND b.blocked_time = NEW.appointment_time
      AND b.branding_id IN (SELECT fw_calendar_branding_ids(v_branding_id))
  ) THEN
    RAISE EXCEPTION 'Dieser Termin ist blockiert'
      USING ERRCODE = 'P0102';
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS trg_fw_appointment_no_double_booking ON public.first_workday_appointments;
CREATE TRIGGER trg_fw_appointment_no_double_booking
BEFORE INSERT OR UPDATE ON public.first_workday_appointments
FOR EACH ROW EXECUTE FUNCTION public.fw_appointment_no_double_booking();
ALTER TABLE public.chat_messages REPLICA IDENTITY FULL;
ALTER TABLE public.employment_contracts REPLICA IDENTITY FULL;
ALTER PUBLICATION supabase_realtime ADD TABLE public.employment_contracts;
ALTER PUBLICATION supabase_realtime ADD TABLE public.ident_sessions;
REVOKE EXECUTE ON FUNCTION public.sync_profile_branding_from_contract() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.support_ticket_before_insert() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.support_ticket_message_after_insert() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.fw_appointment_no_double_booking() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.sync_profile_branding_from_contract() TO service_role;
GRANT EXECUTE ON FUNCTION public.support_ticket_before_insert() TO service_role;
GRANT EXECUTE ON FUNCTION public.support_ticket_message_after_insert() TO service_role;
GRANT EXECUTE ON FUNCTION public.fw_appointment_no_double_booking() TO service_role;