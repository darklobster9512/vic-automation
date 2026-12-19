REVOKE ALL ON FUNCTION public.unassign_order(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.unassign_order(uuid, uuid) TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.resolved_interview_slots_for_branding(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.resolved_interview_slots_for_branding(uuid) TO authenticated, service_role;
COMMENT ON FUNCTION public.book_interview_public(uuid, date, time without time zone) IS 'Public by design: sessionless applicant interview booking with internal application and availability validation.';
COMMENT ON FUNCTION public.booked_slots_for_branding(uuid) IS 'Public by design: returns only occupied date/time pairs for public first-workday booking.';
COMMENT ON FUNCTION public.interview_booked_slots_for_branding(uuid) IS 'Public by design: returns only occupied interview date/time/slot tuples for public booking.';