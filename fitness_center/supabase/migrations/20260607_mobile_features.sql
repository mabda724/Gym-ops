-- Mobile Features Migration
-- Tables for trainer sessions, tips, reviews, workout logs, workout plans, and licenses

-- Trainer Sessions Table
CREATE TABLE IF NOT EXISTS trainer_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trainee_id UUID REFERENCES members(id) ON DELETE CASCADE,
    trainer_id UUID REFERENCES coaches(id) ON DELETE CASCADE,
    session_date DATE NOT NULL,
    session_time TIME NOT NULL,
    status VARCHAR(20) DEFAULT 'confirmed' CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled')),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Workout Logs Table
CREATE TABLE IF NOT EXISTS workout_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    activity_type VARCHAR(50) NOT NULL,
    activity_name VARCHAR(255) NOT NULL,
    duration INT NOT NULL,
    notes TEXT,
    log_date DATE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Workout Plans Table
CREATE TABLE IF NOT EXISTS workout_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trainer_id UUID REFERENCES coaches(id) ON DELETE CASCADE,
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(50),
    difficulty VARCHAR(20),
    duration_weeks INT,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'archived')),
    start_date DATE,
    end_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tips Table
CREATE TABLE IF NOT EXISTS tips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trainer_id UUID REFERENCES coaches(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    category VARCHAR(50),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'archived')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Trainer Reviews Table
CREATE TABLE IF NOT EXISTS trainer_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trainer_id UUID REFERENCES coaches(id) ON DELETE CASCADE,
    member_id UUID REFERENCES members(id) ON DELETE CASCADE,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Licenses Table
CREATE TABLE IF NOT EXISTS licenses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    serial_key VARCHAR(100) UNIQUE NOT NULL,
    branch_id UUID REFERENCES gym_branches(id) ON DELETE SET NULL,
    machine_id VARCHAR(255),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'expired', 'revoked')),
    activated_at TIMESTAMP WITH TIME ZONE,
    expires_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for better performance
CREATE INDEX IF NOT EXISTS idx_trainer_sessions_trainee ON trainer_sessions(trainee_id);
CREATE INDEX IF NOT EXISTS idx_trainer_sessions_trainer ON trainer_sessions(trainer_id);
CREATE INDEX IF NOT EXISTS idx_trainer_sessions_date ON trainer_sessions(session_date);
CREATE INDEX IF NOT EXISTS idx_workout_logs_member ON workout_logs(member_id);
CREATE INDEX IF NOT EXISTS idx_workout_logs_date ON workout_logs(log_date);
CREATE INDEX IF NOT EXISTS idx_workout_plans_trainer ON workout_plans(trainer_id);
CREATE INDEX IF NOT EXISTS idx_workout_plans_member ON workout_plans(member_id);
CREATE INDEX IF NOT EXISTS idx_tips_trainer ON tips(trainer_id);
CREATE INDEX IF NOT EXISTS idx_trainer_reviews_trainer ON trainer_reviews(trainer_id);
CREATE INDEX IF NOT EXISTS idx_trainer_reviews_member ON trainer_reviews(member_id);
CREATE INDEX IF NOT EXISTS idx_licenses_serial ON licenses(serial_key);
CREATE INDEX IF NOT EXISTS idx_licenses_branch ON licenses(branch_id);

-- RLS Policies
ALTER TABLE trainer_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE tips ENABLE ROW LEVEL SECURITY;
ALTER TABLE trainer_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE licenses ENABLE ROW LEVEL SECURITY;

-- Trainer Sessions RLS
CREATE POLICY "Trainers can view their sessions" ON trainer_sessions
    FOR SELECT USING (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainer' AND id = trainer_id));
CREATE POLICY "Trainees can view their sessions" ON trainer_sessions
    FOR SELECT USING (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainee' AND id = trainee_id));
CREATE POLICY "Trainers can create sessions" ON trainer_sessions
    FOR INSERT WITH CHECK (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainer' AND id = trainer_id));

-- Workout Logs RLS
CREATE POLICY "Members can view their logs" ON workout_logs
    FOR SELECT USING (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainee' AND id = member_id));
CREATE POLICY "Members can create logs" ON workout_logs
    FOR INSERT WITH CHECK (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainee' AND id = member_id));

-- Workout Plans RLS
CREATE POLICY "Trainers can view their plans" ON workout_plans
    FOR SELECT USING (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainer' AND id = trainer_id));
CREATE POLICY "Members can view their plans" ON workout_plans
    FOR SELECT USING (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainee' AND id = member_id));
CREATE POLICY "Trainers can create plans" ON workout_plans
    FOR INSERT WITH CHECK (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainer' AND id = trainer_id));

-- Tips RLS
CREATE POLICY "Everyone can view active tips" ON tips
    FOR SELECT USING (status = 'active');
CREATE POLICY "Trainers can create tips" ON tips
    FOR INSERT WITH CHECK (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainer' AND id = trainer_id));

-- Trainer Reviews RLS
CREATE POLICY "Trainers can view their reviews" ON trainer_reviews
    FOR SELECT USING (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainer' AND id = trainer_id));
CREATE POLICY "Members can view their reviews" ON trainer_reviews
    FOR SELECT USING (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainee' AND id = member_id));
CREATE POLICY "Members can create reviews" ON trainer_reviews
    FOR INSERT WITH CHECK (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'trainee' AND id = member_id));

-- Licenses RLS
CREATE POLICY "Developers can manage licenses" ON licenses
    FOR ALL USING (auth.uid() IN (SELECT id FROM admin_users WHERE mobile_role = 'developer'));
