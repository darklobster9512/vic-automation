ALTER FUNCTION public.email_queue_set_updated_at() SET search_path = public;
DROP EXTENSION pg_net;
CREATE EXTENSION pg_net WITH SCHEMA extensions;