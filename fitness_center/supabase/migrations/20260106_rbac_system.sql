-- ═══════════════════════════════════════════════════════════════
-- Gym Pro Max - RBAC System (Role-Based Access Control)
-- Migration: 20260106_rbac_system
-- ═══════════════════════════════════════════════════════════════

-- 1) Update admin_users table with role hierarchy and permissions system
ALTER TABLE admin_users
  ADD COLUMN IF NOT EXISTS role text NOT NULL DEFAULT 'receptionist'
    CHECK (role IN ('developer', 'super_admin', 'admin', 'receptionist', 'trainer', 'client')),
  
  ADD COLUMN IF NOT EXISTS branch_id uuid REFERENCES branches(id) ON DELETE SET NULL,
  -- NULL for developer/super_admin, UUID for admin/receptionist/trainer/client
  
  ADD COLUMN IF NOT EXISTS can_manage_permissions boolean DEFAULT false,
  -- Admin can manage permissions only if granted by Super Admin
  
  ADD COLUMN IF NOT EXISTS created_by uuid REFERENCES admin_users(id),
  ADD COLUMN IF NOT EXISTS updated_by uuid REFERENCES admin_users(id);

CREATE INDEX IF NOT EXISTS idx_admin_users_role ON admin_users(role);
CREATE INDEX IF NOT EXISTS idx_admin_users_branch ON admin_users(branch_id);

-- 2) Create permissions table (available permissions)
CREATE TABLE IF NOT EXISTS permissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  permission_key text NOT NULL UNIQUE,
  permission_name text NOT NULL,
  description text,
  category text,
  created_at timestamp with time zone DEFAULT now()
);

-- 3) Create role_permissions table (default permissions for each role)
CREATE TABLE IF NOT EXISTS role_permissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  role text NOT NULL CHECK (role IN ('developer', 'super_admin', 'admin', 'receptionist', 'trainer', 'client')),
  permission_key text NOT NULL REFERENCES permissions(permission_key) ON DELETE CASCADE,
  is_allowed boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  UNIQUE(role, permission_key)
);

CREATE INDEX IF NOT EXISTS idx_role_permissions_role ON role_permissions(role);

-- 4) Create user_permissions table (custom permissions for each user)
CREATE TABLE IF NOT EXISTS user_permissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES admin_users(id) ON DELETE CASCADE,
  permission_key text NOT NULL REFERENCES permissions(permission_key) ON DELETE CASCADE,
  is_allowed boolean NOT NULL DEFAULT true,
  granted_by uuid REFERENCES admin_users(id),
  granted_at timestamp with time zone DEFAULT now(),
  expires_at timestamp with time zone,
  UNIQUE(user_id, permission_key)
);

CREATE INDEX IF NOT EXISTS idx_user_permissions_user ON user_permissions(user_id);
CREATE INDEX IF NOT EXISTS idx_user_permissions_permission ON user_permissions(permission_key);

-- 5) Insert all permissions
INSERT INTO permissions (permission_key, permission_name, description, category) VALUES
-- User Management
('users.create', 'Create Users', 'Create new users', 'users'),
('users.read', 'Read Users', 'View user information', 'users'),
('users.update', 'Update Users', 'Update user information', 'users'),
('users.delete', 'Delete Users', 'Delete users', 'users'),
('users.manage_roles', 'Manage Roles', 'Assign and change user roles', 'users'),
('users.manage_permissions', 'Manage Permissions', 'Grant and revoke custom permissions', 'users'),

-- Branch Management
('branches.create', 'Create Branches', 'Create new branches', 'branches'),
('branches.read', 'Read Branches', 'View branch information', 'branches'),
('branches.update', 'Update Branches', 'Update branch information', 'branches'),
('branches.delete', 'Delete Branches', 'Delete branches', 'branches'),

-- Member Management
('members.create', 'Create Members', 'Create new members', 'members'),
('members.read', 'Read Members', 'View member information', 'members'),
('members.update', 'Update Members', 'Update member information', 'members'),
('members.delete', 'Delete Members', 'Delete members', 'members'),
('members.view_all', 'View All Members', 'View all members across branches', 'members'),

-- Subscription Management
('subscriptions.create', 'Create Subscriptions', 'Create new subscriptions', 'subscriptions'),
('subscriptions.read', 'Read Subscriptions', 'View subscription information', 'subscriptions'),
('subscriptions.update', 'Update Subscriptions', 'Update subscription information', 'subscriptions'),
('subscriptions.delete', 'Delete Subscriptions', 'Delete subscriptions', 'subscriptions'),
('subscriptions.manage_offers', 'Manage Offers', 'Create and manage subscription offers', 'subscriptions'),
('subscriptions.manage_discounts', 'Manage Discounts', 'Create and manage discounts', 'subscriptions'),

-- Staff Management
('staff.create', 'Create Staff', 'Create new staff members', 'staff'),
('staff.read', 'Read Staff', 'View staff information', 'staff'),
('staff.update', 'Update Staff', 'Update staff information', 'staff'),
('staff.delete', 'Delete Staff', 'Delete staff members', 'staff'),
('staff.view_salary', 'View Salary', 'View staff salary information', 'staff'),
('staff.manage_salary', 'Manage Salary', 'Manage staff salary', 'staff'),

-- Product Management
('products.create', 'Create Products', 'Create new products', 'products'),
('products.read', 'Read Products', 'View product information', 'products'),
('products.update', 'Update Products', 'Update product information', 'products'),
('products.delete', 'Delete Products', 'Delete products', 'products'),
('products.manage_images', 'Manage Product Images', 'Upload and manage product images', 'products'),

-- Schedule Management
('schedules.create', 'Create Schedules', 'Create new schedules', 'schedules'),
('schedules.read', 'Read Schedules', 'View schedule information', 'schedules'),
('schedules.update', 'Update Schedules', 'Update schedule information', 'schedules'),
('schedules.delete', 'Delete Schedules', 'Delete schedules', 'schedules'),
('schedules.view_all', 'View All Schedules', 'View all schedules across branches', 'schedules'),

-- Attendance Management
('attendance.checkin', 'Check In', 'Perform check-in', 'attendance'),
('attendance.checkout', 'Check Out', 'Perform check-out', 'attendance'),
('attendance.view_clients', 'View Client Attendance', 'View client attendance records', 'attendance'),
('attendance.view_staff', 'View Staff Attendance', 'View staff attendance records', 'attendance'),
('attendance.manage_all', 'Manage All Attendance', 'Manage all attendance records', 'attendance'),

-- POS Management
('pos.sell', 'Sell Products', 'Process sales at POS', 'pos'),
('pos.view_sales', 'View Sales', 'View sales records', 'pos'),
('pos.manage_products', 'Manage POS Products', 'Manage products in POS', 'pos'),

-- Analytics
('analytics.view', 'View Analytics', 'View analytics data', 'analytics'),
('analytics.view_all_branches', 'View All Branches Analytics', 'View analytics for all branches', 'analytics'),
('analytics.export', 'Export Analytics', 'Export analytics data', 'analytics'),

-- License Management
('licenses.create', 'Create Licenses', 'Create new licenses', 'licenses'),
('licenses.read', 'Read Licenses', 'View license information', 'licenses'),
('licenses.update', 'Update Licenses', 'Update license information', 'licenses'),
('licenses.delete', 'Delete Licenses', 'Delete licenses', 'licenses'),
('licenses.manage_all', 'Manage All Licenses', 'Manage all licenses', 'licenses'),

-- System
('system.logs', 'View System Logs', 'View system logs', 'system'),
('system.settings', 'Manage System Settings', 'Manage system settings', 'system'),
('system.support', 'Customer Support', 'Access customer support tools', 'system')
ON CONFLICT (permission_key) DO NOTHING;

-- 6) Insert default role permissions

-- Developer: All permissions
INSERT INTO role_permissions (role, permission_key, is_allowed)
SELECT 'developer', permission_key, true
FROM permissions
ON CONFLICT (role, permission_key) DO NOTHING;

-- Super Admin: All permissions except system.logs, system.settings, system.support
INSERT INTO role_permissions (role, permission_key, is_allowed)
SELECT 'super_admin', permission_key, true
FROM permissions
WHERE permission_key NOT IN ('system.logs', 'system.settings', 'system.support')
ON CONFLICT (role, permission_key) DO NOTHING;

-- Admin: Branch-specific permissions
INSERT INTO role_permissions (role, permission_key, is_allowed)
SELECT 'admin', permission_key, true
FROM permissions
WHERE permission_key IN (
  'users.create', 'users.read', 'users.update', 'users.delete',
  'branches.read',
  'members.create', 'members.read', 'members.update', 'members.delete',
  'subscriptions.create', 'subscriptions.read', 'subscriptions.update', 'subscriptions.delete',
  'subscriptions.manage_offers', 'subscriptions.manage_discounts',
  'staff.create', 'staff.read', 'staff.update', 'staff.delete',
  'staff.view_salary', 'staff.manage_salary',
  'products.create', 'products.read', 'products.update', 'products.delete',
  'products.manage_images',
  'schedules.create', 'schedules.read', 'schedules.update', 'schedules.delete',
  'attendance.checkin', 'attendance.checkout', 'attendance.view_clients', 'attendance.view_staff',
  'attendance.manage_all',
  'pos.sell', 'pos.view_sales', 'pos.manage_products',
  'analytics.view', 'analytics.export'
)
ON CONFLICT (role, permission_key) DO NOTHING;

-- Receptionist: Limited permissions
INSERT INTO role_permissions (role, permission_key, is_allowed)
SELECT 'receptionist', permission_key, true
FROM permissions
WHERE permission_key IN (
  'users.read',
  'branches.read',
  'members.read',
  'subscriptions.read',
  'staff.read',
  'products.read',
  'schedules.read',
  'attendance.checkin', 'attendance.checkout', 'attendance.view_clients',
  'pos.sell', 'pos.view_sales',
  'analytics.view'
)
ON CONFLICT (role, permission_key) DO NOTHING;

-- Trainer: Limited permissions
INSERT INTO role_permissions (role, permission_key, is_allowed)
SELECT 'trainer', permission_key, true
FROM permissions
WHERE permission_key IN (
  'users.read',
  'branches.read',
  'members.read',
  'subscriptions.read',
  'schedules.read',
  'attendance.checkin', 'attendance.checkout'
)
ON CONFLICT (role, permission_key) DO NOTHING;

-- Client: Very limited permissions
INSERT INTO role_permissions (role, permission_key, is_allowed)
SELECT 'client', permission_key, true
FROM permissions
WHERE permission_key IN (
  'users.read',
  'branches.read',
  'members.read',
  'subscriptions.read',
  'schedules.read',
  'attendance.checkin', 'attendance.checkout'
)
ON CONFLICT (role, permission_key) DO NOTHING;

-- 7) Create helper functions

-- Function: Check if user has a specific permission
CREATE OR REPLACE FUNCTION has_permission(
  p_user_id uuid,
  p_permission_key text
)
RETURNS boolean AS $$
DECLARE
  v_role text;
  v_role_allowed boolean;
  v_user_allowed boolean;
  v_can_manage_permissions boolean;
BEGIN
  -- Get user role and can_manage_permissions flag
  SELECT role, can_manage_permissions INTO v_role, v_can_manage_permissions
  FROM admin_users
  WHERE id = p_user_id;
  
  -- Developer has all permissions
  IF v_role = 'developer' THEN
    RETURN true;
  END IF;
  
  -- Check role permission
  SELECT is_allowed INTO v_role_allowed
  FROM role_permissions
  WHERE role = v_role AND permission_key = p_permission_key;
  
  -- If role permission is explicitly false, deny
  IF v_role_allowed = false THEN
    RETURN false;
  END IF;
  
  -- If role permission is true or null, check user-specific permission
  SELECT is_allowed INTO v_user_allowed
  FROM user_permissions
  WHERE user_id = p_user_id 
    AND permission_key = p_permission_key
    AND (expires_at IS NULL OR expires_at > now());
  
  -- User-specific permission overrides role permission
  IF v_user_allowed IS NOT NULL THEN
    RETURN v_user_allowed;
  END IF;
  
  -- Default to role permission
  RETURN COALESCE(v_role_allowed, false);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Check if user can manage permissions
CREATE OR REPLACE FUNCTION can_manage_permissions(p_user_id uuid)
RETURNS boolean AS $$
DECLARE
  v_role text;
  v_can_manage boolean;
BEGIN
  SELECT role, can_manage_permissions INTO v_role, v_can_manage
  FROM admin_users
  WHERE id = p_user_id;
  
  -- Developer and Super Admin can always manage permissions
  IF v_role IN ('developer', 'super_admin') THEN
    RETURN true;
  END IF;
  
  -- Admin can manage permissions only if granted by Super Admin
  IF v_role = 'admin' AND v_can_manage = true THEN
    RETURN true;
  END IF;
  
  RETURN false;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Check if user can access a specific branch
CREATE OR REPLACE FUNCTION can_access_branch(p_user_id uuid, p_branch_id uuid)
RETURNS boolean AS $$
DECLARE
  v_role text;
  v_user_branch_id uuid;
BEGIN
  SELECT role, branch_id INTO v_role, v_user_branch_id
  FROM admin_users
  WHERE id = p_user_id;
  
  -- Developer and Super Admin can access all branches
  IF v_role IN ('developer', 'super_admin') THEN
    RETURN true;
  END IF;
  
  -- Others can only access their assigned branch
  RETURN v_user_branch_id = p_branch_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Get user's effective role
CREATE OR REPLACE FUNCTION get_user_role(p_user_id uuid)
RETURNS text AS $$
DECLARE
  v_role text;
BEGIN
  SELECT role INTO v_role
  FROM admin_users
  WHERE id = p_user_id;
  
  RETURN v_role;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER STABLE;

-- 8) Enable RLS on new tables
ALTER TABLE permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE role_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_permissions ENABLE ROW LEVEL SECURITY;

-- RLS Policies for permissions (read-only for authenticated users)
CREATE POLICY "permissions_read_policy" ON permissions
  FOR SELECT
  TO authenticated
  USING (true);

-- RLS Policies for role_permissions (read-only for authenticated users)
CREATE POLICY "role_permissions_read_policy" ON role_permissions
  FOR SELECT
  TO authenticated
  USING (true);

-- RLS Policies for user_permissions
CREATE POLICY "user_permissions_read_policy" ON user_permissions
  FOR SELECT
  TO authenticated
  USING (
    -- Users can see their own permissions
    user_id = auth.uid()
    OR
    -- Users who can manage permissions can see all
    can_manage_permissions(auth.uid())
  );

CREATE POLICY "user_permissions_insert_policy" ON user_permissions
  FOR INSERT
  TO authenticated
  WITH CHECK (
    -- Only users who can manage permissions can grant permissions
    can_manage_permissions(auth.uid())
  );

CREATE POLICY "user_permissions_update_policy" ON user_permissions
  FOR UPDATE
  TO authenticated
  USING (
    -- Only users who can manage permissions can modify permissions
    can_manage_permissions(auth.uid())
  );

CREATE POLICY "user_permissions_delete_policy" ON user_permissions
  FOR DELETE
  TO authenticated
  USING (
    -- Only users who can manage permissions can revoke permissions
    can_manage_permissions(auth.uid())
  );

-- ═══════════════════════════════════════════════════════════════
-- Done
-- ═══════════════════════════════════════════════════════════════
