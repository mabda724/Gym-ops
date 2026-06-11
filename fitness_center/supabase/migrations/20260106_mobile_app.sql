-- ═══════════════════════════════════════════════════════════════
-- Gym Pro Max - Mobile App Schema (Trainer & Trainee)
-- Migration: 20260106_mobile_app
-- ═══════════════════════════════════════════════════════════════

-- 1) Extend admin_users with mobile role & profile fields
ALTER TABLE admin_users
  ADD COLUMN IF NOT EXISTS mobile_role text DEFAULT 'staff', -- 'trainer' | 'trainee' | 'staff'
  ADD COLUMN IF NOT EXISTS phone text,
  ADD COLUMN IF NOT EXISTS avatar_url text,
  ADD COLUMN IF NOT EXISTS branch text,
  ADD COLUMN IF NOT EXISTS bio text,
  ADD COLUMN IF NOT EXISTS date_of_birth date,
  ADD COLUMN IF NOT EXISTS gender text,
  ADD COLUMN IF NOT EXISTS height_cm numeric,
  ADD COLUMN IF NOT EXISTS weight_kg numeric,
  ADD COLUMN IF NOT EXISTS goal text,
  ADD COLUMN IF NOT EXISTS fcm_token text,
  ADD COLUMN IF NOT EXISTS onboarded boolean DEFAULT false;

CREATE INDEX IF NOT EXISTS idx_admin_users_mobile_role ON admin_users(mobile_role);

-- 2) Trainer profile (extends admin_users when mobile_role='trainer')
CREATE TABLE IF NOT EXISTS trainer_profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  specialization text,
  years_experience int DEFAULT 0,
  hourly_rate numeric DEFAULT 0,
  bio text,
  certifications text, -- JSON array
  available_days text, -- JSON array ['Mon','Tue',...]
  available_hours text, -- JSON {from:'09:00', to:'18:00'}
  rating numeric DEFAULT 0,
  total_sessions int DEFAULT 0,
  active_clients int DEFAULT 0,
  is_accepting_clients boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  UNIQUE(user_id)
);

CREATE INDEX IF NOT EXISTS idx_trainer_profiles_user ON trainer_profiles(user_id);

-- 3) Trainer subscription plans (offered by trainers to trainees)
CREATE TABLE IF NOT EXISTS trainer_plans (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainer_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  name text NOT NULL,
  description text,
  duration_days int NOT NULL DEFAULT 30,
  price numeric NOT NULL DEFAULT 0,
  sessions_per_week int DEFAULT 3,
  features text, -- JSON array
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_trainer_plans_trainer ON trainer_plans(trainer_id);
CREATE INDEX IF NOT EXISTS idx_trainer_plans_active ON trainer_plans(is_active);

-- 4) Trainer subscriptions (active subscription between trainee & trainer)
CREATE TABLE IF NOT EXISTS trainer_subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainee_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  trainer_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  plan_id uuid REFERENCES trainer_plans(id) ON DELETE SET NULL,
  plan_name text,
  started_at timestamp with time zone DEFAULT now(),
  expires_at timestamp with time zone NOT NULL,
  price numeric DEFAULT 0,
  status text DEFAULT 'active', -- 'active' | 'expired' | 'cancelled' | 'paused'
  payment_method text, -- 'cash' | 'card' | 'transfer'
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_subs_trainee ON trainer_subscriptions(trainee_id);
CREATE INDEX IF NOT EXISTS idx_subs_trainer ON trainer_subscriptions(trainer_id);
CREATE INDEX IF NOT EXISTS idx_subs_status ON trainer_subscriptions(status);

-- 5) One-time coach help request (exceptional day request)
CREATE TABLE IF NOT EXISTS coach_help_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainee_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  trainer_id uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  requested_date date NOT NULL,
  requested_time time,
  duration_minutes int DEFAULT 60,
  focus_area text, -- 'chest' | 'legs' | 'cardio' | ...
  notes text,
  status text DEFAULT 'pending', -- 'pending' | 'accepted' | 'rejected' | 'completed' | 'cancelled'
  trainer_response text,
  responded_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_helpreq_trainee ON coach_help_requests(trainee_id);
CREATE INDEX IF NOT EXISTS idx_helpreq_trainer ON coach_help_requests(trainer_id);
CREATE INDEX IF NOT EXISTS idx_helpreq_status ON coach_help_requests(status);
CREATE INDEX IF NOT EXISTS idx_helpreq_date ON coach_help_requests(requested_date);

-- 6) Workout programs (template created by trainer)
CREATE TABLE IF NOT EXISTS workout_programs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainer_id uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  title text NOT NULL,
  description text,
  category text, -- 'strength' | 'cardio' | 'flexibility' | 'mixed'
  difficulty text DEFAULT 'beginner', -- 'beginner' | 'intermediate' | 'advanced'
  duration_weeks int DEFAULT 4,
  cover_image_url text,
  is_template boolean DEFAULT true,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_workout_programs_trainer ON workout_programs(trainer_id);
CREATE INDEX IF NOT EXISTS idx_workout_programs_active ON workout_programs(is_active);

-- 7) Workout days/sessions within a program
CREATE TABLE IF NOT EXISTS workout_days (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id uuid REFERENCES workout_programs(id) ON DELETE CASCADE,
  day_number int NOT NULL,
  day_name text, -- 'Day 1 - Chest & Triceps'
  muscle_group text, -- 'chest' | 'back' | 'legs' | 'shoulders' | 'arms' | 'core' | 'cardio' | 'full_body'
  estimated_minutes int DEFAULT 60,
  notes text,
  sort_order int DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_workout_days_program ON workout_days(program_id);

-- 8) Exercises within a workout day
CREATE TABLE IF NOT EXISTS workout_exercises (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  day_id uuid REFERENCES workout_days(id) ON DELETE CASCADE,
  name text NOT NULL,
  description text,
  sets int DEFAULT 3,
  reps text, -- '10-12' or 'AMRAP'
  rest_seconds int DEFAULT 60,
  weight_kg numeric,
  video_url text,
  image_url text,
  sort_order int DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_workout_exercises_day ON workout_exercises(day_id);

-- 9) Assignment of program to trainee
CREATE TABLE IF NOT EXISTS trainee_programs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainee_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  program_id uuid REFERENCES workout_programs(id) ON DELETE CASCADE,
  assigned_by uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  started_at timestamp with time zone DEFAULT now(),
  current_day int DEFAULT 1,
  is_active boolean DEFAULT true,
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_trainee_programs_trainee ON trainee_programs(trainee_id);
CREATE INDEX IF NOT EXISTS idx_trainee_programs_active ON trainee_programs(is_active);

-- 10) Workout tracking (trainee logs each completed set/exercise)
CREATE TABLE IF NOT EXISTS workout_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainee_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  program_id uuid REFERENCES workout_programs(id) ON DELETE SET NULL,
  day_id uuid REFERENCES workout_days(id) ON DELETE SET NULL,
  exercise_id uuid REFERENCES workout_exercises(id) ON DELETE SET NULL,
  performed_at timestamp with time zone DEFAULT now(),
  sets_completed int DEFAULT 0,
  reps_completed text,
  weight_kg numeric,
  duration_minutes int,
  calories_burned int,
  difficulty_rating int, -- 1..5
  notes text
);

CREATE INDEX IF NOT EXISTS idx_workout_logs_trainee ON workout_logs(trainee_id);
CREATE INDEX IF NOT EXISTS idx_workout_logs_program ON workout_logs(program_id);
CREATE INDEX IF NOT EXISTS idx_workout_logs_date ON workout_logs(performed_at);

-- 11) Nutrition plans (created by trainer or self)
CREATE TABLE IF NOT EXISTS nutrition_plans (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainer_id uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  trainee_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  title text NOT NULL,
  goal text, -- 'weight_loss' | 'muscle_gain' | 'maintenance' | 'endurance'
  daily_calories int,
  protein_g int,
  carbs_g int,
  fats_g int,
  description text,
  start_date date,
  end_date date,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_nutrition_plans_trainee ON nutrition_plans(trainee_id);
CREATE INDEX IF NOT EXISTS idx_nutrition_plans_active ON nutrition_plans(is_active);

-- 12) Meals within a nutrition plan
CREATE TABLE IF NOT EXISTS nutrition_meals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  plan_id uuid REFERENCES nutrition_plans(id) ON DELETE CASCADE,
  day_number int DEFAULT 1,
  meal_type text, -- 'breakfast' | 'lunch' | 'dinner' | 'snack'
  meal_time time,
  name text NOT NULL,
  description text,
  calories int,
  protein_g int,
  carbs_g int,
  fats_g int,
  ingredients text, -- JSON array
  sort_order int DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_nutrition_meals_plan ON nutrition_meals(plan_id);

-- 13) Tips / Advice (from trainer to all or specific trainee)
CREATE TABLE IF NOT EXISTS tips (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainer_id uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  title text NOT NULL,
  body text NOT NULL,
  category text, -- 'motivation' | 'nutrition' | 'technique' | 'recovery' | 'general'
  cover_image_url text,
  target_audience text DEFAULT 'all', -- 'all' | 'trainee:<id>'
  is_published boolean DEFAULT true,
  published_at timestamp with time zone DEFAULT now(),
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_tips_trainer ON tips(trainer_id);
CREATE INDEX IF NOT EXISTS idx_tips_published ON tips(is_published, published_at);

-- 14) Attendance log (check-in / check-out)
CREATE TABLE IF NOT EXISTS attendance_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  branch text,
  check_in timestamp with time zone NOT NULL DEFAULT now(),
  check_out timestamp with time zone,
  method text DEFAULT 'mobile', -- 'mobile' | 'qr' | 'manual'
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_attendance_user ON attendance_log(user_id);
CREATE INDEX IF NOT EXISTS idx_attendance_date ON attendance_log(check_in);

-- 15) Notifications (in-app)
CREATE TABLE IF NOT EXISTS notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  title text NOT NULL,
  body text,
  type text, -- 'session' | 'subscription' | 'tip' | 'help_request' | 'workout' | 'general'
  payload text, -- JSON
  is_read boolean DEFAULT false,
  read_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_unread ON notifications(user_id, is_read);

-- 16) Trainee progress measurements (weight, body metrics over time)
CREATE TABLE IF NOT EXISTS progress_measurements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainee_id uuid REFERENCES admin_users(id) ON DELETE CASCADE,
  measured_at date NOT NULL DEFAULT CURRENT_DATE,
  weight_kg numeric,
  body_fat_pct numeric,
  chest_cm numeric,
  waist_cm numeric,
  hips_cm numeric,
  arms_cm numeric,
  thighs_cm numeric,
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_progress_trainee ON progress_measurements(trainee_id);
CREATE INDEX IF NOT EXISTS idx_progress_date ON progress_measurements(measured_at);

-- ═══════════════════════════════════════════════════════════════
-- Row Level Security (RLS) — basic policies
-- ═══════════════════════════════════════════════════════════════

-- Enable RLS on new tables
ALTER TABLE trainer_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE trainer_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE trainer_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE coach_help_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_programs ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_days ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE trainee_programs ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE nutrition_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE nutrition_meals ENABLE ROW LEVEL SECURITY;
ALTER TABLE tips ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE progress_measurements ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON trainer_profiles;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON trainer_plans;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON trainer_subscriptions;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON coach_help_requests;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON workout_programs;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON workout_days;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON workout_exercises;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON trainee_programs;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON workout_logs;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON nutrition_plans;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON nutrition_meals;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON tips;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON attendance_log;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON notifications;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON progress_measurements;

-- Create permissive policies for authenticated users (will be tightened later)
CREATE POLICY "Allow all access to authenticated users" ON trainer_profiles FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON trainer_plans FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON trainer_subscriptions FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON coach_help_requests FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON workout_programs FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON workout_days FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON workout_exercises FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON trainee_programs FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON workout_logs FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON nutrition_plans FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON nutrition_meals FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON tips FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON attendance_log FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON notifications FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to authenticated users" ON progress_measurements FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- ═══════════════════════════════════════════════════════════════
-- Realtime subscriptions
-- ═══════════════════════════════════════════════════════════════

ALTER PUBLICATION supabase_realtime ADD TABLE trainer_subscriptions;
ALTER PUBLICATION supabase_realtime ADD TABLE coach_help_requests;
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;
ALTER PUBLICATION supabase_realtime ADD TABLE attendance_log;
ALTER PUBLICATION supabase_realtime ADD TABLE tips;

-- ═══════════════════════════════════════════════════════════════
-- Done
-- ═══════════════════════════════════════════════════════════════
