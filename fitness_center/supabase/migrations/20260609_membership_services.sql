-- ═══════════════════════════════════════════════════════════════
-- Gym Pro Max - Membership + Services Architecture
-- Migration: 20260609_membership_services
-- 
-- This migration implements a flexible membership system where:
-- - Customers have a centralized profile across all branches
-- - Membership defines base access (Gym Access, etc.)
-- - Services are add-ons (PT Sessions, Nutrition Plans, etc.)
-- - Transactions track all activities across branches
-- - Trainers can have availability across multiple branches
-- ═══════════════════════════════════════════════════════════════

-- 1) Centralized Customer Profile (extends admin_users)
ALTER TABLE admin_users
  ADD COLUMN IF NOT EXISTS customer_id text UNIQUE,
  ADD COLUMN IF NOT EXISTS customer_since timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS preferred_branch uuid REFERENCES branches(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_admin_users_customer_id ON admin_users(customer_id);

-- 2) Membership Types (base access levels)
CREATE TABLE IF NOT EXISTS membership_types (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  name_ar text,
  description text,
  description_ar text,
  price_monthly numeric NOT NULL DEFAULT 0,
  price_yearly numeric NOT NULL DEFAULT 0,
  features text, -- JSON array of features
  max_branches int DEFAULT 8, -- How many branches they can access
  allows_guest_pass boolean DEFAULT false,
  is_active boolean DEFAULT true,
  sort_order int DEFAULT 0,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_membership_types_active ON membership_types(is_active);

-- Insert default membership types
INSERT INTO membership_types (name, name_ar, description, description_ar, price_monthly, price_yearly, features, max_branches, allows_guest_pass, sort_order) VALUES
('Basic', 'أساسي', 'Access to gym facilities during operating hours', 'الوصول إلى صالة الألعاب الرياضية خلال ساعات العمل', 299, 2990, '["gym_access", "locker_room", "basic_equipment"]', 8, false, 1),
('Premium', 'متميز', 'All gym access plus group classes', 'جميع خدمات الصالة بالإضافة إلى الفرق الجماعية', 499, 4990, '["gym_access", "locker_room", "group_classes", "basic_equipment", "cardio_equipment"]', 8, true, 2),
('VIP', 'VIP', 'Full access including personal training sessions', 'وصول كامل بما في ذلك جلسات التدريب الشخصي', 799, 7990, '["gym_access", "locker_room", "group_classes", "all_equipment", "pt_sessions_2", "nutrition_consultation", "priority_booking"]', 8, true, 3)
ON CONFLICT (name) DO NOTHING;

-- 3) Customer Memberships (active membership for each customer)
CREATE TABLE IF NOT EXISTS customer_memberships (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id text NOT NULL REFERENCES admin_users(customer_id) ON DELETE CASCADE,
  membership_type_id uuid NOT NULL REFERENCES membership_types(id) ON DELETE RESTRICT,
  branch_id uuid REFERENCES branches(id) ON DELETE SET NULL, -- Home branch
  start_date date NOT NULL DEFAULT CURRENT_DATE,
  end_date date NOT NULL,
  auto_renew boolean DEFAULT true,
  status text DEFAULT 'active' CHECK (status IN ('active', 'expired', 'cancelled', 'paused', 'pending')),
  payment_method text, -- 'cash' | 'card' | 'transfer'
  payment_frequency text DEFAULT 'monthly' CHECK (payment_frequency IN ('monthly', 'yearly')),
  notes text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  UNIQUE(customer_id, status) -- Only one active membership per customer
);

CREATE INDEX IF NOT EXISTS idx_customer_memberships_customer ON customer_memberships(customer_id);
CREATE INDEX IF NOT EXISTS idx_customer_memberships_status ON customer_memberships(status);
CREATE INDEX IF NOT EXISTS idx_customer_memberships_end_date ON customer_memberships(end_date);

-- 4) Service Types (available add-on services)
CREATE TABLE IF NOT EXISTS service_types (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  name_ar text,
  category text NOT NULL, -- 'pt' | 'nutrition' | 'massage' | 'assessment' | 'other'
  description text,
  description_ar text,
  base_price numeric NOT NULL DEFAULT 0,
  duration_minutes int DEFAULT 60,
  is_recurring boolean DEFAULT false,
  is_active boolean DEFAULT true,
  sort_order int DEFAULT 0,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_service_types_category ON service_types(category);
CREATE INDEX IF NOT EXISTS idx_service_types_active ON service_types(is_active);

-- Insert default service types
INSERT INTO service_types (name, name_ar, category, description, description_ar, base_price, duration_minutes, is_recurring, sort_order) VALUES
('PT Session - Single', 'جلسة تدريب شخصي - فردية', 'pt', 'One-on-one personal training session', 'جلسة تدريب شخصي فردي', 150, 60, false, 1),
('PT Sessions - Pack of 4', 'حزم جلسات تدريب - 4 جلسات', 'pt', 'Pack of 4 personal training sessions', 'حزمة من 4 جلسات تدريب شخصي', 560, 60, false, 2),
('PT Sessions - Pack of 8', 'حزم جلسات تدريب - 8 جلسات', 'pt', 'Pack of 8 personal training sessions', 'حزمة من 8 جلسات تدريب شخصي', 1040, 60, false, 3),
('PT Sessions - Unlimited', 'جلسات تدريب شخصي - غير محدود', 'pt', 'Unlimited personal training sessions per month', 'جلسات تدريب شخصي غير محددة شهرياً', 2000, 60, true, 4),
('Nutrition Plan', 'خطة تغذية', 'nutrition', 'Customized nutrition plan with meal guidance', 'خطة تغذية مخصصة مع إرشادات الوجبات', 300, 0, false, 5),
('Body Assessment', 'تقييم الجسم', 'assessment', 'Full body composition analysis and measurements', 'تحليل كامل لتركيبة الجسم والقياسات', 100, 30, false, 6),
('Massage Therapy', 'علاج بالتدليك', 'massage', 'Professional massage therapy session', 'جلسة علاج بالتدليك احترافي', 200, 60, false, 7)
ON CONFLICT (name) DO NOTHING;

-- 5) Customer Services (purchased services for a customer)
CREATE TABLE IF NOT EXISTS customer_services (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id text NOT NULL REFERENCES admin_users(customer_id) ON DELETE CASCADE,
  service_type_id uuid NOT NULL REFERENCES service_types(id) ON DELETE RESTRICT,
  trainer_id uuid REFERENCES admin_users(id) ON DELETE SET NULL, -- For PT services
  branch_id uuid REFERENCES branches(id) ON DELETE SET NULL,
  purchase_date timestamp with time zone DEFAULT now(),
  start_date date DEFAULT CURRENT_DATE,
  end_date date, -- NULL for one-time services
  quantity_remaining int DEFAULT 1, -- For session packs
  status text DEFAULT 'active' CHECK (status IN ('active', 'expired', 'used', 'cancelled')),
  price_paid numeric DEFAULT 0,
  notes text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_customer_services_customer ON customer_services(customer_id);
CREATE INDEX IF NOT EXISTS idx_customer_services_type ON customer_services(service_type_id);
CREATE INDEX IF NOT EXISTS idx_customer_services_trainer ON customer_services(trainer_id);
CREATE INDEX IF NOT EXISTS idx_customer_services_status ON customer_services(status);

-- 6) Transaction Log (centralized transaction tracking)
CREATE TABLE IF NOT EXISTS transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id text NOT NULL REFERENCES admin_users(customer_id) ON DELETE CASCADE,
  branch_id uuid REFERENCES branches(id) ON DELETE SET NULL,
  transaction_type text NOT NULL CHECK (transaction_type IN (
    'visit', 'purchase', 'pt_session', 'service_usage', 'membership_renewal', 
    'membership_upgrade', 'freeze', 'refund', 'guest_pass', 'other'
  )),
  amount numeric DEFAULT 0,
  currency text DEFAULT 'SAR',
  payment_method text, -- 'cash' | 'card' | 'transfer' | 'wallet'
  reference_id uuid, -- Links to related record (service_id, membership_id, etc.)
  reference_table text, -- Table name of related record
  description text,
  metadata jsonb, -- Additional flexible data
  created_at timestamp with time zone DEFAULT now(),
  created_by uuid REFERENCES admin_users(id)
);

CREATE INDEX IF NOT EXISTS idx_transactions_customer ON transactions(customer_id);
CREATE INDEX IF NOT EXISTS idx_transactions_branch ON transactions(branch_id);
CREATE INDEX IF NOT EXISTS idx_transactions_type ON transactions(transaction_type);
CREATE INDEX IF NOT EXISTS idx_transactions_date ON transactions(created_at);
CREATE INDEX IF NOT EXISTS idx_transactions_reference ON transactions(reference_id, reference_table);

-- 7) Trainer Availability (multi-branch support)
CREATE TABLE IF NOT EXISTS trainer_availability (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  trainer_id uuid NOT NULL REFERENCES admin_users(id) ON DELETE CASCADE,
  branch_id uuid REFERENCES branches(id) ON DELETE CASCADE,
  day_of_week int NOT NULL CHECK (day_of_week >= 1 AND day_of_week <= 7), -- 1=Monday, 7=Sunday
  start_time time NOT NULL,
  end_time time NOT NULL,
  is_available boolean DEFAULT true,
  notes text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  UNIQUE(trainer_id, branch_id, day_of_week, start_time)
);

CREATE INDEX IF NOT EXISTS idx_trainer_availability_trainer ON trainer_availability(trainer_id);
CREATE INDEX IF NOT EXISTS idx_trainer_availability_branch ON trainer_availability(branch_id);
CREATE INDEX IF NOT EXISTS idx_trainer_availability_day ON trainer_availability(day_of_week);

-- 8) Branch Visits (check-in/check-out tracking)
CREATE TABLE IF NOT EXISTS branch_visits (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id text NOT NULL REFERENCES admin_users(customer_id) ON DELETE CASCADE,
  branch_id uuid NOT NULL REFERENCES branches(id) ON DELETE CASCADE,
  check_in timestamp with time zone NOT NULL DEFAULT now(),
  check_out timestamp with time zone,
  visit_method text DEFAULT 'qr' CHECK (visit_method IN ('qr', 'manual', 'mobile_app', 'biometric')),
  purpose text, -- 'workout' | 'pt_session' | 'class' | 'other'
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_branch_visits_customer ON branch_visits(customer_id);
CREATE INDEX IF NOT EXISTS idx_branch_visits_branch ON branch_visits(branch_id);
CREATE INDEX IF NOT EXISTS idx_branch_visits_date ON branch_visits(check_in);

-- 9) Helper Functions

-- Function: Get customer's active services
CREATE OR REPLACE FUNCTION get_customer_active_services(p_customer_id text)
RETURNS TABLE (
  service_id uuid,
  service_name text,
  service_category text,
  trainer_id uuid,
  trainer_name text,
  branch_id uuid,
  branch_name text,
  quantity_remaining int,
  end_date date,
  status text
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    cs.id,
    st.name,
    st.category,
    cs.trainer_id,
    au.first_name || ' ' || au.last_name as trainer_name,
    cs.branch_id,
    b.name as branch_name,
    cs.quantity_remaining,
    cs.end_date,
    cs.status
  FROM customer_services cs
  JOIN service_types st ON cs.service_type_id = st.id
  LEFT JOIN admin_users au ON cs.trainer_id = au.id
  LEFT JOIN branches b ON cs.branch_id = b.id
  WHERE cs.customer_id = p_customer_id
    AND cs.status = 'active'
    AND (cs.end_date IS NULL OR cs.end_date >= CURRENT_DATE)
    AND (cs.quantity_remaining IS NULL OR cs.quantity_remaining > 0);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Log transaction
CREATE OR REPLACE FUNCTION log_transaction(
  p_customer_id text,
  p_branch_id uuid,
  p_transaction_type text,
  p_amount numeric DEFAULT 0,
  p_payment_method text DEFAULT NULL,
  p_reference_id uuid DEFAULT NULL,
  p_reference_table text DEFAULT NULL,
  p_description text DEFAULT NULL,
  p_metadata jsonb DEFAULT NULL,
  p_created_by uuid DEFAULT NULL
)
RETURNS uuid AS $$
DECLARE
  v_transaction_id uuid;
BEGIN
  INSERT INTO transactions (
    customer_id, branch_id, transaction_type, amount, payment_method,
    reference_id, reference_table, description, metadata, created_by
  ) VALUES (
    p_customer_id, p_branch_id, p_transaction_type, p_amount, p_payment_method,
    p_reference_id, p_reference_table, p_description, p_metadata, p_created_by
  ) RETURNING id INTO v_transaction_id;
  
  RETURN v_transaction_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Check if customer can access branch
CREATE OR REPLACE FUNCTION can_access_branch(p_customer_id text, p_branch_id uuid)
RETURNS boolean AS $$
DECLARE
  v_membership customer_memberships%ROWTYPE;
  v_membership_type membership_types%ROWTYPE;
BEGIN
  -- Get active membership
  SELECT * INTO v_membership
  FROM customer_memberships
  WHERE customer_id = p_customer_id
    AND status = 'active'
    AND end_date >= CURRENT_DATE
  LIMIT 1;
  
  IF NOT FOUND THEN
    RETURN false;
  END IF;
  
  -- Get membership type
  SELECT * INTO v_membership_type
  FROM membership_types
  WHERE id = v_membership.membership_type_id;
  
  IF NOT FOUND THEN
    RETURN false;
  END IF;
  
  -- Check if membership allows access to this branch
  -- If max_branches is 8 or more, allow all branches
  IF v_membership_type.max_branches >= 8 THEN
    RETURN true;
  END IF;
  
  -- Otherwise, check if branch is in allowed list (future enhancement)
  -- For now, allow if it's their home branch
  IF v_membership.branch_id = p_branch_id THEN
    RETURN true;
  END IF;
  
  RETURN false;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Decrement service quantity
CREATE OR REPLACE FUNCTION decrement_service_quantity(p_service_id uuid, p_quantity int DEFAULT 1)
RETURNS boolean AS $$
DECLARE
  v_current_quantity int;
BEGIN
  SELECT quantity_remaining INTO v_current_quantity
  FROM customer_services
  WHERE id = p_service_id
    AND status = 'active'
  FOR UPDATE;
  
  IF NOT FOUND THEN
    RETURN false;
  END IF;
  
  IF v_current_quantity IS NULL THEN
    -- Unlimited sessions, no need to decrement
    RETURN true;
  END IF;
  
  IF v_current_quantity < p_quantity THEN
    RETURN false;
  END IF;
  
  UPDATE customer_services
  SET quantity_remaining = quantity_remaining - p_quantity,
      updated_at = now()
  WHERE id = p_service_id;
  
  -- Auto-expire if quantity reaches 0
  UPDATE customer_services
  SET status = 'used',
      updated_at = now()
  WHERE id = p_service_id
    AND quantity_remaining = 0;
  
  RETURN true;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 10) Enable RLS on new tables
ALTER TABLE membership_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_services ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE trainer_availability ENABLE ROW LEVEL SECURITY;
ALTER TABLE branch_visits ENABLE ROW LEVEL SECURITY;

-- RLS Policies (permissive for now, will be tightened later)
CREATE POLICY "Allow read access to authenticated users" ON membership_types FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow read access to authenticated users" ON customer_memberships FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow read access to authenticated users" ON service_types FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow read access to authenticated users" ON customer_services FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow read access to authenticated users" ON transactions FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow read access to authenticated users" ON trainer_availability FOR SELECT TO authenticated USING (true);
CREATE POLICY "Allow read access to authenticated users" ON branch_visits FOR SELECT TO authenticated USING (true);

-- Write policies (staff/admin only)
CREATE POLICY "Allow staff to write memberships" ON customer_memberships FOR ALL TO authenticated USING (
  EXISTS (
    SELECT 1 FROM admin_users WHERE id = auth.uid() AND role IN ('admin', 'receptionist', 'super_admin', 'developer')
  )
);

CREATE POLICY "Allow staff to write services" ON customer_services FOR ALL TO authenticated USING (
  EXISTS (
    SELECT 1 FROM admin_users WHERE id = auth.uid() AND role IN ('admin', 'receptionist', 'super_admin', 'developer')
  )
);

CREATE POLICY "Allow staff to write transactions" ON transactions FOR ALL TO authenticated USING (
  EXISTS (
    SELECT 1 FROM admin_users WHERE id = auth.uid() AND role IN ('admin', 'receptionist', 'super_admin', 'developer')
  )
);

CREATE POLICY "Allow trainers to write availability" ON trainer_availability FOR ALL TO authenticated USING (
  EXISTS (
    SELECT 1 FROM admin_users WHERE id = auth.uid() AND role IN ('trainer', 'admin', 'super_admin', 'developer')
  )
);

CREATE POLICY "Allow staff to write visits" ON branch_visits FOR ALL TO authenticated USING (
  EXISTS (
    SELECT 1 FROM admin_users WHERE id = auth.uid() AND role IN ('admin', 'receptionist', 'super_admin', 'developer')
  )
);

-- ═══════════════════════════════════════════════════════════════
-- Done
-- ═══════════════════════════════════════════════════════════════
