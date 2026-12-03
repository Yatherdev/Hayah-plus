-- ============================================================
-- Migration: donation request pipeline (send + accept)
-- Date: 2026-12-03
--
-- Goals:
--  1. Make request sending work under the own-row RLS policy on
--     public.users (the client can no longer SELECT other users).
--  2. Prevent duplicate pending/accepted requests to the same donor,
--     including the check-then-insert race, via an advisory lock.
--  3. Track remaining needed bags per donation "need": every accepted
--     request decrements remaining_bags by one bag on ALL sibling
--     requests that belong to the same need.
--
-- Safe to re-run: CREATE OR REPLACE + IF NOT EXISTS throughout.
-- Requires: tables users, requests (see database_schema.sql).
-- ============================================================

-- 1. Grouping key for one patient "need" (one search session).
--    NULL on legacy rows -> they fall back to natural-key grouping.
ALTER TABLE requests ADD COLUMN IF NOT EXISTS need_id TEXT;

CREATE INDEX IF NOT EXISTS idx_requests_need_id ON requests(need_id)
    WHERE need_id IS NOT NULL;

-- 2. Send a donation request.
--    Returns the new request id.
--    Raises:
--      'not_authenticated'         -> no Supabase session
--      'self_request'              -> sender == receiver
--      'sender_not_found'          -> sender has no users row
--      'donor_not_found'           -> receiver has no users row
--      'duplicate_request'         -> pending/accepted request exists
CREATE OR REPLACE FUNCTION public.send_donation_request(
    p_to_uid        uuid,
    p_blood_type    text,
    p_message       text,
    p_patient_name  text    DEFAULT NULL,
    p_hospital_name text    DEFAULT NULL,
    p_bags_count    int     DEFAULT 1,
    p_need_id       text    DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_from_uid   uuid := auth.uid();
    v_from       users%ROWTYPE;
    v_to         users%ROWTYPE;
    v_need_id    text  := p_need_id;
    v_request_id uuid;
BEGIN
    IF v_from_uid IS NULL THEN
        RAISE EXCEPTION 'not_authenticated';
    END IF;
    IF p_to_uid = v_from_uid THEN
        RAISE EXCEPTION 'self_request';
    END IF;

    -- Serialize concurrent sends between the same pair so the
    -- duplicate check below cannot race with another insert.
    PERFORM pg_advisory_xact_lock(
        hashtextextended(v_from_uid::text || '|' || p_to_uid::text, 0)
    );

    SELECT * INTO v_from FROM public.users WHERE id = v_from_uid;
    IF v_from.id IS NULL THEN
        RAISE EXCEPTION 'sender_not_found';
    END IF;

    SELECT * INTO v_to FROM public.users WHERE id = p_to_uid;
    IF v_to.id IS NULL THEN
        RAISE EXCEPTION 'donor_not_found';
    END IF;

    -- Rate limit: max 30 outgoing requests per hour per sender.
    IF (SELECT count(*) FROM public.requests
        WHERE from_uid = v_from_uid
          AND timestamp > now() - interval '1 hour') >= 30 THEN
        RAISE EXCEPTION 'rate_limited';
    END IF;

    IF EXISTS (
        SELECT 1 FROM public.requests
        WHERE from_uid = v_from_uid
          AND to_uid   = p_to_uid
          AND status   IN ('pending', 'accepted')
    ) THEN
        RAISE EXCEPTION 'duplicate_request';
    END IF;

    -- If p_need_id is the id of an existing request owned by the
    -- caller (the "view donors" flow passes a request id), backfill
    -- that row so it joins the same remaining-bags group.
    IF v_need_id IS NOT NULL THEN
        UPDATE public.requests
        SET need_id = v_need_id
        WHERE id::text = v_need_id
          AND from_uid = v_from_uid
          AND need_id IS NULL;
    END IF;

    INSERT INTO public.requests (
        from_uid, to_uid, blood_type, message, status,
        from_name, from_governorate, from_center, from_village,
        to_name, to_governorate, to_center, to_village,
        patient_name, hospital_name, bags_count, remaining_bags,
        need_id
    ) VALUES (
        v_from_uid,
        p_to_uid,
        COALESCE(NULLIF(p_blood_type, ''), v_to.blood_type),
        COALESCE(p_message, 'طلب تبرع بفصيلة دم ' || v_to.blood_type),
        'pending',
        v_from.first_name || ' ' || v_from.second_name,
        v_from.governorate,
        v_from.center,
        v_from.village,
        v_to.first_name || ' ' || v_to.second_name,
        v_to.governorate,
        v_to.center,
        v_to.village,
        p_patient_name,
        p_hospital_name,
        GREATEST(COALESCE(p_bags_count, 1), 1),
        GREATEST(COALESCE(p_bags_count, 1), 1),
        v_need_id
    )
    RETURNING id INTO v_request_id;

    RETURN v_request_id;
END;
$$;

REVOKE ALL ON FUNCTION public.send_donation_request(uuid, text, text, text, text, int, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.send_donation_request(uuid, text, text, text, text, int, text) TO authenticated;

-- 3. Accept a donation request (called by the donor / to_uid).
--    Sets status='accepted' and decrements remaining_bags by one
--    bag on every request that belongs to the same need.
--    Raises:
--      'not_authenticated'   -> no session
--      'request_not_found'
--      'not_allowed'         -> caller is not the request receiver
--      'request_not_pending' -> already processed
CREATE OR REPLACE FUNCTION public.accept_donation_request(
    p_request_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_uid uuid := auth.uid();
    v_req requests%ROWTYPE;
BEGIN
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'not_authenticated';
    END IF;

    SELECT * INTO v_req FROM public.requests WHERE id = p_request_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'request_not_found';
    END IF;
    IF v_req.to_uid <> v_uid THEN
        RAISE EXCEPTION 'not_allowed';
    END IF;
    IF v_req.status <> 'pending' THEN
        RAISE EXCEPTION 'request_not_pending';
    END IF;

    UPDATE public.requests
    SET status = 'accepted', updated_at = now()
    WHERE id = p_request_id;

    -- Recompute remaining bags for the whole need group.
    -- Group membership:
    --   * rows sharing need_id, when the accepted request has one;
    --   * otherwise (legacy rows) rows with NULL need_id and the same
    --     natural key. canCreateNewRequest() guarantees only one
    --     active need per patient at a time, so this cannot merge
    --     unrelated needs.
    WITH grp AS (
        SELECT r.id, r.bags_count
        FROM public.requests r
        WHERE r.from_uid = v_req.from_uid
          AND r.status IN ('pending', 'accepted')
          AND (
              (v_req.need_id IS NOT NULL AND r.need_id = v_req.need_id)
              OR
              (v_req.need_id IS NULL AND r.need_id IS NULL
               AND r.patient_name  IS NOT DISTINCT FROM v_req.patient_name
               AND r.hospital_name IS NOT DISTINCT FROM v_req.hospital_name
               AND r.blood_type    = v_req.blood_type
               AND r.bags_count    = v_req.bags_count)
          )
    ),
    accepted_count AS (
        SELECT count(*) AS c
        FROM public.requests r
        JOIN grp g ON g.id = r.id
        WHERE r.status = 'accepted'
    )
    UPDATE public.requests r
    SET remaining_bags = GREATEST(g.bags_count - ac.c, 0),
        updated_at = now()
    FROM grp g
    JOIN accepted_count ac ON true
    WHERE r.id = g.id;
END;
$$;

REVOKE ALL ON FUNCTION public.accept_donation_request(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.accept_donation_request(uuid) TO authenticated;

-- 4. Requests-specific updated_at trigger.
--    The shared update_updated_at_column() bumps updated_at on EVERY
--    update. accept_donation_request() rewrites remaining_bags on all
--    sibling rows of a need, which would look like a fresh "accepted"
--    change to the notification sync (it filters on updated_at) and
--    fire duplicate "new donor" notifications. This trigger only bumps
--    updated_at when something the user actually sees changes.
CREATE OR REPLACE FUNCTION public.touch_requests_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.status        IS DISTINCT FROM OLD.status
       OR NEW.message       IS DISTINCT FROM OLD.message
       OR NEW.blood_type    IS DISTINCT FROM OLD.blood_type
       OR NEW.bags_count    IS DISTINCT FROM OLD.bags_count
       OR NEW.patient_name  IS DISTINCT FROM OLD.patient_name
       OR NEW.hospital_name IS DISTINCT FROM OLD.hospital_name
       OR NEW.from_uid      IS DISTINCT FROM OLD.from_uid
       OR NEW.to_uid        IS DISTINCT FROM OLD.to_uid THEN
        NEW.updated_at = now();
    ELSE
        NEW.updated_at = OLD.updated_at;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS update_requests_updated_at ON public.requests;
CREATE TRIGGER update_requests_updated_at
    BEFORE UPDATE ON public.requests
    FOR EACH ROW EXECUTE FUNCTION public.touch_requests_updated_at();
