-- ============================================
-- SUPABASE DATABASE SCHEMA FOR HAYAH APP
-- ============================================

-- 1. USERS TABLE (already exists, verify structure)
-- ============================================
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE NOT NULL,
    first_name TEXT NOT NULL,
    second_name TEXT NOT NULL,
    phone TEXT,
    blood_type TEXT NOT NULL CHECK (blood_type IN ('-A', '+A', '-B', '+B', '-AB', '+AB', '-O', '+O')),
    governorate TEXT NOT NULL,
    center TEXT NOT NULL,
    village TEXT NOT NULL,
    last_donate TEXT,
    fcm_token TEXT DEFAULT '',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. REQUESTS TABLE (create if not exists)
-- ============================================
CREATE TABLE IF NOT EXISTS requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    from_uid UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    to_uid UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    blood_type TEXT NOT NULL CHECK (blood_type IN ('-A', '+A', '-B', '+B', '-AB', '+AB', '-O', '+O')),
    message TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected')),
    timestamp TIMESTAMPTZ DEFAULT NOW(),
    
    -- Sender data (denormalized for performance)
    from_name TEXT NOT NULL,
    from_phone TEXT,
    from_governorate TEXT NOT NULL,
    from_center TEXT NOT NULL,
    from_village TEXT NOT NULL,
    
    -- Receiver data (denormalized for performance)
    to_name TEXT NOT NULL,
    to_phone TEXT,
    to_governorate TEXT NOT NULL,
    to_center TEXT NOT NULL,
    to_village TEXT NOT NULL,

    -- Donation details written by the app
    patient_name TEXT,
    hospital_name TEXT,
    bags_count INT NOT NULL DEFAULT 1,
    remaining_bags INT NOT NULL DEFAULT 1,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. INDEXES FOR PERFORMANCE
-- ============================================
CREATE INDEX IF NOT EXISTS idx_users_blood_type ON users(blood_type);
CREATE INDEX IF NOT EXISTS idx_users_governorate ON users(governorate);
CREATE INDEX IF NOT EXISTS idx_users_center ON users(center);
CREATE INDEX IF NOT EXISTS idx_users_village ON users(village);
CREATE INDEX IF NOT EXISTS idx_users_location ON users(governorate, center, village);

CREATE INDEX IF NOT EXISTS idx_requests_from_uid ON requests(from_uid);
CREATE INDEX IF NOT EXISTS idx_requests_to_uid ON requests(to_uid);
CREATE INDEX IF NOT EXISTS idx_requests_status ON requests(status);
CREATE INDEX IF NOT EXISTS idx_requests_timestamp ON requests(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_requests_blood_type ON requests(blood_type);

-- 4. ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================

-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE requests ENABLE ROW LEVEL SECURITY;

-- Users table policies
-- Full row, including email, is visible only to the owner.
CREATE POLICY "Users can view own profile" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON users
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON users
    FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can delete own profile" ON users
    FOR DELETE USING (auth.uid() = id);

-- Requests table policies
CREATE POLICY "Users can view requests sent to them" ON requests
    FOR SELECT USING (auth.uid() = to_uid);

CREATE POLICY "Users can view requests sent by them" ON requests
    FOR SELECT USING (auth.uid() = from_uid);

CREATE POLICY "Users can create requests" ON requests
    FOR INSERT WITH CHECK (auth.uid() = from_uid);

CREATE POLICY "Users can update requests sent to them" ON requests
    FOR UPDATE USING (auth.uid() = to_uid);

CREATE POLICY "Users can delete requests they sent" ON requests
    FOR DELETE USING (auth.uid() = from_uid);

CREATE POLICY "Users can delete requests sent to them" ON requests
    FOR DELETE USING (auth.uid() = to_uid);

-- 5. FUNCTIONS AND TRIGGERS
-- ============================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_requests_updated_at BEFORE UPDATE ON requests
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 6. PUBLIC DONOR SEARCH
-- Returns only the columns the donation cards need. Email and phone stay on users.
-- SECURITY DEFINER so search still works after own-row SELECT on users.
CREATE OR REPLACE FUNCTION public.search_donors(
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
    last_donate text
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
        u.last_donate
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
      );
$$;

REVOKE ALL ON FUNCTION public.search_donors(
    text, text, text, text, text, uuid
) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.search_donors(
    text, text, text, text, text, uuid
) TO authenticated;

-- 7. NOTIFICATIONS
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    type TEXT NOT NULL,
    request_id UUID,
    payload TEXT,
    is_read BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own notifications" ON notifications
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own notifications" ON notifications
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own notifications" ON notifications
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own notifications" ON notifications
    FOR DELETE USING (auth.uid() = user_id);

-- 8. APP VERSIONS
CREATE TABLE IF NOT EXISTS app_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    version_name TEXT,
    version_code INT NOT NULL,
    is_mandatory BOOLEAN NOT NULL DEFAULT false,
    min_required_version INT NOT NULL DEFAULT 0,
    release_notes TEXT,
    developer_notes TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    target_platform TEXT NOT NULL DEFAULT 'both'
);

ALTER TABLE app_versions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can read active app versions" ON app_versions
    FOR SELECT USING (true);

-- 9. REAL-TIME SUBSCRIPTIONS
-- ============================================
-- Enable real-time for tables
ALTER PUBLICATION supabase_realtime ADD TABLE users;
ALTER PUBLICATION supabase_realtime ADD TABLE requests;
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;

-- 10. SAMPLE DATA (Optional - for testing)
-- ============================================
-- Uncomment to add sample data for testing

/*
INSERT INTO users (id, email, first_name, second_name, phone, blood_type, governorate, center, village) VALUES
('550e8400-e29b-41d4-a716-446655440001', 'ahmed@example.com', 'أحمد', 'محمد', '01012345678', '+A', 'القاهرة', 'وسط البلد', 'التحرير'),
('550e8400-e29b-41d4-a716-446655440002', 'sara@example.com', 'سارة', 'علي', '01087654321', '-B', 'الإسكندرية', 'سيدي بشر', 'سيدي بشر'),
('550e8400-e29b-41d4-a716-446655440003', 'omar@example.com', 'عمر', 'حسن', '01011223344', '+O', 'الجيزة', 'الدقي', 'الدقي');
*/

-- 11. VERIFICATION QUERIES
-- ============================================
-- Run these to verify the schema is correct

-- Check users table structure
SELECT column_name, data_type, is_nullable, column_default 
FROM information_schema.columns 
WHERE table_name = 'users' 
ORDER BY ordinal_position;

-- Check requests table structure
SELECT column_name, data_type, is_nullable, column_default 
FROM information_schema.columns 
WHERE table_name = 'requests' 
ORDER BY ordinal_position;

-- Check indexes
SELECT indexname, indexdef 
FROM pg_indexes 
WHERE tablename IN ('users', 'requests');

-- Check RLS policies
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual 
FROM pg_policies 
WHERE tablename IN ('users', 'requests', 'notifications', 'app_versions');

-- 12. LIVE DATABASE MIGRATION
-- Run this block in the Supabase SQL editor. CREATE TABLE above does not
-- add columns to tables that already exist.

ALTER TABLE users ALTER COLUMN phone DROP NOT NULL;
ALTER TABLE requests ALTER COLUMN from_phone DROP NOT NULL;
ALTER TABLE requests ALTER COLUMN to_phone DROP NOT NULL;

ALTER TABLE requests ADD COLUMN IF NOT EXISTS patient_name TEXT;
ALTER TABLE requests ADD COLUMN IF NOT EXISTS hospital_name TEXT;
ALTER TABLE requests ADD COLUMN IF NOT EXISTS bags_count INT NOT NULL DEFAULT 1;
ALTER TABLE requests ADD COLUMN IF NOT EXISTS remaining_bags INT NOT NULL DEFAULT 1;

CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    type TEXT NOT NULL,
    request_id UUID,
    payload TEXT,
    is_read BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS app_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    version_name TEXT,
    version_code INT NOT NULL,
    is_mandatory BOOLEAN NOT NULL DEFAULT false,
    min_required_version INT NOT NULL DEFAULT 0,
    release_notes TEXT,
    developer_notes TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    target_platform TEXT NOT NULL DEFAULT 'both'
);

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_versions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view all users" ON users;
DROP POLICY IF EXISTS "Users can view own profile" ON users;
CREATE POLICY "Users can view own profile" ON users
    FOR SELECT USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can delete own profile" ON users;
CREATE POLICY "Users can delete own profile" ON users
    FOR DELETE USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can delete requests they sent" ON requests;
CREATE POLICY "Users can delete requests they sent" ON requests
    FOR DELETE USING (auth.uid() = from_uid);

DROP POLICY IF EXISTS "Users can delete requests sent to them" ON requests;
CREATE POLICY "Users can delete requests sent to them" ON requests
    FOR DELETE USING (auth.uid() = to_uid);

DROP POLICY IF EXISTS "Users can view own notifications" ON notifications;
CREATE POLICY "Users can view own notifications" ON notifications
    FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own notifications" ON notifications;
CREATE POLICY "Users can insert own notifications" ON notifications
    FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own notifications" ON notifications;
CREATE POLICY "Users can update own notifications" ON notifications
    FOR UPDATE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own notifications" ON notifications;
CREATE POLICY "Users can delete own notifications" ON notifications
    FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Anyone can read active app versions" ON app_versions;
CREATE POLICY "Anyone can read active app versions" ON app_versions
    FOR SELECT USING (true);

CREATE OR REPLACE FUNCTION public.search_donors(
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
    last_donate text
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
        u.last_donate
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
      );
$$;

REVOKE ALL ON FUNCTION public.search_donors(text, text, text, text, text, uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.search_donors(text, text, text, text, text, uuid) TO authenticated;

DO $$
BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE notifications;
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;
