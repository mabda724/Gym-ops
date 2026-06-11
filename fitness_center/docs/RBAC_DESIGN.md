# RBAC Design - Role-Based Access Control

> **الإصدار:** v2.0  
> **التاريخ:** 2026-06-06  
> **النظام:** Gym Pro Max - Gym Management System

---

## 1. هيكل الأدوار (Role Hierarchy)

```
Developer (أعلى صلاحية)
  └── Super Admin
        ├── Admin (فرع محدد)
        │     ├── Receptionist (فرع محدد)
        │     ├── Trainer (فرع محدد)
        │     └── Client (فرع محدد)
        └── Admin (فرع آخر)
              └── ...
```

---

## 2. تعريف الأدوار

| Role | الوصف | النطاق |
|------|-------|--------|
| **Developer** | مطور النظام - له كل الصلاحيات + إدارة التراخيص + دعم العملاء | Global (كل الفروع) |
| **Super Admin** | مدير النظام - له كل الأكسيس على اليوزرز تحته | Global (كل الفروع) |
| **Admin** | مدير فرع - له أكسيس على فرع معين فقط | Single Branch |
| **Receptionist** | موظف استقبال - يدير الحضور والبيع | Single Branch |
| **Trainer** | مدرب - يدير الجدول الزمني والتدريبات | Single Branch |
| **Client** | عميل - يرى بياناته وجدوله فقط | Self Only |

---

## 3. الصلاحيات لكل دور

### 3.1 Developer (المطور)

**الصلاحيات الكاملة:**
- ✅ كل صلاحيات Super Admin
- ✅ إدارة التراخيص (License Management)
- ✅ دعم العملاء (Customer Support)
- ✅ الوصول لـ System Logs و Audit Logs
- ✅ تعديل على هيكل قاعدة البيانات (محدود)
- ✅ إدارة Edge Functions
- ✅ إعدادات النظام العامة

---

### 3.2 Super Admin (المدير العام)

**إدارة المستخدمين:**
- ✅ إضافة/حذف/تعديل Admins
- ✅ إضافة/حذف/تعديل Receptionists
- ✅ إضافة/حذف/تعديل Trainers
- ✅ إضافة/حذف/تعديل Clients
- ✅ إدارة الصلاحيات (Permissions Management)
- ✅ تعيين Admin لفرع معين
- ✅ منح/سحب صلاحيات تعديل الأكسيس من Admins

**إدارة الفروع:**
- ✅ إضافة/حذف/تعديل الفروع
- ✅ إعدادات كل فرع

**إدارة الاشتراكات:**
- ✅ إضافة/حذف/تعديل الاشتراكات
- ✅ إضافة/حذف/تعديل العروض
- ✅ إضافة/حذف/تعديل الخصومات

**إدارة الموظفين:**
- ✅ إضافة/حذف/تعديل الموظفين
- ✅ بايزيك سالاري للموظفين في كل الفروع

**إدارة المنتجات:**
- ✅ إضافة/حذف/تعديل منتجات للبيع
- ✅ رفع صور المنتجات

**إدارة الجدول الزمني:**
- ✅ إضافة/حذف/تعديل الجدول الزمني لكل مدرب في كل الفروع

**إدارة الحضور:**
- ✅ رؤية حضور الكلاينت
- ✅ رؤية حضور الموظفين

**الوصول للبيانات:**
- ✅ رؤية كل البيانات في كل الفروع
- ✅ Analytics و Reports

---

### 3.3 Admin (مدير الفرع)

**الصلاحيات (على فرعه فقط):**
- ✅ إضافة/حذف/تعديل Receptionists (فرعه)
- ✅ إضافة/حذف/تعديل Trainers (فرعه)
- ✅ إضافة/حذف/تعديل Clients (فرعه)
- ✅ إدارة الصلاحيات (إذا أعطاه Super Admin هذا الحق)
- ✅ إضافة/حذف/تعديل الاشتراكات (فرعه)
- ✅ إضافة/حذف/تعديل العروض (فرعه)
- ✅ إضافة/حذف/تعديل الخصومات (فرعه)
- ✅ إضافة/حذف/تعديل الموظفين (فرعه)
- ✅ بايزيك سالاري للموظفين (فرعه)
- ✅ إضافة/حذف/تعديل منتجات (فرعه)
- ✅ رفع صور المنتجات
- ✅ إضافة/حذف/تعديل الجدول الزمني للمدربين (فرعه)
- ✅ رؤية حضور الكلاينت (فرعه)
- ✅ رؤية حضور الموظفين (فرعه)
- ✅ Analytics و Reports (فرعه)

**قيود:**
- ❌ لا يمكن تعديل الفروع
- ❌ لا يمكن رؤية بيانات فروع أخرى
- ❌ لا يمكن إدارة Admins آخرين
- ❌ لا يمكن إدارة الصلاحيات إلا إذا منحه Super Admin هذا الحق

---

### 3.4 Receptionist (موظف الاستقبال)

**الصلاحيات (على فرعه فقط):**
- ✅ إدارة الحضور للكلاينت يدوياً
- ✅ رؤية الجداول الزمنية
- ✅ البيع في POS section
- ✅ رؤية بيانات الكلاينت (فرعه)
- ✅ طلب صلاحيات إضافية من Admin

**قيود:**
- ❌ لا يمكن إضافة/حذف/تعديل المستخدمين
- ❌ لا يمكن تعديل الاشتراكات
- ❌ لا يمكن تعديل المنتجات
- ❌ لا يمكن تعديل الجدول الزمني
- ❌ لا يمكن رؤية الرواتب

---

### 3.5 Trainer (المدرب)

**الصلاحيات (على فرعه فقط):**
- ✅ رؤية جدوله الزمني
- ✅ إدارة برامج التدريب للعملاء
- ✅ رؤية بيانات عملائه
- ✅ تسجيل حضور العملاء
- ✅ إنشاء tips ونصائح
- ✅ الدخول من نسخة الهاتف

**قيود:**
- ❌ لا يمكن رؤية بيانات عملاء مدربين آخرين
- ❌ لا يمكن تعديل الجدول الزمني العام
- ❌ لا يمكن البيع في POS
- ❌ لا يمكن رؤية الرواتب

---

### 3.6 Client (العميل)

**الصلاحيات (على بياناته فقط):**
- ✅ رؤية بياناته الشخصية
- ✅ رؤية اشتراكه
- ✅ رؤية جدوله الزمني
- ✅ رؤية برامج التدريب الخاصة به
- ✅ تسجيل حضوره
- ✅ رؤية نصائح المدرب
- ✅ الدخول من نسخة الهاتف

**قيود:**
- ❌ لا يمكن رؤية بيانات عملاء آخرين
- ❌ لا يمكن تعديل أي شيء
- ❌ لا يمكن البيع في POS

---

## 4. نظام الصلاحيات الدقيقة (Granular Permissions)

### 4.1 قائمة الصلاحيات (Permissions List)

```sql
-- User Management
users.create
users.read
users.update
users.delete
users.manage_roles
users.manage_permissions

-- Branch Management
branches.create
branches.read
branches.update
branches.delete

-- Member Management
members.create
members.read
members.update
members.delete
members.view_all

-- Subscription Management
subscriptions.create
subscriptions.read
subscriptions.update
subscriptions.delete
subscriptions.manage_offers
subscriptions.manage_discounts

-- Staff Management
staff.create
staff.read
staff.update
staff.delete
staff.view_salary
staff.manage_salary

-- Product Management
products.create
products.read
products.update
products.delete
products.manage_images

-- Schedule Management
schedules.create
schedules.read
schedules.update
schedules.delete
schedules.view_all

-- Attendance Management
attendance.checkin
attendance.checkout
attendance.view_clients
attendance.view_staff
attendance.manage_all

-- POS Management
pos.sell
pos.view_sales
pos.manage_products

-- Analytics
analytics.view
analytics.view_all_branches
analytics.export

-- License Management
licenses.create
licenses.read
licenses.update
licenses.delete
licenses.manage_all

-- System
system.logs
system.settings
system.support
```

---

### 4.2 الصلاحيات الافتراضية لكل دور

| Permission | Developer | Super Admin | Admin | Receptionist | Trainer | Client |
|------------|-----------|-------------|-------|--------------|---------|--------|
| users.create | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| users.read | ✅ | ✅ (all) | ✅ (branch) | ✅ (branch) | ✅ (self) | ✅ (self) |
| users.update | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| users.delete | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| users.manage_roles | ✅ | ✅ | ⚠️* | ❌ | ❌ | ❌ |
| users.manage_permissions | ✅ | ✅ | ⚠️* | ❌ | ❌ | ❌ |
| branches.create | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| branches.read | ✅ | ✅ (all) | ✅ (own) | ✅ (own) | ✅ (own) | ✅ (own) |
| branches.update | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| branches.delete | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| members.create | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| members.read | ✅ | ✅ (all) | ✅ (branch) | ✅ (branch) | ✅ (clients) | ✅ (self) |
| members.update | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| members.delete | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| subscriptions.create | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| subscriptions.read | ✅ | ✅ (all) | ✅ (branch) | ✅ (branch) | ✅ (clients) | ✅ (self) |
| subscriptions.update | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| subscriptions.delete | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| subscriptions.manage_offers | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| subscriptions.manage_discounts | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| staff.create | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| staff.read | ✅ | ✅ (all) | ✅ (branch) | ✅ (branch) | ❌ | ❌ |
| staff.update | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| staff.delete | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| staff.view_salary | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| staff.manage_salary | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| products.create | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| products.read | ✅ | ✅ (all) | ✅ (branch) | ✅ (branch) | ❌ | ❌ |
| products.update | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| products.delete | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| products.manage_images | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| schedules.create | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| schedules.read | ✅ | ✅ (all) | ✅ (branch) | ✅ (branch) | ✅ (own) | ✅ (own) |
| schedules.update | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| schedules.delete | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| attendance.checkin | ✅ | ✅ | ✅ (branch) | ✅ (branch) | ✅ (clients) | ✅ (self) |
| attendance.checkout | ✅ | ✅ | ✅ (branch) | ✅ (branch) | ✅ (clients) | ✅ (self) |
| attendance.view_clients | ✅ | ✅ (all) | ✅ (branch) | ✅ (branch) | ✅ (clients) | ❌ |
| attendance.view_staff | ✅ | ✅ (all) | ✅ (branch) | ❌ | ❌ | ❌ |
| attendance.manage_all | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| pos.sell | ✅ | ✅ | ✅ (branch) | ✅ (branch) | ❌ | ❌ |
| pos.view_sales | ✅ | ✅ (all) | ✅ (branch) | ✅ (branch) | ❌ | ❌ |
| pos.manage_products | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| analytics.view | ✅ | ✅ | ✅ (branch) | ✅ (branch) | ❌ | ❌ |
| analytics.view_all_branches | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| analytics.export | ✅ | ✅ | ✅ (branch) | ❌ | ❌ | ❌ |
| licenses.create | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| licenses.read | ✅ | ✅ (all) | ❌ | ❌ | ❌ | ❌ |
| licenses.update | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| licenses.delete | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| licenses.manage_all | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| system.logs | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| system.settings | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| system.support | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |

⚠️* = يتطلب إذن من Super Admin

---

## 5. هيكل قاعدة البيانات المقترح

### 5.1 تحديث جدول admin_users

```sql
ALTER TABLE admin_users
  ADD COLUMN IF NOT EXISTS role text NOT NULL DEFAULT 'receptionist',
  -- 'developer' | 'super_admin' | 'admin' | 'receptionist' | 'trainer' | 'client'
  
  ADD COLUMN IF NOT EXISTS branch_id uuid REFERENCES branches(id) ON DELETE SET NULL,
  -- NULL for developer/super_admin, UUID for admin/receptionist/trainer/client
  
  ADD COLUMN IF NOT EXISTS can_manage_permissions boolean DEFAULT false,
  -- يمكن Admin تعديل الصلاحيات إذا أعطاه Super Admin هذا الحق
  
  ADD COLUMN IF NOT EXISTS created_by uuid REFERENCES admin_users(id),
  ADD COLUMN IF NOT EXISTS updated_by uuid REFERENCES admin_users(id);

CREATE INDEX idx_admin_users_role ON admin_users(role);
CREATE INDEX idx_admin_users_branch ON admin_users(branch_id);
```

---

### 5.2 جدول permissions (الصلاحيات المتاحة)

```sql
CREATE TABLE IF NOT EXISTS permissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  permission_key text NOT NULL UNIQUE, -- e.g., 'users.create'
  permission_name text NOT NULL, -- e.g., 'Create Users'
  description text,
  category text, -- 'users' | 'branches' | 'members' | ...
  created_at timestamp with time zone DEFAULT now()
);
```

---

### 5.3 جدول role_permissions (الصلاحيات الافتراضية لكل دور)

```sql
CREATE TABLE IF NOT EXISTS role_permissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  role text NOT NULL, -- 'developer' | 'super_admin' | 'admin' | ...
  permission_key text NOT NULL REFERENCES permissions(permission_key) ON DELETE CASCADE,
  is_allowed boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  UNIQUE(role, permission_key)
);

CREATE INDEX idx_role_permissions_role ON role_permissions(role);
```

---

### 5.4 جدول user_permissions (الصلاحيات المخصصة لكل مستخدم)

```sql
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

CREATE INDEX idx_user_permissions_user ON user_permissions(user_id);
CREATE INDEX idx_user_permissions_permission ON user_permissions(permission_key);
```

---

## 6. وظائف مساعدة (Helper Functions)

### 6.1 التحقق من صلاحية مستخدم

```sql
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
  WHERE user_id = p_user_id AND permission_key = p_permission_key
    AND (expires_at IS NULL OR expires_at > now());
  
  -- User-specific permission overrides role permission
  IF v_user_allowed IS NOT NULL THEN
    RETURN v_user_allowed;
  END IF;
  
  -- Default to role permission
  RETURN COALESCE(v_role_allowed, false);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

---

### 6.2 التحقق من أن المستخدم يمكنه تعديل الصلاحيات

```sql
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
```

---

### 6.3 التحقق من أن المستخدم يمكنه الوصول لفرع معين

```sql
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
```

---

## 7. تحديث RLS Policies

### 7.1 مثال: جدول members

```sql
-- Drop existing policies
DROP POLICY IF EXISTS "members_select_policy" ON members;
DROP POLICY IF EXISTS "members_insert_policy" ON members;
DROP POLICY IF EXISTS "members_update_policy" ON members;
DROP POLICY IF EXISTS "members_delete_policy" ON members;

-- Select policy
CREATE POLICY "members_select_policy" ON members
  FOR SELECT
  TO authenticated
  USING (
    -- Developer and Super Admin can see all
    (SELECT role FROM admin_users WHERE id = auth.uid()) IN ('developer', 'super_admin')
    OR
    -- Admin can see members in their branch
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'admin'
      AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
    )
    OR
    -- Receptionist can see members in their branch
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'receptionist'
      AND branch_id = (SELECT branch_id FROM admin_users WHERE id = auth.uid())
      AND has_permission(auth.uid(), 'members.read')
    )
    OR
    -- Trainer can see their clients
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'trainer'
      AND trainer_id = auth.uid()
    )
    OR
    -- Client can see themselves
    (
      (SELECT role FROM admin_users WHERE id = auth.uid()) = 'client'
      AND id = (SELECT id FROM admin_users WHERE id = auth.uid())
    )
  );

-- Insert policy
CREATE POLICY "members_insert_policy" ON members
  FOR INSERT
  TO authenticated
  WITH CHECK (
    has_permission(auth.uid(), 'members.create')
    AND can_access_branch(auth.uid(), branch_id)
  );

-- Update policy
CREATE POLICY "members_update_policy" ON members
  FOR UPDATE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'members.update')
    AND can_access_branch(auth.uid(), branch_id)
  );

-- Delete policy
CREATE POLICY "members_delete_policy" ON members
  FOR DELETE
  TO authenticated
  USING (
    has_permission(auth.uid(), 'members.delete')
    AND can_access_branch(auth.uid(), branch_id)
  );
```

---

## 8. تحديث الكود (Dart/Flutter)

### 8.1 تحديث AuthService

```dart
class AuthService {
  Future<bool> hasPermission(String permissionKey) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;
    
    final response = await supabase.rpc('has_permission', params: {
      'p_user_id': userId,
      'p_permission_key': permissionKey,
    });
    
    return response as bool? ?? false;
  }
  
  Future<bool> canManagePermissions() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;
    
    final response = await supabase.rpc('can_manage_permissions', params: {
      'p_user_id': userId,
    });
    
    return response as bool? ?? false;
  }
  
  Future<bool> canAccessBranch(String branchId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;
    
    final response = await supabase.rpc('can_access_branch', params: {
      'p_user_id': userId,
      'p_branch_id': branchId,
    });
    
    return response as bool? ?? false;
  }
}
```

---

## 9. شاشة إدارة الصلاحيات (للسوبر أدمن)

### 9.1 المكونات المطلوبة

- جدول يعرض كل المستخدمين مع دورهم وفرعهم
- زر لإضافة/تعديل/حذف صلاحيات مخصصة لكل مستخدم
- checkbox list لكل permission
- زر لحفظ التغييرات
- عرض تاريخ منح الصلاحية ومن منحها

---

## 10. خطوات التنفيذ

1. ✅ تصميم هيكل الأدوار والصلاحيات
2. ⏳ إنشاء migration SQL للجداول الجديدة
3. ⏳ تحديث RLS policies
4. ⏳ تحديث AuthService
5. ⏳ إنشاء شاشة إدارة الصلاحيات
6. ⏳ تحديث شاشة Users
7. ⏳ اختبار النظام

---

*تم إعداده بواسطة Cascade · 2026-06-06*
