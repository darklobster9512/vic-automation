REVOKE EXECUTE ON FUNCTION public.decrement_spoof_credits(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.decrement_spoof_credits(uuid) TO service_role;
REVOKE EXECUTE ON FUNCTION public.update_first_workday_status(uuid,text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_first_workday_status(uuid,text) TO authenticated, service_role;
REVOKE EXECUTE ON FUNCTION public.is_caller(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_caller(uuid) TO authenticated, service_role;