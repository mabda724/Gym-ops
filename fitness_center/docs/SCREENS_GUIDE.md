# Screens Guide

Complete guide for all 17 desktop admin screens plus the login screen.

---

## Login Screen

**File:** `lib/features/auth/cinematic_login_screen.dart`

Split-screen cinematic login with animated orbs and particle effects. Supports theme toggle.

- **Username/Password** fields with error states
- **SHA-256 password hashing** before submission
- **Role-based routing** after successful login
- **Theme toggle** (dark/light) accessible from login

---

## Dashboard

**File:** `lib/features/dashboard/dashboard_screen.dart`

Main overview screen showing gym performance at a glance.

### What It Shows
- **4 KPI Cards:** Active Members, Active Coaches, Monthly Revenue, License Status
- **4 Charts:** Revenue Trend, Revenue by Branch, Member Status Distribution, Top Training Categories
- **Recent Purchases Table:** Last 8 transactions
- **Branch Filter:** Filter all data by selected branch

### How to Use
1. Select a branch from the toolbar dropdown to filter data
2. KPIs auto-refresh when data changes
3. Click any chart segment for details
4. Scroll down to see recent transactions

---

## Members

**File:** `lib/features/members/members_screen.dart`

Full member lifecycle management.

### What It Shows
- **4 KPIs:** Total Members, Active, Inactive, With QR Codes
- **Members Table:** Searchable, sortable list with all member data
- **Branch Filter:** Filter by location

### Operations
- **Add Member:** Opens form with name, email, phone, branch, coach assignment, subscription plan, training category
- **Edit Member:** Pre-filled form with existing data
- **Deactivate/Activate:** Toggle member status
- **ID Card:** Generates printable ID card with:
  - Member initials avatar
  - Name, ID, Branch, Category, Plan, Status
  - CODE128 barcode of `system_id`
  - QR code of `FCM:{system_id}`
  - "Save Both" button to export as PNG
- **QR Code:** Standalone QR display (300x300) with save option
- **Export:** Excel, PDF, HTML export via ExportBar

### Member ID Format
- System ID: `FC-000001` (auto-generated)
- Barcode prefix: `FC-`
- QR data: `FCM:{system_id}`

---

## Subscriptions

**File:** `lib/features/subscriptions/subscriptions_screen.dart`

Subscription plan management.

### What It Shows
- **4 KPIs:** Total Plans, Monthly Plans, Annual Plans, Average Price
- **Plan Cards:** Visual cards with colored borders (not a table)
- **Features List:** Parsed from JSON, displayed as chips

### Operations
- **Add Plan:** Name, type (monthly/annual), price, duration, feature list
- **Edit Plan:** Modify all plan details
- **Toggle Active:** Enable/disable plans

---

## Coaches

**File:** `lib/features/coaches/coaches_screen.dart`

Coach directory and management.

### What It Shows
- **4 KPIs:** Total Coaches, Active, Average Rating, Total Clients
- **Coach Cards:** Avatar initials, rating, client count, specialization
- **Certifications:** Scrollable list with add/remove

### Operations
- **Add Coach:** Name, email, phone, specialization, branch, certifications
- **Edit Coach:** Update all fields including certifications
- **Rating:** 0-5 star rating system
- **Certification Manager:** Add/remove certifications (e.g., "NSCA-CSCS") stored as JSON array

---

## Schedule

**File:** `lib/features/schedule/schedule_screen.dart`

Training session calendar.

### What It Shows
- **Session Table:** Coach, Class, Day, Time, Duration, Capacity, Enrolled, Status
- **Time x Day Grid:** Visual weekly schedule

### Operations
- **Add Session:** Coach assignment, class type, day of week, start time, duration, capacity
- **Edit Session:** Modify all session details
- **Delete Session:** Remove from schedule

---

## Purchases

**File:** `lib/features/purchases/purchases_screen.dart`

Sales and transaction management.

### What It Shows
- **4 KPIs:** Total Revenue, Items Sold, Cash Payments, Card Payments
- **Barcode Scanner Panel:** Manual barcode input with lookup
- **Purchases Table:** All transactions with details

### Operations
- **New Sale:** Item name, category, amount, quantity, member selection, payment method
- **Payment Methods:**
  - Cash
  - Credit Card (with Reference Number, Card Date, Card Time)
- **Edit Purchase:** Modify transaction details
- **Barcode Label:** Generate printable barcode label with full item details
- **Upsell Services:** Manage additional services (Recovery, Wellness, Nutrition, Assessment)
- **Export:** Excel, PDF, HTML

### Barcode Format
- Purchase barcode: `FCP00000001` (auto-generated)
- Member lookup: Enter barcode to find member

---

## POS (Point of Sale)

**File:** `lib/features/pos/pos_screen.dart`

Simplified point-of-sale interface for quick transactions.

- Quick item entry
- Member lookup
- Payment processing
- Receipt generation

---

## Sessions

**File:** `lib/features/sessions/sessions_screen.dart`

Training session management separate from the schedule.

- Session tracking
- Attendance marking
- Capacity management
- Coach assignments

---

## Branches

**File:** `lib/features/branches/branches_screen.dart`

Multi-location management.

### Pre-configured Branches
1. Downtown HQ
2. Westside Club
3. Northgate Arena
4. Harbor Point

- Branch-specific data filtering
- Cross-branch analytics

---

## Analytics

**File:** `lib/features/analytics/analytics_screen.dart`

Performance metrics and visualizations.

### What It Shows
- **8 KPIs:** Members, Revenue, Transactions, Avg Spend, Coaches, Avg Rating, Premium Members, Standard Members
- **Charts:** Revenue Segments, Branch Comparison, Training Categories
- **Member Summary Table:** Detailed breakdown

### How to Use
1. Select date range for analysis
2. Filter by branch
3. View charts for visual insights
4. Export data for reports

---

## AI Insights

**File:** `lib/features/insights/insights_screen.dart`

AI-powered recommendations and model performance.

### What It Shows
- **4 KPIs:** Total Insights, Actioned, Saved, Revenue Impact
- **Insight Cards:** Color-coded left border by priority
- **Model Performance:** Accuracy, Precision, Recall progress bars

### Insight Types
- Member retention predictions
- Revenue optimization suggestions
- Schedule optimization
- Coach performance insights

**Note:** Currently uses hardcoded data; real ML integration planned.

---

## Users

**File:** `lib/features/users/users_screen.dart`

User account management.

### What It Shows
- **4 KPIs:** Total Users, Active, Admins, Operators
- **Users Table:** Username, role, status, last login

### Operations
- **Add User:** Username, password (SHA-256 hashed), role, full name, email, branch
- **Edit User:** Modify all fields, change password
- **Toggle Active:** Enable/disable accounts
- **Roles:** super_admin, admin, operator, branch_manager, coach, front_desk, staff

---

## Permissions

**File:** `lib/features/permissions/permissions_screen.dart`

Permission matrix for role-based access.

- Role definitions
- Permission lists per role
- Visual permission matrix
- Role descriptions

---

## Licensing

**File:** `lib/features/licensing/licensing_screen.dart`

License management and validation.

### What It Shows
- **Active License:** Current license details, expiry, type
- **License History:** Table of all issued licenses

### License Fields
- License Key, Type, Organization
- Branches Allowed, Issued/Expiry Dates
- Trial Status, Grace Days, Status

---

## Access Control

**File:** `lib/features/access_control/access_screen.dart`

Role-based access configuration.

### What It Shows
- **3 KPIs:** Total Roles, Staff Count, Branches
- **Role Cards:** Color-coded borders, permission lists
- **Permission Details:** Parsed from JSON, displayed per role

### Roles
Each role has specific permissions for screen access, data modification, and admin functions.

---

## Security

**File:** `lib/features/security/security_screen.dart`

Security settings and audit trail.

### What It Shows
- **3 KPIs:** Encryption Status (AES-256), TLS Status (1.3), Audit Entries
- **Security Features:** Visual indicators for active protections
- **Backup Dialog:** Create encrypted backups
- **Audit Log Table:** Last 20 entries with user, action, details, timestamp

### Operations
- **Create Backup:** Password-protected, AES-256 CTR encryption
- **View Audit Log:** Filter by user, action, date
- **Security Status:** Encryption, TLS, RBAC indicators

---

## Email Reports

**File:** `lib/features/email/email_screen.dart`

Email configuration and report scheduling.

### What It Shows
- **3 KPIs:** Recipients, Active Schedules, Emails Sent
- **SMTP Config:** Gmail SMTP settings (server, port, TLS)
- **Recipients List:** Add/remove email recipients
- **Schedules:** Daily/weekly/monthly report schedules
- **Email Log:** Sent/failed delivery history

### Operations
- **Configure SMTP:** Server, port, username, password, TLS toggle
- **Add Recipient:** Email address, name, role
- **Schedule Report:** Frequency (daily/weekly/monthly), day/time
- **Send Now:** Immediate report delivery
- **Test Email:** Verify SMTP connection
- **Resend:** Retry failed deliveries via Edge Function
