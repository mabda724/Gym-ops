# Gym Pro Max - خريطة البرنامج الكاملة

> **الإصدار:** v1.48 · **التاريخ:** 2026-06-05 · **النوع:** Flutter (Desktop + Mobile) · **Backend:** Supabase

---

## 1. الشاشات الـ 13 اللي ظاهرة في الـ Sidebar

| #   | الشاشة              | الـ Key         | الملف                                                  | الوظائف الأساسية اللي بتعملها                                                                                                                                                                  | الحالة            |
| --- | ------------------- | --------------- | ------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------- |
| 1   | **Dashboard**       | `dashboard`     | `lib/features/dashboard/dashboard_screen.dart`         | 4 KPIs (Active Members, Coaches, Revenue, License) + 4 Charts (Revenue Trend, By Branch, Member Status, Top Categories) + جدول آخر 8 عمليات شراء + فلتر بالفرع                                       | ✅ شغال           |
| 2   | **Members**          | `members`       | `lib/features/members/members_screen.dart`             | 4 KPIs (Total/Active/Inactive/QR) + جدول الأعضاء + فلتر بالفرع + CRUD (Add/Edit/Deactivate/Activate) + **ID Card** + **QR Code** (QR-Flutter) + **Export** (Excel/PDF/HTML)                          | ✅ شغال           |
| 3   | **Subscriptions**   | `subscriptions` | `lib/features/subscriptions/subscriptions_screen.dart` | 4 KPIs (Plans/Monthly/Annual/Pricing) + **بطاقات** للخطط (مش جدول) + CRUD (Add/Edit Plan) + اختيار Features متعددة لكل خطة                                                                    | ✅ شغال           |
| 4   | **Coaches**         | `coaches`       | `lib/features/coaches/coaches_screen.dart`             | جدول المدربين + KPIs + CRUD (Add/Edit) + إدارة الـ Certifications + تقييم (Rating/Sessions/Clients) + فلتر                                                                                       | ✅ شغال           |
| 5   | **Schedule**        | `schedule`      | `lib/features/schedule/schedule_screen.dart`           | جدول حصص التدريب + CRUD (Add/Edit/Delete Session) + Coach/Class/Day/Time/Duration/Capacity/Enrolled                                                                                              | ✅ شغال           |
| 6   | **Purchases**       | `purchases`     | `lib/features/purchases/purchases_screen.dart`         | 4 KPIs (Revenue/Items/Cash/Card) + **Barcode Scanner Panel** (lookup by code) + جدول + CRUD (New Sale/Edit/Barcode label/Upsell services) + **Payment Method** (Cash/Credit Card) + Export              | ✅ شغال           |
| 7   | **Analytics**       | `analytics`     | `lib/features/analytics/analytics_screen.dart`         | 8 KPIs (Members/Revenue/Transactions/Avg Spend/Coaches/Avg Rating/Premium/Standard) + Charts (Segments/Branch/Training Categories) + Member Summary Table                                          | ✅ شغال           |
| 8   | **AI Insights**     | `insights`      | `lib/features/insights/insights_screen.dart`           | 4 KPIs (Insights/Actioned/Saved/Revenue) + Active Insights Cards + Model Performance (Accuracy/Precision/Recall)                                                                                 | 🟡 Hardcoded Data |
| 9   | **Users**           | `users`         | `lib/features/users/users_screen.dart`                 | 4 KPIs (Users/Active/Admins/Operators) + جدول + CRUD (Add/Edit) + Toggle Active + إدارة كلمات السر (SHA-256)                                                                                    | ✅ شغال           |
| 10  | **License**         | `licensing`     | `lib/features/licensing/licensing_screen.dart`         | عرض License نشط + History (جدول كل الـ Licenses)                                                                                                                                              | ✅ شغال           |
| 11  | **Access Control**  | `access`        | `lib/features/access_control/access_screen.dart`       | 3 KPIs (Roles/Staff/Branches) + Role Definitions (Permissions list)                                                                                                                            | ✅ شغال           |
| 12  | **Security**        | `security`      | `lib/features/security/security_screen.dart`           | 3 KPIs (Encryption/TLS/Audit) + Security Features List + Backup Dialog + **Audit Log** table                                                                                                    | ✅ شغال           |
| 13  | **Email Reports**   | `email`         | `lib/features/email/email_screen.dart`                 | 3 KPIs (Recipients/Schedules/Sent) + Gmail SMTP Config + Add Recipient + Schedule Report + Send Now + Log + Resend Edge Function                                                                  | ✅ شغال           |
| 14  | **Login**           | —               | `lib/features/auth/login_screen.dart`                  | Split-screen / Compact layout + animated orbs/particles + Username/Password + error states + theme toggle                                                                                       | ✅ شغال           |

---

## 2. الـ Core Services (الطبقة الخلفية)

| الخدمة                 | الملف                                          | الوظائف                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
| ---------------------- | ---------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **SupabaseService**    | `lib/core/services/supabase_service.dart`      | 47 method: Auth, Audit, Generic CRUD (all/count/add/upd/rm)، Members (all/next ID)، Purchases (all/next barcode)، Coaches، Subscriptions، Licenses (active/all/create/update)، Users، Email (Config/Recipients/Schedules/Log)، Config (get/set)، Roles، Training Categories، Upsell Services، **Lookup Code** (FCP/FC)، **Generate Key**، **Payments**، **Schedule CRUD**، **Analytics stats**، **Table counts**                                                                                            |
| **AuthService**        | `lib/core/services/auth_service.dart`          | login (SHA-256)، logout + audit، change password، refresh session                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| **CacheService**       | `lib/core/services/cache_service.dart`         | Hive-based cache + TTL + get/set/contains/remove/clear/clearExpired + **Typed helpers** (cacheMembers/cachePurchases)                                                                                                                                                                                                                                                                                                                                                                                  |
| **ExportService**      | `lib/core/services/export_service.dart`        | exportHtml, exportCsv, saveToFile (singleton)                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| **ResendService**      | `lib/core/services/resend_service.dart`        | sendEmail (Gmail SMTP via Edge Function) + ResendResult                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| **send-email Edge Fn** | `supabase/functions/send-email/index.ts`      | Deno.serve + SMTP TLS handshake to Gmail (port 465) + MIME multipart/alternative                                                                                                                                                                                                                                                                                                                                                                                                                      |

---

## 3. الـ Data Models

| الـ Model             | الملف                | الـ Fields                                                                                                                                                  |
| --------------------- | -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Member**            | `models/member.dart` | id, systemId, firstName, lastName, email, phone, branch, coachId, subscriptionPlan, status, joinDate, lastVisit, notes, createdAt, trainingCategory + fullName/initials |
| **Coach**             | `models/coach.dart`  | id, firstName, lastName, email, phone, specialization, certifications, branch, rating, sessionsPerWeek, clientCount, status, createdAt + fullName/initials |
| **Purchase**          | `models/purchase.dart` | id, memberId, memberName, itemName, category, amount, quantity, branch, purchasedAt, paymentMethod, barcode, sellerName, purchaseTime               |
| **SubscriptionPlan**  | `models/models.dart` | id, name, type, price, durationMonths, features, isActive                                                                                                |
| **License**           | `models/models.dart` | id, licenseKey, licenseType, organization, branchesAllowed, issuedAt, expiresAt, isTrial, status, graceDays, createdBy, notes                       |
| **AppUser**           | `models/models.dart` | id, username, passwordHash, role, fullName, email, branch, createdAt, lastLogin, isActive + isAdmin                                                       |
| **EmailConfig**       | `models/models.dart` | id, smtpServer, smtpPort, username, passwordEnc, fromEmail, fromName, useTls                                                                              |
| **ScheduleSession**   | `models/models.dart` | id, coachName, className, dayOfWeek, startTime, durationMinutes, branch, capacity, enrolled, status                                                     |
| **AuditLog**          | `models/models.dart` | id, userId, action, details, timestamp                                                                                                                   |

---

## 4. الـ Shared Widgets (المكونات المشتركة)

| الـ Widget             | الملف                                       | الوظيفة                                                                              |
| --------------------- | ------------------------------------------- | ------------------------------------------------------------------------------------ |
| **KpiCard**           | `core/widgets/kpi_card.dart`                | بطاقة KPI مع title/value/subtitle/color/icon (optional gradient)                    |
| **AppTable**          | `core/widgets/app_table.dart`               | جدول قابل للتخصيص (columns/rows/maxRows/selectedRow/onRowTap)                        |
| **SectionHeader**     | `core/widgets/section_header.dart`          | عنوان قسم مع icon + trailing slot                                                    |
| **ExportBar**         | `core/widgets/export_bar.dart`              | 3 أزرار (Excel/PDF/HTML)                                                              |
| **AppActionChip**     | `core/widgets/app_action_chip.dart`         | Chip مع label + icon + color + onTap                                                 |
| **AppFormFields**     | `core/widgets/app_form_fields.dart`         | حقول فورم موحدة                                                                       |
| **ErrorBoundary**     | `core/widgets/error_boundary.dart`          | (موجود لكن مش مربوط) — Error boundary widget                                         |
| **LoadingSkeleton**   | `core/widgets/loading_skeleton.dart`        | (موجود) — Skeleton placeholder                                                        |
| **SearchOverlay**     | `core/widgets/search_overlay.dart`          | Modal بحث + اختصار Ctrl+K                                                             |
| **MobileBottomNav**   | `core/widgets/mobile_bottom_nav.dart`       | Bottom navigation للموبايل                                                             |
| **ResponsiveLayout**  | `responsive/responsive_layout.dart`         | يتبدل بين _DesktopLayout و _MobileLayout على عرض < 768                              |

---

## 5. الـ State Management (Riverpod Providers)

`lib/core/providers.dart`:

| Provider                     | النوع             | الوظيفة                                                            |
| ---------------------------- | ----------------- | ------------------------------------------------------------------ |
| `currentUserProvider`        | StateProvider     | المستخدم الحالي                                                    |
| `isDarkProvider`             | StateProvider     | وضع الـ Theme                                                      |
| `currentPageProvider`        | StateProvider     | الـ Tab النشطة في الـ Sidebar                                      |
| `selectedBranchProvider`     | StateProvider     | الفرع المختار في الـ Filters                                       |
| `isAuthenticatedProvider`    | Provider          | Boolean: in?                                                       |
| `isAdminProvider`            | Provider          | Boolean: admin?                                                    |
| `membersProvider`            | FutureProvider    | List<Member> + refresh()                                           |
| `purchasesProvider`          | FutureProvider    | List<Purchase> + refresh()                                         |
| `coachesProvider`            | FutureProvider    | List<Coach> + refresh()                                            |
| `subscriptionsProvider`      | FutureProvider    | List<SubscriptionPlan> + refresh()                                 |
| `licensesProvider`           | FutureProvider    | List<License> + refresh()                                          |
| `activeLicenseProvider`      | FutureProvider    | License? (latest active) + refresh()                               |
| `usersProvider`              | FutureProvider    | List<AppUser> + refresh()                                          |
| `emailConfigProvider`        | FutureProvider    | EmailConfig? + refresh()                                           |
| `emailRecipientsProvider`    | FutureProvider    | List + refresh()                                                   |
| `emailSchedulesProvider`     | FutureProvider    | List + refresh()                                                   |
| `emailLogProvider`           | FutureProvider    | List + refresh()                                                   |
| `auditLogsProvider`          | FutureProvider    | List<AuditLog>                                                     |
| `rolesProvider`              | FutureProvider    | List<Map>                                                          |
| `trainingCategoriesProvider` | FutureProvider    | List<Map>                                                          |
| `scheduleProvider`           | FutureProvider    | List<ScheduleSession> + refresh()                                  |
| `analyticsStatsProvider`     | FutureProvider    | Map<String, dynamic> + refresh()                                   |
| `authActionsProvider`        | Provider          | AuthService singleton                                              |

---

## 6. الـ Theme & Config

| العنصر                 | الملف                          | الوظيفة                                                                                  |
| ---------------------- | ------------------------------ | ---------------------------------------------------------------------------------------- |
| **AppColors**          | `core/config/theme.dart`       | Dark/Light palette (surfaces/borders/text) + Emerald accent + Gradients + Shadows        |
| **AppMotion**          | `core/config/theme.dart`       | instant/fast/normal/slow/entrance durations + easing curves                             |
| **AppSpacing**         | `core/config/theme.dart`       | 4pt base: xs/sm/md/base/lg/xl/xxl/xxxl/huge/massive                                     |
| **AppTheme.dark()**    | `core/config/theme.dart`       | ThemeData factory (dark)                                                                 |
| **AppTheme.light()**   | `core/config/theme.dart`       | ThemeData factory (light)                                                                |
| **EnvConfig**          | `core/config/env_config.dart`  | Supabase URL/Anon Key via --dart-define (throws if missing)                              |
| **Constants**          | `core/config/constants.dart`   | appName, appVersion, currencySymbol/code, branches, navItems, navSections, adminNavKeys |

---

## 7. الـ Infrastructure / Cross-Cutting

| الميزة                        | الحالة / التفاصيل                                                                                                                                          |
| ----------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Authentication**            | Username/Password (SHA-256) — لا يوجد session management، لا password reset، لا 2FA                                                                       |
| **Branching (4 فروع)**        | Hardcoded: Downtown HQ, Westside Club, Northgate Arena, Harbor Point                                                                                       |
| **Currency**                  | GYD (G$)                                                                                                                                                   |
| **Search (Ctrl+K)**           | ✅ Global search overlay مع keyboard shortcut                                                                                                              |
| **Theme (Dark/Light)**        | ✅ Persistent (SharedPreferences)                                                                                                                          |
| **Responsive**                | ✅ Desktop sidebar + mobile drawer + bottom nav (breakpoint 768)                                                                                            |
| **Export (Excel/PDF/HTML)**   | 🟡 يطبع بس، مش بيحفظ ملفات فعلاً (`exportHtml` و `exportCsv` في `ExportService` بيـ debugPrint بس)                                                       |
| **Internationalization**      | ❌ English only                                                                                                                                            |
| **Offline/Cache**             | 🟡 CacheService موجود لكن مش مربوط بأي FutureProvider                                                                                                     |
| **Backup**                    | 🟡 Dialog موجود بس الـ onPressed مش بيعمل حاجة فعلية                                                                                                       |
| **Restore**                   | ❌ Disabled button فقط                                                                                                                                     |
| **PDF Generation**            | ❌ `pdf` package مثبت بس مش مستخدم                                                                                                                        |
| **Excel Generation**          | ❌ `syncfusion_flutter_xlsio` مثبت بس مش مستخدم                                                                                                            |
| **Image Picker**              | ❌ مثبت بس مش مستخدم                                                                                                                                       |
| **Permission Handler**        | ❌ مثبت بس مش مستخدم (للـ Camera scanner)                                                                                                                  |
| **Connectivity**              | ❌ مثبت بس مش مستخدم (offline detection)                                                                                                                   |
| **Barcode Scanner (Camera)**  | ❌ `mobile_scanner` مثبت بس الـ feature بتستخدم TextField manual input بدل الكاميرا                                                                        |
| **Camera/Gallery**            | ❌ `image_picker` مثبت، Member screen ممكن تاخد صور                                                                                                        |
| **Local Notifications**       | ❌ `flutter_local_notifications` مش مثبت أصلاً (موجود في التوصيات)                                                                                          |
| **CSV Export**                | 🟡 `csv` package مثبت، `exportCsv` بتـ debugPrint                                                                                                          |
| **share_plus**                | ❌ مثبت بس مش مستخدم                                                                                                                                       |
| **url_launcher**              | ❌ مثبت بس مش مستخدم                                                                                                                                       |
| **Animations**                | 🟡 `flutter_animate` مثبت، Login screen فيها custom painters بس باقي الشاشات بـ Transitions افتراضية                                                       |
| **Localization (i18n)**       | ❌ `easy_localization` مش مثبت                                                                                                                             |
| **Analytics/AI Real**         | 🟡 كل البيانات hardcoded، مش متربوط بـ Edge Function أو ML model                                                                                          |

---

## 8. ملخص سريع للأرقام

| الفئة                                 | العدد       |
| ------------------------------------- | ----------- |
| الشاشات                               | 14 (13 في Sidebar + Login) |
| الـ Services                           | 5           |
| الـ Models                             | 9           |
| الـ Shared Widgets                    | 11          |
| الـ Riverpod Providers                | 24          |
| الـ Packages المستخدمة فعلاً          | 18 / 30     |
| ملفات الاختبار الموجودة               | 3 (50 test) |
| الـ Edge Functions                     | 1 (send-email) |
| الـ Branches                           | 4 (hardcoded) |
| الثوابت اللي اتعملها Audit           | 12 (10 manual-only + 2 auto-fixed) |

---

## 9. ترتيب الأولويات للتطوير

| الأولوية | البند                              | السبب                                                                                |
| -------- | ---------------------------------- | ------------------------------------------------------------------------------------ |
| 🔴 P0    | Authentication حقيقي (Supabase Auth)| الفحص الأمني الأكبر الموجود                                    |
| 🔴 P0    | Camera Barcode Scanner             | `mobile_scanner` موجود بس مش متفعّل                                            |
| 🔴 P0    | Export يحفظ ملفات فعلاً            | الموجود debugPrint فقط — UX كاذب                                                |
| 🟠 P1    | Real-time Analytics                | Charts + KPIs متربوطة بداتا حقيقية فعلاً، بس Insights hardcoded                   |
| 🟠 P1    | Member photos                      | `image_picker` موجود                                                                |
| 🟠 P1    | Form validation شاملة              | `validators.dart` موجود (49 test) بس مش مربوط بكل الـ forms                       |
| 🟠 P1    | Empty/Loading/Error states         | `loading_skeleton.dart` و `error_boundary.dart` موجودين بس مش مربوطين            |
| 🟡 P2    | Offline mode (Hive cache)          | `cacheService` موجود بس الـ providers مش بتقرأ منه                                |
| 🟡 P2    | PDF/Excel export حقيقي             | Packages مثبتة                                                                       |
| 🟡 P2    | i18n (Arabic/English)              | Constants بالعربي غايبين                                                             |
| 🟢 P3    | Push notifications                 | Package مش مثبت                                                                      |
| 🟢 P3    | Attendance (check-in/out)          | جدول `audit_log` موجود بس مفيش UI                                                  |
| 🟢 P3    | Multi-branch analytics             | Branch filter موجود بس الـ aggregation مش متربوط                                  |
| 🟢 P3    | Inventory system                   | جدول `upsell_services` موجود                                                       |
| 🟢 P3    | WhatsApp/SMS integration           | لا يوجد أي package مثبت                                                            |

---

*تم إعداده بواسطة OpenCode · 2026-06-05*
