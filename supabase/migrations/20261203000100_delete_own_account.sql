-- ============================================================
-- Migration: delete_own_account RPC
-- Date: 2026-12-03
--
-- Problem: AuthService.deleteAccount() only deleted the public.users
-- row and signed out, leaving an orphaned auth.users account (the
-- email stayed reserved and the user could never fully delete).
-- Clients cannot delete auth.users rows directly — this needs a
-- SECURITY DEFINER function.
--
-- Order matters:
--   1. public.users row first — requests/notifications cascade from it.
--   2. auth.users row — identities/sessions/refresh tokens cascade
--      from it (Supabase-managed FKs).
-- ============================================================

CREATE OR REPLACE FUNCTION public.delete_own_account()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
    v_uid uuid := auth.uid();
BEGIN
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'not_authenticated';
    END IF;

    DELETE FROM public.users WHERE id = v_uid;
    DELETE FROM auth.users  WHERE id = v_uid;
END;
$$;

REVOKE ALL ON FUNCTION public.delete_own_account() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.delete_own_account() TO authenticated;
