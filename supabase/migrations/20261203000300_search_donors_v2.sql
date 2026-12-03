-- ============================================================
-- Migration: search_donors v2
-- Date: 2026-12-03
--
--  1. Deterministic ORDER BY + LIMIT 100 inside the function so
--     the DB never ships an unbounded result set (previously the
--     client capped at 100 but PostgREST still returned everything).
--  2. Adds photo_url to the result for donor avatars.
--
-- Requires: users.photo_url (migration 20261203000200).
-- Return type changes -> DROP + CREATE (same params, same grants).
-- ============================================================

DROP FUNCTION IF EXISTS public.search_donors(text, text, text, text, text, uuid);

CREATE FUNCTION public.search_donors(
    p_blood_type text,
    p_governorate text DEFAULT NULL,
    p_center text DEFAULT NULL,
    p_village text DEFAULT NULL,
    p_location_query text DEFAULT NULL,
    p_exclude_id uuid DEFAULT NULL
)
RETURNS TABLE (
    id uuid,
    first_name text,
    second_name text,
    blood_type text,
    governorate text,
    center text,
    village text,
    last_donate text,
    photo_url text
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT
        u.id,
        u.first_name,
        u.second_name,
        u.blood_type,
        u.governorate,
        u.center,
        u.village,
        u.last_donate,
        u.photo_url
    FROM public.users u
    WHERE u.blood_type = p_blood_type
      AND (p_exclude_id IS NULL OR u.id <> p_exclude_id)
      AND (p_governorate IS NULL OR p_governorate = '' OR u.governorate = p_governorate)
      AND (p_center IS NULL OR p_center = '' OR u.center = p_center)
      AND (p_village IS NULL OR p_village = '' OR u.village = p_village)
      AND (
          p_location_query IS NULL
          OR p_location_query = ''
          OR u.governorate ILIKE '%' || p_location_query || '%'
          OR u.center ILIKE '%' || p_location_query || '%'
          OR u.village ILIKE '%' || p_location_query || '%'
      )
    ORDER BY u.created_at DESC
    LIMIT 100;
$$;

REVOKE ALL ON FUNCTION public.search_donors(text, text, text, text, text, uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.search_donors(text, text, text, text, text, uuid) TO authenticated;
