-- ═══════════════════════════════════════════════════════════════
-- Gym Pro Max - RLS Policies Update for RBAC System
-- Migration: 20260106_rbac_policies
-- ═══════════════════════════════════════════════════════════════

-- This migration updates RLS policies for existing tables to use the new RBAC system

-- ═══════════════════════════════════════════════════════════════
-- 1. admin_users table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "admin_users_select_policy" ON admin_users;
DROP POLICY IF EXISTS "admin_users_insert_policy" ON admin_users;
DROP POLICY IF EXISTS "admin_users_update_policy" ON admin_users;
DROP POLICY IF EXISTS "admin_users_delete_policy" ON admin_users;

-- Select policy
CREATE POLICY "admin_users_select_policy" ON admin_users
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all users
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Admin can see users in their branch
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
      AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
      AND has_permission(auth.uid(), 'users.read')
    )
    OR
    -- Receptionist can see users in their branch
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'receptionist'
      AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
      AND has_permission(auth.uid(), 'users.read')
    )
    OR
    -- Trainer can see themselves and their clients
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
      AND (
        id = auth.uid()
        OR id IN (SELECT trainee_id FROM trainer_subscriptions WHERE trainer_id = auth.uid())
      )
    )
    OR
    -- Client can see themselves
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'client'
      AND id = auth.uid()
    )
  );

-- Insert policy
CREATE POLICY "admin_users_insert_policy" ON admin_users
  FOR INSERT
  TO authenticated
  WITH CHECK (
    has_permission(auth.uid(), 'users.create')
    AND (
      -- Developer and Super Admin can create users for any branch
      (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
      OR
      -- Admin can create users only for their branch
      (
        (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
        AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
      )
    )
  );

-- Update policy
CREATE POLICY "admin_users_update_policy" ON admin_users
  FOR UPDATE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'users.update')
    AND (
      -- Developer and Super Admin can update any user
      (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
      OR
      -- Admin can update users in their branch
      (
        (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
        AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
      )
    )
    -- Users cannot change their own role or can_manage_permissions
    AND (
      id != auth.uid()
      OR NOT (
        NEW.role != OLD.role
        OR NEW.can_manage_permissions != OLD.can_manage_permissions
      )
    )
  );

-- Delete policy
CREATE POLICY "admin_users_delete_policy" ON admin_users
  FOR DELETE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'users.delete')
    AND (
      -- Developer and Super Admin can delete any user
      (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
      OR
      -- Admin can delete users in their branch
      (
        (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
        AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
      )
    )
    -- Users cannot delete themselves
    AND id != auth.uid()
  );

-- ═══════════════════════════════════════════════════════════════
-- 2. branches table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "branches_select_policy" ON branches;
DROP POLICY IF EXISTS "branches_insert_policy" ON branches;
DROP POLICY IF EXISTS "branches_update_policy" ON branches;
DROP POLICY IF EXISTS "branches_delete_policy" ON branches;

-- Select policy
CREATE POLICY "branches_select_policy" ON branches
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all branches
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Others can see only their assigned branch
    id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
  );

-- Insert policy
CREATE POLICY "branches_insert_policy" ON branches
  FOR INSERT
  TO authenticated
  WITH CHECK (
    has_permission(auth.uid(), 'branches.create')
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
  );

-- Update policy
CREATE POLICY "branches_update_policy" ON branches
  FOR UPDATE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'branches.update')
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
  );

-- Delete policy
CREATE POLICY "branches_delete_policy" ON branches
  FOR DELETE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'branches.delete')
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
  );

-- ═══════════════════════════════════════════════════════════════
-- 3. trainer_profiles table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON trainer_profiles;

-- Select policy
CREATE POLICY "trainer_profiles_select_policy" ON trainer_profiles
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Admin can see trainers in their branch
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
      AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
    )
    OR
    -- Receptionist can see trainers in their branch
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'receptionist'
      AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
    )
    OR
    -- Trainer can see their own profile
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
      AND user_id = auth.uid()
    )
  );

-- Insert policy
CREATE POLICY "trainer_profiles_insert_policy" ON trainer_profiles
  FOR INSERT
  TO authenticated
  WITH CHECK (
    has_permission(auth.uid(), 'staff.create')
    AND can_access_branch(auth.uid(), (SELECT branch_id FROM admin_users WHERE id = user_id))
  );

-- Update policy
CREATE POLICY "trainer_profiles_update_policy" ON trainer_profiles
  FOR UPDATE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'staff.update')
    AND can_access_branch(auth.uid(), (SELECT branch_id FROM admin_users WHERE id = user_id))
  );

-- Delete policy
CREATE POLICY "trainer_profiles_delete_policy" ON trainer_profiles
  FOR DELETE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'staff.delete')
    AND can_access_branch(auth.uid(), (SELECT branch_id FROM admin_users WHERE id = user_id))
  );

-- ═══════════════════════════════════════════════════════════════
-- 4. trainer_subscriptions table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON trainer_subscriptions;

-- Select policy
CREATE POLICY "trainer_subscriptions_select_policy" ON trainer_subscriptions
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Admin can see subscriptions in their branch
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
      AND EXISTS (
        SELECT 1 FROM admin_users au
        WHERE au.id = trainer_id AND au.branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
      )
    )
    OR
    -- Trainer can see their subscriptions
    trainer_id = auth.uid()
    OR
    -- Trainee can see their subscriptions
    trainee_id = auth.uid()
  );

-- Insert policy
CREATE POLICY "trainer_subscriptions_insert_policy" ON trainer_subscriptions
  FOR INSERT
  TO authenticated
  WITH CHECK (
    has_permission(auth.uid(), 'subscriptions.create')
    AND (
      -- Trainer can create subscriptions for trainees
      trainer_id = auth.uid()
      OR
      -- Admin can create subscriptions in their branch
      (
        (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
        AND EXISTS (
          SELECT 1 FROM admin_users au
          WHERE au.id = trainer_id AND au.branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
        )
      )
    )
  );

-- Update policy
CREATE POLICY "trainer_subscriptions_update_policy" ON trainer_subscriptions
  FOR UPDATE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'subscriptions.update')
    AND (
      trainer_id = auth.uid()
      OR
      (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    )
  );

-- Delete policy
CREATE POLICY "trainer_subscriptions_delete_policy" ON trainer_subscriptions
  FOR DELETE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'subscriptions.delete')
    AND (
      trainer_id = auth.uid()
      OR
      (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    )
  );

-- ═══════════════════════════════════════════════════════════════
-- 5. workout_programs table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON workout_programs;

-- Select policy
CREATE POLICY "workout_programs_select_policy" ON workout_programs
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Trainer can see their own programs
    trainer_id = auth.uid()
    OR
    -- Trainee can see programs assigned to them
    EXISTS (
      SELECT 1 FROM trainee_programs tp
      WHERE tp.program_id = workout_programs.id
        AND tp.trainee_id = auth.uid()
        AND tp.is_active = true
    )
    OR
    is_template = true -- Everyone can see templates
  );

-- Insert policy
CREATE POLICY "workout_programs_insert_policy" ON workout_programs
  FOR INSERT
  TO authenticated
  WITH CHECK (
    has_permission(auth.uid(), 'schedules.create')
    AND trainer_id = auth.uid()
  );

-- Update policy
CREATE POLICY "workout_programs_update_policy" ON workout_programs
  FOR UPDATE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'schedules.update')
    AND trainer_id = auth.uid()
  );

-- Delete policy
CREATE POLICY "workout_programs_delete_policy" ON workout_programs
  FOR DELETE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'schedules.delete')
    AND trainer_id = auth.uid()
  );

-- ═══════════════════════════════════════════════════════════════
-- 6. attendance_log table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON attendance_log;

-- Select policy
CREATE POLICY "attendance_log_select_policy" ON attendance_log
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Admin can see attendance in their branch
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
      AND branch = (SELECT branch FROM admin_users WHERE id = auth.uid())
      AND has_permission(auth.uid(), 'attendance.view_staff')
    )
    OR
    -- Receptionist can see client attendance in their branch
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'receptionist'
      AND branch = (SELECT branch FROM admin_users WHERE id = auth.uid())
      AND has_permission(auth.uid(), 'attendance.view_clients')
    )
    OR
    -- Trainer can see their clients' attendance
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
      AND user_id IN (SELECT trainee_id FROM trainer_subscriptions WHERE trainer_id = auth.uid())
    )
    OR
    -- Client can see their own attendance
    user_id = auth.uid()
  );

-- Insert policy
CREATE POLICY "attendance_log_insert_policy" ON attendance_log
  FOR INSERT
  TO authenticated
  WITH CHECK (
    has_permission(auth.uid(), 'attendance.checkin')
    AND (
      -- Users can check in themselves
      user_id = auth.uid()
      OR
      -- Receptionist can check in clients in their branch
      (
        (SELECT role FROM admin_users WHERE id = auth.uid()) = 'receptionist'
        AND branch = (SELECT branch FROM admin_users WHERE id = auth.uid())
      )
    )
  );

-- Update policy (for check-out)
CREATE POLICY "attendance_log_update_policy" ON attendance_log
  FOR UPDATE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'attendance.checkout')
    AND (
      -- Users can check out themselves
      user_id = auth.uid()
      OR
      -- Receptionist can check out clients in their branch
      (
        (SELECT role FROM admin_users WHERE id = auth.uid()) = 'receptionist'
        AND branch = (SELECT branch FROM admin_users WHERE id = auth.uid())
      )
    )
  );

-- ═══════════════════════════════════════════════════════════════
-- 7. notifications table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON notifications;

-- Select policy
CREATE POLICY "notifications_select_policy" ON notifications
  FOR SELECT
  TO authenticated
  USING (
    -- Users can see their own notifications
    user_id = auth.uid()
  );

-- Insert policy
CREATE POLICY "notifications_insert_policy" ON notifications
  FOR INSERT
  TO authenticated
  WITH CHECK (
    -- System can insert notifications for any user
    true
  );

-- Update policy (for marking as read)
CREATE POLICY "notifications_update_policy" ON notifications
  FOR UPDATE
  TO authenticated
  USING (
    -- Users can update their own notifications
    user_id = auth.uid()
  );

-- Delete policy
CREATE POLICY "notifications_delete_policy" ON notifications
  FOR DELETE
  TO authenticated
  USING (
    -- Users can delete their own notifications
    user_id = auth.uid()
  );

-- ═══════════════════════════════════════════════════════════════
-- 8. tips table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON tips;

-- Select policy
CREATE POLICY "tips_select_policy" ON tips
  FOR SELECT
  TO authenticated
  USING (
    -- Everyone can see published tips
    is_published = true
    OR
    -- Trainer can see their own tips (even unpublished)
    (
      trainer_id = auth.uid()
      AND (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
    )
    OR
    -- Developer and Super Admin can see all
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
  );

-- Insert policy
CREATE POLICY "tips_insert_policy" ON tips
  FOR INSERT
  TO authenticated
  WITH CHECK (
    -- Trainers can create tips
    trainer_id = auth.uid()
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
  );

-- Update policy
CREATE POLICY "tips_update_policy" ON tips
  FOR UPDATE
  TO authenticated
  USING (
    -- Trainers can update their own tips
    trainer_id = auth.uid()
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
  );

-- Delete policy
CREATE POLICY "tips_delete_policy" ON tips
  FOR DELETE
  TO authenticated
  USING (
    -- Trainers can delete their own tips
    trainer_id = auth.uid()
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
  );

-- ═══════════════════════════════════════════════════════════════
-- 9. nutrition_plans and nutrition_meals table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON nutrition_plans;
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON nutrition_meals;

-- Nutrition plans select policy
CREATE POLICY "nutrition_plans_select_policy" ON nutrition_plans
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Trainer can see plans they created or assigned to their trainees
    trainer_id = auth.uid()
    OR trainee_id = auth.uid()
    OR
    -- Trainee can see their own plans
    trainee_id = auth.uid()
  );

-- Nutrition plans insert policy
CREATE POLICY "nutrition_plans_insert_policy" ON nutrition_plans
  FOR INSERT
  TO authenticated
  WITH CHECK (
    -- Trainers can create plans for trainees
    (
      trainer_id = auth.uid()
      AND (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
    )
    OR
    -- Trainees can create their own plans
    (
      trainee_id = auth.uid()
      AND (SELECT role FROM admin_users WHERE id = auth.uid()) = 'client'
    )
  );

-- Nutrition plans update policy
CREATE POLICY "nutrition_plans_update_policy" ON nutrition_plans
  FOR UPDATE
  TO authenticated
  USING (
    -- Trainers can update plans they created
    trainer_id = auth.uid()
    OR
    -- Trainees can update their own plans
    trainee_id = auth.uid()
  );

-- Nutrition plans delete policy
CREATE POLICY "nutrition_plans_delete_policy" ON nutrition_plans
  FOR DELETE
  TO authenticated
  USING (
    -- Trainers can delete plans they created
    trainer_id = auth.uid()
    OR
    -- Trainees can delete their own plans
    trainee_id = auth.uid()
  );

-- Nutrition meals select policy
CREATE POLICY "nutrition_meals_select_policy" ON nutrition_meals
  FOR SELECT
  TO authenticated
  USING (
    -- Users can see meals for plans they have access to
    EXISTS (
      SELECT 1 FROM nutrition_plans np
      WHERE np.id = nutrition_meals.plan_id
        AND (
          np.trainer_id = auth.uid()
          OR np.trainee_id = auth.uid()
          OR (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
        )
    )
  );

-- Nutrition meals insert/update/delete policies
CREATE POLICY "nutrition_meals_modify_policy" ON nutrition_meals
  FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM nutrition_plans np
      WHERE np.id = nutrition_meals.plan_id
        AND (
          np.trainer_id = auth.uid()
          OR np.trainee_id = auth.uid()
        )
    )
  );

-- ═══════════════════════════════════════════════════════════════
-- 10. progress_measurements table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON progress_measurements;

-- Select policy
CREATE POLICY "progress_measurements_select_policy" ON progress_measurements
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Trainer can see their trainees' progress
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
      AND trainee_id IN (SELECT trainee_id FROM trainer_subscriptions WHERE trainer_id = auth.uid())
    )
    OR
    -- Trainee can see their own progress
    trainee_id = auth.uid()
  );

-- Insert policy
CREATE POLICY "progress_measurements_insert_policy" ON progress_measurements
  FOR INSERT
  TO authenticated
  WITH CHECK (
    -- Trainees can add their own measurements
    trainee_id = auth.uid()
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) = 'client'
  );

-- Update policy
CREATE POLICY "progress_measurements_update_policy" ON progress_measurements
  FOR UPDATE
  TO authenticated
  USING (
    -- Trainees can update their own measurements
    trainee_id = auth.uid()
  );

-- Delete policy
CREATE POLICY "progress_measurements_delete_policy" ON progress_measurements
  FOR DELETE
  TO authenticated
  USING (
    -- Trainees can delete their own measurements
    trainee_id = auth.uid()
  );

-- ═══════════════════════════════════════════════════════════════
-- 11. coach_help_requests table policies
-- ═══════════════════════════════════════════════════════════════

-- Drop existing policies
DROP POLICY IF EXISTS "Allow all access to authenticated users" ON coach_help_requests;

-- Select policy
CREATE POLICY "coach_help_requests_select_policy" ON coach_help_requests
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Trainee can see their own requests
    trainee_id = auth.uid()
    OR
    -- Trainer can see requests directed to them
    trainer_id = auth.uid()
  );

-- Insert policy
CREATE POLICY "coach_help_requests_insert_policy" ON coach_help_requests
  FOR INSERT
  TO authenticated
  WITH CHECK (
    -- Trainees can create help requests
    trainee_id = auth.uid()
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) = 'client'
  );

-- Update policy
CREATE POLICY "coach_help_requests_update_policy" ON coach_help_requests
  FOR UPDATE
  TO authenticated
  USING (
    -- Trainers can update requests directed to them
    trainer_id = auth.uid()
    AND (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
  );

-- Delete policy
CREATE POLICY "coach_help_requests_delete_policy" ON coach_help_requests
  FOR DELETE
  TO authenticated
  USING (
    -- Trainees can delete their own requests
    trainee_id = auth.uid()
    OR
    -- Trainers can delete requests directed to them
    trainer_id = auth.uid()
  );

-- ═══════════════════════════════════════════════════════════════
-- Done
-- ═══════════════════════════════════════════════════════════════
