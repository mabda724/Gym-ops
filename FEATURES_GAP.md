# FitnessCenter — Features Gap Analysis
## Python V1.48 vs Flutter (Current)

---

## 1. BARCODE SCANNER PANEL (Purchases Screen)
**Python has, Flutter MISSING:**
- Full scanner input panel with green border + "BARCODE SCANNER INPUT" header
- Real-time USB HID device detection (`ScannerDetector` class)
  - Windows: ctypes SetupDi API + PowerShell fallback
  - POSIX: `/dev/input/event*` scanning
  - Brand detection: Zebra, Honeywell, Datalogic, Socket, etc.
- Scanner device list with refresh button
- "Test Scanner" dialog (measures scan speed in seconds)
- Connected device count display (scanner count vs total HID)
- `FC-` prefix purchase barcode auto-generation (`FCP00000001` format)
- `FC-` prefix member ID auto-generation (`FC-000001` format)

## 2. MEMBER ID CARD & QR CODE
**Python has, Flutter MISSING:**
- `_show_member_id_card()` — Full ID card dialog:
  - Member initials avatar
  - Name, ID, Branch, Category, Plan, Status
  - CODE128 barcode image of `system_id`
  - QR code image of `FCM:{system_id}`
  - "Save Both" button (saves barcode + QR as PNG files)
- `_show_member_qr()` — Standalone QR dialog:
  - Large QR display (300x300)
  - Encoded data shown: `FCM:{system_id}`
  - "Save QR Code" button
  - Fallback message if qrcode module missing

## 3. PURCHASE BARCODE LABEL
**Python has, Flutter MISSING:**
- `_show_purchase_barcode()` — Barcode label dialog:
  - Full item details (barcode, item, category, amount, qty, member, seller, date, time, branch)
  - CODE128 barcode image
  - "Save Barcode" button

## 4. PAYMENT METHODS (Purchases)
**Python has, Flutter MISSING:**
- `_build_payment_fields()` — Payment method UI:
  - Cash / Credit Card radio buttons
  - Credit card fields: Reference Number, Card Date, Card Time
  - Dynamic show/hide of credit card fields
- `payments` table recording (purchase_id, member_id, payment_method, amount, currency, ref_number, card_date, card_time, status)
- Edit purchase updates corresponding payment record

## 5. UPSELL SERVICES
**Python has, Flutter MISSING:**
- `_dlg_manage_upsell()` — Manage upsell services dialog:
  - Add service: name, category (Recovery/Wellness/Nutrition/Assessment/Other), description, price, duration
  - List active services with delete button
  - `upsell_services` table CRUD

## 6. COACH CERTIFICATIONS
**Python has, Flutter MISSING:**
- `_build_cert_manager()` — Certification manager widget:
  - Add/remove certifications (e.g. "NSCA-CSCS")
  - Scrollable list with delete buttons
  - Stored as JSON array in `certifications` column

## 7. EXPORT SYSTEM
**Python has, Flutter MISSING:**
- `_export_bar()` — Export bar widget on every data screen
- `Export.excel()` — Full Excel export:
  - Title header, KPIs, styled table with colored headers
  - Uses openpyxl with custom fonts/fills
- `Export.pdf()` — PDF export:
  - Title, date, KPIs, table with styled headers
  - Uses fpdf2
- `Export.html()` — HTML export:
  - Dark-themed standalone HTML file
  - KPI cards + data table
- File save dialogs for each format

## 8. BACKUP & RESTORE
**Python has, Flutter MISSING:**
- `_dlg_backup_create()` — Create encrypted backup:
  - Password + confirm fields
  - AES-256 CTR encryption
  - PBKDF2 key derivation (100k iterations)
  - HMAC-SHA256 integrity verification
  - zlib compression
  - Custom `.fcbkp` file format
  - File save dialog
- `_dlg_backup_restore()` — Restore from backup:
  - File browse dialog
  - Password verification
  - Database replacement + app restart
- `BackupMgr` class with magic bytes, version, salt, IV, MAC

## 9. EMAIL SYSTEM (Enhanced)
**Python has, Flutter MISSING (partially implemented):**
- `_dlg_custom_report()` — Custom date-range reports:
  - Report type selector (revenue/members/coaches/purchases)
  - Date range picker (from/to)
  - Recipient checkboxes
  - Builds custom HTML with filtered data + purchase table
- `_dlg_send_now()` — Quick send dialog
- `_test_email()` — SMTP connection test
- `build_custom_report()` — Date-range filtered HTML report
- `build_report()` — Standard report builder
- `Scheduler` class — Background email scheduler:
  - Checks every 60 seconds
  - Daily/weekly/monthly frequency
  - Day-of-week / day-of-month support
  - Prevents duplicate sends within 1 hour
  - Logs sent/failed to `email_log`

## 10. MEMBER MANAGEMENT (Enhanced)
**Python has, Flutter MISSING:**
- Edit member dialog with pre-filled fields
- Training categories from DB (`training_categories` table) with checkbox selection
- Activate/Deactivate toggle buttons
- Category display in member table
- Member notes field

## 11. COACH MANAGEMENT (Enhanced)
**Python has, Flutter MISSING:**
- Card-based coach display (avatar initials, rating, clients)
- Edit coach dialog with certification manager
- Rating field (0-5)
- Specialization field

## 12. SUBSCRIPTION PLANS (Enhanced)
**Python has, Flutter MISSING:**
- Plan cards with colored borders (per plan)
- Feature list display (parsed from JSON)
- Edit plan dialog (name, type, price, duration, features)

## 13. SECURITY SCREEN (Enhanced)
**Python has, Flutter MISSING:**
- Database size display (`os.path.getsize`)
- AES-256 / TLS 1.3 / RBAC status indicators
- Backup & Restore section
- Audit log table (last 20 entries)
- Role-based access (admin only sees audit log)

## 14. ACCESS CONTROL (Enhanced)
**Python has, Flutter MISSING:**
- Role cards from DB (`roles` table) with colored borders
- Permission list per role (parsed from JSON)
- Role descriptions

## 15. USER MANAGEMENT (Enhanced)
**Python has, Flutter MISSING:**
- Edit user dialog (name, email, role, password change)
- Toggle active/inactive
- Role options: super_admin, admin, operator, branch_manager, coach, front_desk, staff

## 16. DASHBOARD (Enhanced)
**Python has, Flutter MISSING:**
- License status display in sidebar
- Currency badge in sidebar (`Prices in GYD (G$)`)
- Branch filter dropdown in toolbar

## 17. SCHEDULE (Enhanced)
**Python has, Flutter MISSING:**
- Real data structure (time × day grid)
- Export bar for schedule data

## 18. AI INSIGHTS (Enhanced)
**Python has, Flutter MISSING:**
- Insight cards with color-coded left border
- Confidence percentage display
- Model performance progress bars

---

## PRIORITY ORDER (Recommended)

| Priority | Feature | Effort |
|----------|---------|--------|
| P0 | Payment methods + payments table | Medium |
| P0 | Member ID card + QR code | Medium |
| P0 | Purchase barcode label | Medium |
| P0 | Export system (Excel/PDF/HTML) | Large |
| P1 | Barcode scanner panel + device detection | Large |
| P1 | Backup & restore (AES-256) | Large |
| P1 | Email custom reports + scheduler | Medium |
| P1 | Coach certifications manager | Small |
| P2 | Upsell services management | Small |
| P2 | Member edit + activate/deactivate | Medium |
| P2 | Coach card display + edit | Medium |
| P2 | Subscription plan cards + edit | Medium |
| P3 | Enhanced security screen | Small |
| P3 | Enhanced access control | Small |
| P3 | Enhanced user management | Small |
| P3 | AI insight cards + progress bars | Small |
