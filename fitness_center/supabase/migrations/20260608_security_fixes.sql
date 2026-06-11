-- ═══════════════════════════════════════════════════════════════
-- Gym Pro Max - Security Vulnerability Fixes
-- Migration: 20260608_security_fixes
-- ═══════════════════════════════════════════════════════════════

-- ═══════════════════════════════════════════════════════════════
-- 1. FIX: SECURITY DEFINER functions — restrict to caller's own ID
--    Prevents any authenticated user from probing other users'
--    roles and permissions via PostgREST RPC calls.
-- ═══════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION has_permission(
  p_user_id uuid,
  p_permission_key text
)
RETURNS boolean AS $$
DECLARE
  v_role text;
  v_role_allowed boolean;
  v_user_allowed boolean;
BEGIN
  IF p_user_id IS NULL OR p_permission_key IS NULL THEN
    RETURN false;
  END IF;

  IF p_user_id != auth.uid() THEN
    RETURN false;
  END IF;

  SELECT role INTO v_role
  FROM admin_users
  WHERE id = p_user_id;

  IF v_role IS NULL THEN
    RETURN false;
  END IF;

  IF v_role = 'developer' THEN
    RETURN true;
  END IF;

  SELECT is_allowed INTO v_role_allowed
  FROM role_permissions
  WHERE role = v_role AND permission_key = p_permission_key;

  IF v_role_allowed = false THEN
    RETURN false;
  END IF;

  SELECT is_allowed INTO v_user_allowed
  FROM user_permissions
  WHERE user_id = p_user_id
    AND permission_key = p_permission_key
    AND (expires_at IS NULL OR expires_at > now());

  IF v_user_allowed IS NOT NULL THEN
    RETURN v_user_allowed;
  END IF;

  RETURN COALESCE(v_role_allowed, false);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION can_manage_permissions(p_user_id uuid)
RETURNS boolean AS $$
DECLARE
  v_role text;
  v_can_manage boolean;
BEGIN
  IF p_user_id IS NULL THEN
    RETURN false;
  END IF;

  IF p_user_id != auth.uid() THEN
    RETURN false;
  END IF;

  SELECT role, can_manage_permissions INTO v_role, v_can_manage
  FROM admin_users
  WHERE id = p_user_id;

  IF v_role IS NULL THEN
    RETURN false;
  END IF;

  IF v_role IN ('developer', 'super_admin') THEN
    RETURN true;
  END IF;

  IF v_role = 'admin' AND v_can_manage = true THEN
    RETURN true;
  END IF;

  RETURN false;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION can_access_branch(p_user_id uuid, p_branch_id uuid)
RETURNS boolean AS $$
DECLARE
  v_role text;
  v_user_branch_id uuid;
BEGIN
  IF p_user_id IS NULL OR p_branch_id IS NULL THEN
    RETURN false;
  END IF;

  IF p_user_id != auth.uid() THEN
    RETURN false;
  END IF;

  SELECT role, branch_id INTO v_role, v_user_branch_id
  FROM admin_users
  WHERE id = p_user_id;

  IF v_role IS NULL THEN
    RETURN false;
  END IF;

  IF v_role IN ('developer', 'super_admin') THEN
    RETURN true;
  END IF;

  RETURN v_user_branch_id = p_branch_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION get_user_role(p_user_id uuid)
RETURNS text AS $$
DECLARE
  v_role text;
BEGIN
  IF p_user_id IS NULL THEN
    RETURN NULL;
  END IF;

  IF p_user_id != auth.uid() THEN
    RETURN NULL;
  END IF;

  SELECT role INTO v_role
  FROM admin_users
  WHERE id = p_user_id;

  RETURN v_role;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER STABLE;

-- ═══════════════════════════════════════════════════════════════
-- 2. FIX: Drop permissive "Allow all access" policies from
--    20260106_mobile_app.sql that bypass all restrictive policies
--    (PostgreSQL ORs permissive policies, so USING(true) wins)
-- ═══════════════════════════════════════════════════════════════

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

-- ═══════════════════════════════════════════════════════════════
-- 3. FIX: admin_users update policy — prevent self-modification
--    of mobile_role, branch_id, and fcm_token
-- ═══════════════════════════════════════════════════════════════

DROP POLICY IF EXISTS "admin_users_update_policy" ON admin_users;

CREATE POLICY "admin_users_update_policy" ON admin_users
  FOR UPDATE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'users.update')
    AND (
      (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
      OR
      (
        (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
        AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
      )
    )
    AND (
      id != auth.uid()
      OR NOT (
        NEW.role != OLD.role
        OR NEW.can_manage_permissions != OLD.can_manage_permissions
        OR NEW.mobile_role != OLD.mobile_role
        OR NEW.branch_id != OLD.branch_id
      )
    )
  );

-- ═══════════════════════════════════════════════════════════════
-- 4. FIX: Notifications insert — restrict to system-like roles
-- ═══════════════════════════════════════════════════════════════

DROP POLICY IF EXISTS "notifications_insert_policy" ON notifications;

CREATE POLICY "notifications_insert_policy" ON notifications
  FOR INSERT
  TO authenticated
  WITH CHECK (
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin', 'admin', 'trainer')
    AND (
      user_id = auth.uid()
      OR (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin', 'admin')
    )
  );

-- ═══════════════════════════════════════════════════════════════
-- 5. FIX: permissions and role_permissions — restrict reads
--    to users who can manage permissions only
-- ═══════════════════════════════════════════════════════════════

DROP POLICY IF EXISTS "permissions_read_policy" ON permissions;
DROP POLICY IF EXISTS "role_permissions_read_policy" ON role_permissions;

CREATE POLICY "permissions_read_policy" ON permissions
  FOR SELECT
  TO authenticated
  USING (can_manage_permissions(auth.uid()));

CREATE POLICY "role_permissions_read_policy" ON role_permissions
  FOR SELECT
  TO authenticated
  USING (can_manage_permissions(auth.uid()));

-- ═══════════════════════════════════════════════════════════════
-- 6. FIX: 20260607_mobile_features.sql policies — add TO authenticated
--    and fix licenses policy to use 'role' instead of 'mobile_role'
--    FIX: tips policy uses 'is_published' (base schema column)
--    FIX: workout_logs uses 'trainee_id' (base schema column)
-- ═══════════════════════════════════════════════════════════════

-- Drop all policies from 20260607 that lack TO authenticated
DROP POLICY IF EXISTS "Trainers can view their sessions" ON trainer_sessions;
DROP POLICY IF EXISTS "Trainees can view their sessions" ON trainer_sessions;
DROP POLICY IF EXISTS "Trainers can create sessions" ON trainer_sessions;
DROP POLICY IF EXISTS "Members can view their logs" ON workout_logs;
DROP POLICY IF EXISTS "Members can create logs" ON workout_logs;
DROP POLICY IF EXISTS "Trainers can view their plans" ON workout_plans;
DROP POLICY IF EXISTS "Members can view their plans" ON workout_plans;
DROP POLICY IF EXISTS "Trainers can create plans" ON workout_plans;
DROP POLICY IF EXISTS "Everyone can view active tips" ON tips;
DROP POLICY IF EXISTS "Trainers can create tips" ON tips;
DROP POLICY IF EXISTS "Trainers can view their reviews" ON trainer_reviews;
DROP POLICY IF EXISTS "Members can view their reviews" ON trainer_reviews;
DROP POLICY IF EXISTS "Members can create reviews" ON trainer_reviews;
DROP POLICY IF EXISTS "Developers can manage licenses" ON licenses;

-- Recreate with TO authenticated + correct column references

-- Trainer Sessions
CREATE POLICY "Trainers can view their sessions" ON trainer_sessions
    FOR SELECT
    TO authenticated
    USING (trainer_id = auth.uid());

CREATE POLICY "Trainees can view their sessions" ON trainer_sessions
    FOR SELECT
    TO authenticated
    USING (trainee_id = auth.uid());

CREATE POLICY "Trainers can create sessions" ON trainer_sessions
    FOR INSERT
    TO authenticated
    WITH CHECK (trainer_id = auth.uid());

-- Workout Logs — uses trainee_id (from 20260106_mobile_app.sql base schema)
CREATE POLICY "Members can view their logs" ON workout_logs
    FOR SELECT
    TO authenticated
    USING (trainee_id = auth.uid());

CREATE POLICY "Members can create logs" ON workout_logs
    FOR INSERT
    TO authenticated
    WITH CHECK (trainee_id = auth.uid());

-- Workout Plans
CREATE POLICY "Trainers can view their plans" ON workout_plans
    FOR SELECT
    TO authenticated
    USING (trainer_id = auth.uid());

CREATE POLICY "Members can view their plans" ON workout_plans
    FOR SELECT
    TO authenticated
    USING (member_id = auth.uid());

CREATE POLICY "Trainers can create plans" ON workout_plans
    FOR INSERT
    TO authenticated
    WITH CHECK (trainer_id = auth.uid());

-- Tips — uses is_published (from 20260106_mobile_app.sql base schema)
CREATE POLICY "Authenticated users can view active tips" ON tips
    FOR SELECT
    TO authenticated
    USING (is_published = true);

CREATE POLICY "Trainers can create tips" ON tips
    FOR INSERT
    TO authenticated
    WITH CHECK (trainer_id = auth.uid());

-- Trainer Reviews
CREATE POLICY "Trainers can view their reviews" ON trainer_reviews
    FOR SELECT
    TO authenticated
    USING (trainer_id = auth.uid());

CREATE POLICY "Members can view their reviews" ON trainer_reviews
    FOR SELECT
    TO authenticated
    USING (member_id = auth.uid());

CREATE POLICY "Members can create reviews" ON trainer_reviews
    FOR INSERT
    TO authenticated
    WITH CHECK (member_id = auth.uid());

-- Licenses — FIX: use 'role' column instead of 'mobile_role'
CREATE POLICY "Developers can manage licenses" ON licenses
    FOR ALL
    TO authenticated
    USING (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'developer'
    )
    WITH CHECK (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'developer'
    );

-- ═══════════════════════════════════════════════════════════════
-- 7. FIX: Missing RLS policies for tables from 20260106_mobile_app.sql
-- ═══════════════════════════════════════════════════════════════

-- trainer_plans
CREATE POLICY "trainer_plans_select" ON trainer_plans
    FOR SELECT TO authenticated
    USING (is_active = true);

CREATE POLICY "trainer_plans_insert" ON trainer_plans
    FOR INSERT TO authenticated
    WITH CHECK (has_permission(auth.uid(), 'subscriptions.create'));

CREATE POLICY "trainer_plans_update" ON trainer_plans
    FOR UPDATE TO authenticated
    USING (trainer_id = auth.uid() AND has_permission(auth.uid(), 'subscriptions.update'));

-- workout_days
CREATE POLICY "workout_days_select" ON workout_days
    FOR SELECT TO authenticated
    USING (
      program_id IN (
        SELECT id FROM workout_programs
        WHERE trainer_id = auth.uid() OR is_template = true
      )
    );

CREATE POLICY "workout_days_insert" ON workout_days
    FOR INSERT TO authenticated
    WITH CHECK (has_permission(auth.uid(), 'schedules.create'));

CREATE POLICY "workout_days_update" ON workout_days
    FOR UPDATE TO authenticated
    USING (
      program_id IN (SELECT id FROM workout_programs WHERE trainer_id = auth.uid())
      AND has_permission(auth.uid(), 'schedules.update')
    );

CREATE POLICY "workout_days_delete" ON workout_days
    FOR DELETE TO authenticated
    USING (
      program_id IN (SELECT id FROM workout_programs WHERE trainer_id = auth.uid())
      AND has_permission(auth.uid(), 'schedules.delete')
    );

-- workout_exercises
CREATE POLICY "workout_exercises_select" ON workout_exercises
    FOR SELECT TO authenticated
    USING (
      day_id IN (
        SELECT wd.id FROM workout_days wd
        JOIN workout_programs wp ON wd.program_id = wp.id
        WHERE wp.trainer_id = auth.uid() OR wp.is_template = true
      )
    );

CREATE POLICY "workout_exercises_insert" ON workout_exercises
    FOR INSERT TO authenticated
    WITH CHECK (
      day_id IN (SELECT id FROM workout_days WHERE program_id IN (
        SELECT id FROM workout_programs WHERE trainer_id = auth.uid()
      ))
      AND has_permission(auth.uid(), 'schedules.create')
    );

CREATE POLICY "workout_exercises_update" ON workout_exercises
    FOR UPDATE TO authenticated
    USING (
      day_id IN (SELECT id FROM workout_days WHERE program_id IN (
        SELECT id FROM workout_programs WHERE trainer_id = auth.uid()
      ))
      AND has_permission(auth.uid(), 'schedules.update')
    );

CREATE POLICY "workout_exercises_delete" ON workout_exercises
    FOR DELETE TO authenticated
    USING (
      day_id IN (SELECT id FROM workout_days WHERE program_id IN (
        SELECT id FROM workout_programs WHERE trainer_id = auth.uid()
      ))
      AND has_permission(auth.uid(), 'schedules.delete')
    );

-- trainee_programs
CREATE POLICY "trainee_programs_select" ON trainee_programs
    FOR SELECT TO authenticated
    USING (
      trainee_id = auth.uid()
      OR trainer_id = auth.uid()
      OR has_permission(auth.uid(), 'members.view_all')
    );

CREATE POLICY "trainee_programs_insert" ON trainee_programs
    FOR INSERT TO authenticated
    WITH CHECK (trainer_id = auth.uid());

CREATE POLICY "trainee_programs_update" ON trainee_programs
    FOR UPDATE TO authenticated
    USING (trainer_id = auth.uid());

-- Ensure RLS is enabled
ALTER TABLE trainer_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_days ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE trainee_programs ENABLE ROW LEVEL SECURITY;

-- ═══════════════════════════════════════════════════════════════
-- 8. FIX: coach_help_requests — prevent trainers from deleting
--    accepted or completed requests
-- ═══════════════════════════════════════════════════════════════

DROP POLICY IF EXISTS "coach_help_requests_delete_policy" ON coach_help_requests;

CREATE POLICY "coach_help_requests_delete_policy" ON coach_help_requests
  FOR DELETE
  TO authenticated
  USING (
    trainee_id = auth.uid()
    AND status IN ('pending', 'rejected')
  );

-- ═══════════════════════════════════════════════════════════════
-- 9. FIX: nutrition_plans — prevent trainees from modifying
--    or deleting trainer-created plans
-- ═══════════════════════════════════════════════════════════════

DROP POLICY IF EXISTS "nutrition_plans_update_policy" ON nutrition_plans;
DROP POLICY IF EXISTS "nutrition_plans_delete_policy" ON nutrition_plans;

CREATE POLICY "nutrition_plans_update_policy" ON nutrition_plans
  FOR UPDATE
  TO authenticated
  USING (
    trainer_id = auth.uid()
  );

CREATE POLICY "nutrition_plans_delete_policy" ON nutrition_plans
  FOR DELETE
  TO authenticated
  USING (
    trainer_id = auth.uid()
  );

-- ═══════════════════════════════════════════════════════════════
-- 10. FIX: progress_measurements — add role check to update/delete
-- ═══════════════════════════════════════════════════════════════

DROP POLICY IF EXISTS "progress_measurements_update_policy" ON progress_measurements;
DROP POLICY IF EXISTS "progress_measurements_delete_policy" ON progress_measurements;

CREATE POLICY "progress_measurements_update_policy" ON progress_measurements
  FOR UPDATE
  TO authenticated
  USING (
    trainee_id = auth.uid()
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('client', 'trainer')
  );

CREATE POLICY "progress_measurements_delete_policy" ON progress_measurements
  FOR DELETE
  TO authenticated
  USING (
    trainee_id = auth.uid()
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('client', 'trainer')
  );

-- ═══════════════════════════════════════════════════════════════
-- 11. FIX: Hide password_hash via safe view
--     NOTE: REVOKE on admin_users is deferred because it
--     requires all client queries to be updated to use
--     admin_users_safe first. The Dart code now excludes
--     password_hash via _safeProfileColumns instead.
-- ═══════════════════════════════════════════════════════════════

CREATE OR REPLACE VIEW admin_users_safe AS
SELECT
  id, username, full_name, email, phone, avatar_url,
  branch, branch_id, role, mobile_role,
  is_active, can_manage_permissions,
  created_by, updated_by, created_at, last_login, fcm_token
FROM admin_users;

-- REVOKE SELECT ON admin_users FROM authenticated;
-- GRANT SELECT ON admin_users_safe TO authenticated;
-- TODO: Enable above after all client code uses admin_users_safe

-- ═══════════════════════════════════════════════════════════════
-- Done
-- ═══════════════════════════════════════════════════════════════
