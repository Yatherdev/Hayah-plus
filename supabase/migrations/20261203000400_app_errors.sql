-- ============================================================
-- Migration: app_errors — self-hosted crash/error reporting
-- Date: 2026-12-03
--
-- The app inserts error rows here from runZonedGuarded /
-- FlutterError.onError. Anyone may INSERT (errors can happen
-- before login); nobody can SELECT via the anon/auth keys —
-- only the service role (Dashboard / SQL editor) reads them.
-- Safe to re-run.
-- ============================================================

CREATE TABLE IF NOT EXISTS public.app_errors (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    message     TEXT NOT NULL,
    stack       TEXT,
    platform    TEXT,
    app_version TEXT,
    user_id     UUID,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.app_errors ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can report errors" ON public.app_errors;
CREATE POLICY "Anyone can report errors"
    ON public.app_errors FOR INSERT
    WITH CHECK (true);

-- No SELECT/UPDATE/DELETE policies -> only service_role can read.

CREATE INDEX IF NOT EXISTS idx_app_errors_created_at
    ON public.app_errors (created_at DESC);
