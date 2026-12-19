CREATE OR REPLACE FUNCTION public.restore_sms_templates(_rows jsonb, _overwrite boolean DEFAULT false)
RETURNS jsonb LANGUAGE plpgsql SECURITY INVOKER SET search_path = public AS $$
DECLARE v_received integer; v_affected integer; v_existing integer; v_unique integer;
BEGIN
 IF jsonb_typeof(_rows) IS DISTINCT FROM 'array' THEN RAISE EXCEPTION 'Vorlagen müssen eine Liste sein'; END IF;
 v_received := jsonb_array_length(_rows);
 IF v_received > 500 THEN RAISE EXCEPTION 'Maximal 500 Vorlagen pro Aufruf'; END IF;
 IF EXISTS(SELECT 1 FROM jsonb_array_elements(_rows) r WHERE jsonb_typeof(r) IS DISTINCT FROM 'object' OR NULLIF(r->>'event_type','') IS NULL OR r->>'message' IS NULL OR r->>'label' IS NULL OR r->>'id' IS NULL) THEN RAISE EXCEPTION 'Ungültige SMS-Vorlage'; END IF;
 LOCK TABLE public.sms_templates IN SHARE ROW EXCLUSIVE MODE;
 SELECT count(DISTINCT r->>'event_type') INTO v_unique FROM jsonb_array_elements(_rows) r;
 SELECT count(*) INTO v_existing FROM public.sms_templates s WHERE s.event_type IN (SELECT r->>'event_type' FROM jsonb_array_elements(_rows) r);
 IF _overwrite THEN
 INSERT INTO public.sms_templates(id,event_type,label,message,updated_at)
 SELECT (r->>'id')::uuid,r->>'event_type',r->>'label',r->>'message',COALESCE((r->>'updated_at')::timestamptz,now())
 FROM (SELECT DISTINCT ON (r->>'event_type') r FROM jsonb_array_elements(_rows) WITH ORDINALITY AS x(r,ord) ORDER BY r->>'event_type',ord DESC) src
 ON CONFLICT(event_type) DO UPDATE SET label=EXCLUDED.label,message=EXCLUDED.message,updated_at=EXCLUDED.updated_at;
 ELSE
 INSERT INTO public.sms_templates(id,event_type,label,message,updated_at)
 SELECT (r->>'id')::uuid,r->>'event_type',r->>'label',r->>'message',COALESCE((r->>'updated_at')::timestamptz,now())
 FROM (SELECT DISTINCT ON (r->>'event_type') r FROM jsonb_array_elements(_rows) WITH ORDINALITY AS x(r,ord) ORDER BY r->>'event_type',ord) src
 ON CONFLICT DO NOTHING;
 END IF;
 GET DIAGNOSTICS v_affected=ROW_COUNT;
 RETURN jsonb_build_object('received',v_received,'inserted',CASE WHEN _overwrite THEN v_affected-v_existing ELSE v_affected END,'updated',CASE WHEN _overwrite THEN v_existing ELSE 0 END,'skipped',v_received-v_affected);
END;
$$;
REVOKE ALL ON FUNCTION public.restore_sms_templates(jsonb,boolean) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.restore_sms_templates(jsonb,boolean) TO service_role;