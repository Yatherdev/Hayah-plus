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
    phone TEXT NOT NULL,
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
    from_phone TEXT NOT NULL,
    from_governorate TEXT NOT NULL,
    from_center TEXT NOT NULL,
    from_village TEXT NOT NULL,
    
    -- Receiver data (denormalized for performance)
    to_name TEXT NOT NULL,
    to_phone TEXT NOT NULL,
    to_governorate TEXT NOT NULL,
    to_center TEXT NOT NULL,
    to_village TEXT NOT NULL,
    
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
CREATE POLICY "Users can view all users" ON users
    FOR SELECT USING (true);

CREATE POLICY "Users can update own profile" ON users
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON users
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Requests table policies
CREATE POLICY "Users can view requests sent to them" ON requests
    FOR SELECT USING (auth.uid() = to_uid);

CREATE POLICY "Users can view requests sent by them" ON requests
    FOR SELECT USING (auth.uid() = from_uid);

CREATE POLICY "Users can create requests" ON requests
    FOR INSERT WITH CHECK (auth.uid() = from_uid);

CREATE POLICY "Users can update requests sent to them" ON requests
    FOR UPDATE USING (auth.uid() = to_uid);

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

-- 6. REAL-TIME SUBSCRIPTIONS
-- ============================================
-- Enable real-time for tables
ALTER PUBLICATION supabase_realtime ADD TABLE users;
ALTER PUBLICATION supabase_realtime ADD TABLE requests;

-- 7. SAMPLE DATA (Optional - for testing)
-- ============================================
-- Uncomment to add sample data for testing

/*
INSERT INTO users (id, email, first_name, second_name, phone, blood_type, governorate, center, village) VALUES
('550e8400-e29b-41d4-a716-446655440001', 'ahmed@example.com', 'أحمد', 'محمد', '01012345678', '+A', 'القاهرة', 'وسط البلد', 'التحرير'),
('550e8400-e29b-41d4-a716-446655440002', 'sara@example.com', 'سارة', 'علي', '01087654321', '-B', 'الإسكندرية', 'سيدي بشر', 'سيدي بشر'),
('550e8400-e29b-41d4-a716-446655440003', 'omar@example.com', 'عمر', 'حسن', '01011223344', '+O', 'الجيزة', 'الدقي', 'الدقي');
*/

-- 8. VERIFICATION QUERIES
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
WHERE tablename IN ('users', 'requests');
