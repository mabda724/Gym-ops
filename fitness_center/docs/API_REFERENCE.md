# API Reference

Supabase database tables, Edge Functions, and RPC functions used by FitnessCenter.

---

## Database Tables

### Core Tables (Desktop Admin)

| Table | Purpose | Key Columns |
|-------|---------|-------------|
| `members` | Gym member records | id, system_id (FC-000001), first_name, last_name, email, phone, branch, coach_id, subscription_plan, status, join_date, last_visit, notes, training_category |
| `coaches` | Coach records | id, first_name, last_name, email, phone, specialization, certifications (JSON), branch, rating, sessions_per_week, client_count, status |
| `purchases` | Sales transactions | id, member_id, member_name, item_name, category, amount, quantity, branch, purchased_at, payment_method, barcode (FCP00000001), seller_name |
| `subscriptions` | Subscription plans | id, name, type, price, duration_months, features (JSON), is_active |
| `admin_users` | User accounts | id, username, password_hash, role, full_name, email, branch, is_active, mobile_role, phone, avatar_url, branch_id, can_manage_permissions |
| `licenses` | Software licenses | id, license_key, license_type, organization, branches_allowed, issued_at, expires_at, is_trial, status, grace_days, created_by, notes |
| `schedule_sessions` | Training schedule | id, coach_name, class_name, day_of_week, start_time, duration_minutes, branch, capacity, enrolled, status |
| `payments` | Payment records | id, purchase_id, member_id, payment_method, amount, currency, ref_number, card_date, card_time, status |

### Configuration Tables

| Table | Purpose | Key Columns |
|-------|---------|-------------|
| `app_config` | Key-value settings | key, value |
| `email_config` | SMTP settings | id, smtp_server, smtp_port, username, password_enc, from_email, from_name, use_tls |
| `email_recipients` | Report recipients | id, email, name, role |
| `email_schedules` | Report schedules | id, frequency, day_of_week, day_of_month, time, is_active, last_sent |
| `email_log` | Email delivery log | id, recipient, subject, status, sent_at |
| `roles` | Role definitions | id, name, description, permissions (JSON) |
| `training_categories` | Training types | id, name, is_active |
| `upsell_services` | Add-on services | id, name, category, description, price, duration, is_active |
| `audit_log` | Security audit trail | id, user_id, action, details, timestamp |

### RBAC Tables

| Table | Purpose | Key Columns |
|-------|---------|-------------|
| `permissions` | Available permissions | id, permission_key, permission_name, description, category |
| `role_permissions` | Default role permissions | id, role, permission_key, is_allowed |
| `user_permissions` | Custom user permissions | id, user_id, permission_key, is_allowed, granted_by, expires_at |
| `branches` | Location branches | id, name, address, phone, is_active |

### Mobile App Tables

| Table | Purpose | Key Columns |
|-------|---------|-------------|
| `trainer_profiles` | Trainer extended profile | id, user_id, specialization, years_experience, hourly_rate, certifications (JSON), available_days (JSON), rating, total_sessions, active_clients |
| `trainer_plans` | Trainer subscription plans | id, trainer_id, name, description, duration_days, price, sessions_per_week, features (JSON), is_active |
| `trainer_subscriptions` | Active trainee-trainer subscriptions | id, trainee_id, trainer_id, plan_id, plan_name, started_at, expires_at, price, status, payment_method |
| `coach_help_requests` | One-time session requests | id, trainee_id, trainer_id, requested_date, requested_time, duration_minutes, focus_area, status, trainer_response |
| `workout_programs` | Workout templates | id, trainer_id, title, description, category, difficulty, duration_weeks, is_template, is_active |
| `workout_days` | Days within a program | id, program_id, day_number, day_name, muscle_group, estimated_minutes |
| `workout_exercises` | Exercises within a day | id, day_id, name, description, sets, reps, rest_seconds, weight_kg, video_url |
| `trainee_programs` | Program assignments | id, trainee_id, program_id, assigned_by, started_at, current_day, is_active |
| `workout_logs` | Completed workout records | id, trainee_id, program_id, day_id, exercise_id, performed_at, sets_completed, reps_completed, weight_kg, calories_burned, difficulty_rating |
| `nutrition_plans` | Meal plans | id, trainer_id, trainee_id, title, goal, daily_calories, protein_g, carbs_g, fats_g, start_date, end_date, is_active |
| `nutrition_meals` | Meals within a plan | id, plan_id, day_number, meal_type, meal_time, name, calories, protein_g, carbs_g, fats_g, ingredients (JSON) |
| `tips` | Trainer tips/advice | id, trainer_id, title, body, category, target_audience, is_published |
| `attendance_log` | Check-in/check-out | id, user_id, branch, check_in, check_out, method (mobile/qr/manual) |
| `notifications` | In-app notifications | id, user_id, title, body, type, payload (JSON), is_read |
| `progress_measurements` | Body measurements | id, trainee_id, measured_at, weight_kg, body_fat_pct, chest_cm, waist_cm, hips_cm, arms_cm, thighs_cm |

---

## Edge Functions

### `send-email`

**Endpoint:** `{SUPABASE_URL}/functions/v1/send-email`

**Method:** POST

**Purpose:** Send emails via Resend API (formerly SMTP).

**Request Body:**

```json
{
  "to": "recipient@example.com",
  "subject": "Monthly Report",
  "html": "<h1>Report</h1><p>Content...</p>",
  "text": "Report text version (optional)",
  "from": "sender@domain.com (optional, defaults to Resend)",
  "fromName": "FitnessCenter Reports (optional)",
  "apiKey": "re_xxxxx (optional, falls back to env/DB)",
  "replyTo": "reply@domain.com (optional)",
  "tags": [{"name": "report", "value": "monthly"}]
}
```

**Response (Success):**

```json
{
  "success": true,
  "id": "email-id-from-resend",
  "to": ["recipient@example.com"],
  "from": "FitnessCenter Reports <sender@domain.com>",
  "subject": "Monthly Report"
}
```

**Response (Error):**

```json
{
  "success": false,
  "error": "Error message",
  "status": 502,
  "details": { ... }
}
```

**API Key Resolution Order:**
1. `apiKey` in request body
2. `RESEND_API_KEY` environment variable
3. `app_config` table (`key = 'resend_api_key'`)

**From Address Resolution Order:**
1. `from` in request body
2. `RESEND_FROM` environment variable
3. `app_config` table (`key = 'resend_sender_email'`)
4. Fallback: `onboarding@resend.dev`

---

## RPC Functions

### `has_permission(user_id, permission_key)`

Check if a user has a specific permission.

```sql
SELECT has_permission('user-uuid', 'members.create');
-- Returns: true/false
```

**Logic:**
1. Developer role → always true
2. Check `role_permissions` for user's role
3. If role permission is false → deny
4. Check `user_permissions` for custom override
5. Return role permission (default false)

### `can_manage_permissions(user_id)`

Check if a user can manage permissions.

```sql
SELECT can_manage_permissions('user-uuid');
-- Returns: true/false
```

**Grants access to:** developer, super_admin, admin (if `can_manage_permissions = true`)

### `can_access_branch(user_id, branch_id)`

Check if a user can access a specific branch.

```sql
SELECT can_access_branch('user-uuid', 'branch-uuid');
-- Returns: true/false
```

**Logic:** developer/super_admin → all branches; others → only assigned branch.

### `get_user_role(user_id)`

Get the effective role of a user.

```sql
SELECT get_user_role('user-uuid');
-- Returns: 'admin', 'trainer', 'client', etc.
```

---

## Row Level Security (RLS) Policies

### Policy Summary

| Table | Select | Insert | Update | Delete |
|-------|--------|--------|--------|--------|
| `admin_users` | Role-based (see own branch) | `users.create` + branch check | `users.update` + branch check | `users.delete` + branch check |
| `branches` | developer/super_admin: all; others: own | `branches.create` + developer/super_admin | `branches.update` + developer/super_admin | `branches.delete` + developer/super_admin |
| `members` | Role-based | `members.create` | `members.update` | `members.delete` |
| `purchases` | Role-based | `pos.sell` | Role-based | Role-based |
| `trainer_profiles` | Role-based | `staff.create` + branch check | `staff.update` + branch check | `staff.delete` + branch check |
| `trainer_subscriptions` | Role-based | `subscriptions.create` + role check | `subscriptions.update` + role check | `subscriptions.delete` + role check |
| `workout_programs` | Templates: all; Others: trainer/trainee only | `schedules.create` + trainer_id = auth.uid() | `schedules.update` + trainer_id | `schedules.delete` + trainer_id |
| `attendance_log` | Role-based | `attendance.checkin` | `attendance.checkout` | Role-based |
| `notifications` | own only | system (all) | own only | own only |
| `tips` | published: all; unpublished: trainer only | trainer only | trainer own only | trainer own only |
| `nutrition_plans` | trainer/trainee/admin | trainer or trainee own | owner | owner |
| `progress_measurements` | trainer's trainees + own | trainee own | trainee own | trainee own |
| `coach_help_requests` | own + trainer | trainee own | trainer directed | own |
| `permissions` | all (read-only) | N/A | N/A | N/A |
| `role_permissions` | all (read-only) | N/A | N/A | N/A |
| `user_permissions` | own + can_manage | can_manage | can_manage | can_manage |

### Role Hierarchy

```
developer → super_admin → admin → receptionist → trainer → client
```

### Permission Categories

| Category | Permissions |
|----------|-------------|
| **users** | create, read, update, delete, manage_roles, manage_permissions |
| **branches** | create, read, update, delete |
| **members** | create, read, update, delete, view_all |
| **subscriptions** | create, read, update, delete, manage_offers, manage_discounts |
| **staff** | create, read, update, delete, view_salary, manage_salary |
| **products** | create, read, update, delete, manage_images |
| **schedules** | create, read, update, delete, view_all |
| **attendance** | checkin, checkout, view_clients, view_staff, manage_all |
| **pos** | sell, view_sales, manage_products |
| **analytics** | view, view_all_branches, export |
| **licenses** | create, read, update, delete, manage_all |
| **system** | logs, settings, support |

---

## Realtime Subscriptions

Tables enabled for Supabase Realtime:

| Table | Use Case |
|-------|----------|
| `trainer_subscriptions` | Live subscription status updates |
| `coach_help_requests` | Real-time help request notifications |
| `notifications` | Push notification delivery |
| `attendance_log` | Live check-in/check-out updates |
| `tips` | New tip publishing |

---

## SupabaseService Methods (47 total)

### Generic CRUD
- `all(table, {where})` — Select all rows
- `count(table, {where})` — Count rows
- `add(table, data)` — Insert row
- `upd(table, data, id)` — Update row by ID
- `rm(table, id)` — Delete row by ID

### Members
- `allMembers()` — List all members as `Member` objects
- `nextMemberId()` — Generate next ID (`FC-000001`)

### Purchases
- `allPurchases()` — List all purchases as `Purchase` objects
- `nextPurchaseBarcode()` — Generate next barcode (`FCP00000001`)

### Coaches
- `allCoaches()` — List all coaches as `Coach` objects

### Subscriptions
- `allSubscriptions()` — List active subscription plans

### Licenses
- `activeLicense()` — Get latest active license
- `allLicenses()` — List all licenses
- `createLicense(data)` — Create new license
- `updateLicense(id, data)` — Update license

### Users
- `allUsers()` — List all admin users
- `createUser(data)` — Create new user
- `updateUser(id, data)` — Update user

### Email
- `getEmailConfig()` — Get SMTP configuration
- `saveEmailConfig(data)` — Create/update email config
- `allEmailRecipients()` — List email recipients
- `addEmailRecipient(data)` — Add recipient
- `removeEmailRecipient(id)` — Remove recipient
- `allEmailSchedules()` — List email schedules
- `addEmailSchedule(data)` — Add schedule
- `updateEmailSchedule(id, data)` — Update schedule
- `allEmailLog()` — List email delivery log
- `addEmailLog(data)` — Add log entry

### Config
- `getConfig(key)` — Get config value
- `setConfig(key, value)` — Set config value

### Audit
- `allAuditLogs()` — List audit log entries
- `audit(userId, action, {details})` — Log audit event

### Roles & Categories
- `allRoles()` — List roles
- `allTrainingCategories()` — List active training categories
- `allUpsellServices()` — List active upsell services
- `addUpsellService(data)` — Add upsell service
- `removeUpsellService(id)` — Remove upsell service

### Lookup
- `lookupCode(code)` — Find member or purchase by barcode/system_id

### Payments
- `allPayments({purchaseId})` — List payments, optionally filtered by purchase

### Schedule
- `allScheduleSessions()` — List schedule sessions
- `addScheduleSession(data)` — Add session
- `updateScheduleSession(id, data)` — Update session
- `deleteScheduleSession(id)` — Delete session

### Analytics
- `getAnalyticsStats()` — Compute analytics from members/purchases/coaches
- `getTableCounts()` — Get row counts for main tables
