-- ============================================================
-- Migration: profile photos (Supabase Storage)
-- Date: 2026-12-03
--
-- Adds users.photo_url and a public "avatars" storage bucket.
-- Each user can only write inside a folder named after their
-- own uid: avatars/<uid>/<file>.
-- Safe to re-run.
-- ============================================================

ALTER TABLE public.users
    ADD COLUMN IF NOT EXISTS photo_url TEXT;

-- Public bucket: avatars are meant to be visible to other users
-- (donor cards, request cards).
INSERT INTO storage.buckets (id, name, public)
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

-- Read: public bucket already allows public object URLs; no policy needed.

DROP POLICY IF EXISTS "Users upload own avatar" ON storage.objects;
CREATE POLICY "Users upload own avatar"
    ON storage.objects FOR INSERT TO authenticated
    WITH CHECK (
        bucket_id = 'avatars'
        AND (storage.foldername(name))[1] = auth.uid()::text
    );

DROP POLICY IF EXISTS "Users update own avatar" ON storage.objects;
CREATE POLICY "Users update own avatar"
    ON storage.objects FOR UPDATE TO authenticated
    USING (
        bucket_id = 'avatars'
        AND (storage.foldername(name))[1] = auth.uid()::text
    )
    WITH CHECK (
        bucket_id = 'avatars'
        AND (storage.foldername(name))[1] = auth.uid()::text
    );

DROP POLICY IF EXISTS "Users delete own avatar" ON storage.objects;
CREATE POLICY "Users delete own avatar"
    ON storage.objects FOR DELETE TO authenticated
    USING (
        bucket_id = 'avatars'
        AND (storage.foldername(name))[1] = auth.uid()::text
    );
