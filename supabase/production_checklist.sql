-- ============================================================================
-- Hayah — Production Readiness Checklist (Supabase SQL Editor)
-- شغّل الأجزاء دي بالترتيب على قاعدة البيانات الحية قبل رفع التطبيق
-- ============================================================================

-- ──────────────────────────────────────────────────────────────────────────
-- 1) تطبيق الـ Migrations المطلوبة (لو مش متطبقة)
--    الملفات موجودة في supabase/migrations/ — نفّذ محتواها هنا:
--      20261203000000_donation_requests_rpc.sql   (send/accept RPCs + need_id + rate limit)
--      20261203000100_delete_own_account.sql      (حذف الحساب)
--      20261203000200_user_photo_url.sql          (photo_url + avatars bucket)
--      20261203000300_search_donors_v2.sql        (photo_url + ORDER/LIMIT 100)
--      20261203000400_app_errors.sql              (جدول تقارير الأعطال)
-- ──────────────────────────────────────────────────────────────────────────

-- ──────────────────────────────────────────────────────────────────────────
-- 2) التحقق من الجداول والسياسات (يجب أن ترجع نتائج منطقية)
-- ──────────────────────────────────────────────────────────────────────────
SELECT tablename, policyname, cmd
FROM pg_policies
WHERE schemaname = 'public'
  AND tablename IN ('users', 'requests', 'notifications', 'app_versions')
ORDER BY tablename, policyname;

-- RLS مفعّل على كل الجداول؟
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN ('users', 'requests', 'notifications', 'app_versions');

-- ──────────────────────────────────────────────────────────────────────────
-- 3) Realtime Publication — لازم يكون مفعّل عشان الطلبات والإشعارات لايف
-- ──────────────────────────────────────────────────────────────────────────
SELECT tablename
FROM pg_publication_tables
WHERE pubname = 'supabase_realtime'
  AND tablename IN ('users', 'requests', 'notifications');

-- لو أي جدول ناقص، نفّذ:
-- ALTER PUBLICATION supabase_realtime ADD TABLE requests;
-- ALTER PUBLICATION supabase_realtime ADD TABLE notifications;
-- ALTER PUBLICATION supabase_realtime ADD TABLE users;

-- ──────────────────────────────────────────────────────────────────────────
-- 4) Indexes مهمة للأداء — نفّذ اللي مش موجود
-- ──────────────────────────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_requests_to_uid_status
    ON requests (to_uid, status);
CREATE INDEX IF NOT EXISTS idx_requests_from_uid_status
    ON requests (from_uid, status);
CREATE INDEX IF NOT EXISTS idx_requests_timestamp
    ON requests (timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_requests_updated_at
    ON requests (updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_user_read
    ON notifications (user_id, is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at
    ON notifications (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_requests_need_id
    ON requests (need_id) WHERE need_id IS NOT NULL;

-- ──────────────────────────────────────────────────────────────────────────
-- 5) بذر جدول app_versions — مطلوب عشان خاصية فحص التحديثات تشتغل
--    عدّل القيم كل ما تعمل release جديد
-- ──────────────────────────────────────────────────────────────────────────
INSERT INTO app_versions
    (version_name, version_code, is_mandatory, min_required_version,
     release_notes, target_platform, is_active)
VALUES
    ('1.0.0', 1, false, 1,
     'الإصدار الأول من التطبيق', 'both', true);

-- عند كل تحديث جديد:
-- UPDATE app_versions SET is_active = false WHERE version_code < 2;
-- INSERT INTO app_versions (version_name, version_code, ...) VALUES ('1.1.0', 2, ...);

-- ──────────────────────────────────────────────────────────────────────────
-- 6) التحقق من الـ RPCs بعد تطبيق الـ migration
-- ──────────────────────────────────────────────────────────────────────────
SELECT proname, prosecdef
FROM pg_proc
WHERE proname IN ('send_donation_request', 'accept_donation_request',
                  'delete_own_account');
-- المتوقع: 3 صفوف و prosecdef = true

-- ──────────────────────────────────────────────────────────────────────────
-- 7) Backup قبل أي تعديل إضافي
-- ──────────────────────────────────────────────────────────────────────────
-- من Supabase Dashboard → Database → Backups
