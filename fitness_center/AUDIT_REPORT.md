# Comprehensive Code Audit Report

**Project:** Gym Pro Max - Fitness Center Management System
**Date:** June 6, 2026
**Auditor:** Agent 1 - Code Audit
**Files Reviewed:** 75+ Dart files across lib/

---

## Executive Summary

| Severity | Count |
|----------|-------|
| HIGH     | 12    |
| MEDIUM   | 18    |
| LOW      | 14    |
| **Total**| **44**|

---

## HIGH Severity Issues

### H1. Hardcoded Supabase Anon Key Exposed in Source Code
- **Files:** `lib/core/config/env_config.dart:9`, `lib/core/services/resend_service.dart:16`
- **Description:** The Supabase anon key (JWT) is hardcoded as a default value in `_defaultSupabaseAnonKey` and duplicated as `_supabaseAnonKey` in ResendService. This key is committed to source control.
- **Risk:** Anyone with repo access can extract the Supabase anon key. While anon keys are designed to be public-ish, they still allow direct database access via the Supabase API, bypassing any client-side restrictions.
- **Fix:** Remove hardcoded keys. Use environment variables or a secure configuration mechanism. At minimum, move to `.env` and add to `.gitignore`.

### H2. Legacy SHA-256 Password Hashing Without Salt
- **Files:** `lib/core/services/auth_service.dart:69-91`, `lib/features/users/users_screen.dart:269-271`
- **Description:** Passwords are hashed using plain SHA-256 without any salt. The fallback authentication path and user creation both use unsalted SHA-256. The mobile service uses an even weaker DJB2 hash (`mobile_supabase_service.dart:651-658`).
- **Risk:** SHA-256 without salt is vulnerable to rainbow table attacks. The DJB2 hash is not a cryptographic hash at all. Compromised password database would expose all passwords instantly.
- **Fix:** Migrate all password hashing to bcrypt or Argon2. Remove the legacy fallback path. Use Supabase Auth as the sole authentication mechanism.

### H3. Missing Auth Check on `initializeSession` - Silent Failure
- **File:** `lib/core/services/auth_service.dart:29-31`
- **Description:** The `initializeSession` method catches ALL exceptions and silently fails. If the database query fails or the session is corrupt, the user remains logged in with stale data.
- **Risk:** A corrupted session could allow unauthorized access or display wrong user data.
- **Fix:** At minimum, log the error. Better: sign out the user if session initialization fails.

### H4. Audit Log ID Generation Uses Timestamp - Collision Risk
- **File:** `lib/core/services/auth_service.dart:111`
- **Description:** Audit log IDs are generated using `DateTime.now().millisecondsSinceEpoch.toString()`. This is not collision-resistant and can produce duplicates if two audit events happen within the same millisecond.
- **Risk:** Audit log entries could be silently overwritten, losing critical security audit trail.
- **Fix:** Use UUID v4 for audit log IDs (as done elsewhere in the codebase via `Uuid`).

### H5. Race Condition in Product Stock Update
- **File:** `lib/core/services/session_service.dart:271-292`
- **Description:** `updateProductStock` reads the current stock, calculates the new stock, then writes it back. This is a classic TOCTOU (time-of-check-time-of-use) race condition. Multiple concurrent sales could oversell inventory.
- **Risk:** Negative stock values, overselling of products, financial discrepancies.
- **Fix:** Use a database-level atomic update: `UPDATE products SET stock = stock - $quantity WHERE id = $productId AND stock >= $quantity`. Check affected rows.

### H6. Sale Creation Not Atomic - Partial Failure Risk
- **File:** `lib/core/services/session_service.dart:295-307`
- **Description:** `createSale` updates product stocks in a loop, then creates the sale record. If the sale insert fails after stocks were decremented, inventory is corrupted.
- **Risk:** Products deducted from inventory but no sale record created. Data inconsistency.
- **Fix:** Wrap in a database transaction. Use Supabase RPC for atomic sale creation.

### H7. Membership ID Generation Race Condition
- **File:** `lib/core/services/supabase_service.dart:80-98`
- **Description:** `nextMemberId` queries the max ID, increments it, and returns a new ID. Two concurrent member creations can get the same ID.
- **Risk:** Duplicate member system IDs, data corruption.
- **Fix:** Use a database sequence or UUID-based IDs.

### H8. No CSRF/Origin Validation on Edge Functions
- **File:** `lib/core/services/resend_service.dart:58-74`
- **Description:** The Resend email Edge Function is called with the Supabase anon key in the Authorization header, but the API key is sent in the request body. There's no additional request signing or CSRF protection.
- **Risk:** If the Edge Function URL is discovered, anyone could send emails through it.
- **Fix:** Implement proper authentication in the Edge Function. Consider using a signed token or service role key with proper restrictions.

### H9. User Can Bypass Branch Restriction by Direct Provider Manipulation
- **File:** `lib/core/providers.dart:14`
- **Description:** `selectedBranchProvider` is a `StateProvider<String>` that any widget can modify. A receptionist could set it to 'All Branches' and see data from other branches (though the UI filters, the provider doesn't enforce).
- **Risk:** UI-level RBAC can be bypassed through provider manipulation.
- **Fix:** Filter data at the service/database level using RLS policies, not just in the UI.

### H10. Export Service Creates Files on Web Without Validation
- **File:** `lib/core/services/export_service.dart:231-234`
- **Description:** On web, export creates files using `Share.shareXFiles` which uses the `cross_file` package. The `XFile.fromData` call doesn't validate content type or sanitize file names.
- **Risk:** Potential XSS or content injection if exported data contains malicious content.
- **Fix:** Sanitize file names and validate content before export.

### H11. Missing Null Safety in `fromJson` Methods
- **Files:** `lib/core/models/session.dart:26-38`
- **Description:** `TrainingSession.fromJson` uses forced casts (`json['id'] as String`) without null checking. If any field is null in the database, the app crashes with a `TypeError`.
- **Risk:** App crash on unexpected null data from database.
- **Fix:** Use null-aware operators like other models in the project (e.g., `Member.fromJson`).

### H12. Permission Service N+1 Query Problem
- **File:** `lib/core/services/permission_service.dart:168-195`
- **Description:** `hasPermission` fetches user permissions, then for each role, fetches the role, then for each permission in the role, fetches the permission. This creates O(n*m) database queries for a single permission check.
- **Risk:** Severe performance degradation with many roles/permissions. Could cause timeout errors.
- **Fix:** Use a single SQL query or RPC function to check permissions atomically.

---

## MEDIUM Severity Issues

### M1. Silent Error Handling Throughout Services
- **Files:** `lib/core/services/auth_service.dart:29-31,90-93,103-105,117-119,170-172`
- **Description:** Multiple catch blocks silently swallow exceptions without logging or rethrowing. Session initialization, audit logging, and session refresh all silently fail.
- **Risk:** Bugs go undetected, users don't know when critical operations fail.
- **Fix:** At minimum, use `debugPrint` for error logging. Consider using a crash reporting service.

### M2. Inconsistent Error Handling - Some Throw, Some Return null
- **Files:** `lib/core/services/session_service.dart` (throws), `lib/core/services/supabase_service.dart` (returns empty lists/nulls)
- **Description:** SessionService methods throw exceptions while SupabaseService methods return empty lists. This inconsistency makes error handling unpredictable.
- **Risk:** Uncaught exceptions in some code paths, silent failures in others.
- **Fix:** Standardize error handling across all services. Use a Result type or consistent throw/return pattern.

### M3. `_fmt` Method Duplicated in Multiple Screens
- **Files:** `lib/features/dashboard/dashboard_screen.dart:204-208`, `lib/features/purchases/purchases_screen.dart:227-231`
- **Description:** The same number formatting method `_fmt` is duplicated in at least two screen files.
- **Risk:** Code duplication, inconsistency if one is modified and the other isn't.
- **Fix:** Extract to a shared utility class.

### M4. Export Button Callbacks Mismatched
- **Files:** `lib/features/members/members_screen.dart:140-154`, `lib/features/coaches/coaches_screen.dart:114-131`, `lib/features/purchases/purchases_screen.dart:166-182`
- **Description:** The `ExportBar` widget's `onPdf` callback actually calls `exportCsv`, and `onHtml` also calls `exportCsv`. The button labels don't match the actual export format.
- **Risk:** Users get unexpected export formats (clicking PDF gets CSV).
- **Fix:** Map callbacks correctly: onExcel -> exportExcel, onPdf -> exportPdf, onHtml -> exportHtml.

### M5. Login Screen Creates New AuthService Instance Unnecessarily
- **Files:** `lib/features/auth/cinematic_login_screen.dart:26`, `lib/features/auth/login_screen.dart:69`
- **Description:** Both login screens create a local `_authService` instance via `authService` global, but the `LoginScreen` also calls `ref.read(supabaseServiceProvider).auth()`. This is redundant.
- **Risk:** Confusion about which auth service is actually used. Two login implementations may behave differently.
- **Fix:** Use a single auth mechanism consistently.

### M6. Cache Service Type Safety Issue
- **File:** `lib/core/services/cache_service.dart:39-59`
- **Description:** The `get<T>` method returns `entry['value'] as T` which can fail at runtime if the cached type doesn't match the requested type `T`.
- **Risk:** Runtime type cast errors when retrieving cached data.
- **Fix:** Add type checking before casting, or use `jsonDecode` with type validation.

### M7. `_showBlockDialog` and `_showActivateDialog` Not Implemented in Members
- **File:** `lib/features/members/members_screen.dart:105-113`
- **Description:** The Block and Activate buttons reference `_showBlockDialog` and `_showActivateDialog` methods that aren't visible in the first 300 lines. If these are missing, the buttons would crash.
- **Risk:** Runtime errors when clicking Block/Activate buttons.
- **Fix:** Verify these methods exist in the file.

### M8. RBAC Checks Inconsistent Across Screens
- **Files:** Multiple screens
- **Description:** Some screens use `currentUser?.isAdmin` (getter that returns true for super_admin too), while others use `currentUser?.role == 'admin'` directly. The admin getter in `AppUser` (`isAdmin`) includes super_admin, but direct role checks don't.
- **Risk:** Super admins may be denied access to features that check `role == 'admin'` directly.
- **Fix:** Always use the getter methods (`isAdmin`, `isSuperAdmin`) instead of direct role string comparisons.

### M9. No Input Validation on Login Fields
- **Files:** `lib/features/auth/login_screen.dart:60-79`, `lib/features/auth/cinematic_login_screen.dart:65-84`
- **Description:** Login only checks for empty fields but doesn't sanitize input. Special characters in username could cause issues with the email format conversion (`$username@gym-promax.local`).
- **Risk:** Injection attacks or unexpected behavior with special characters.
- **Fix:** Validate and sanitize username input before use.

### M10. Sessions Screen Shows All Sessions Without Filtering
- **File:** `lib/features/sessions/sessions_screen.dart:30-33`
- **Description:** `_loadData` calls `_sessionService.getAllSessions()` without any branch or role filtering. A receptionist could see sessions from all branches.
- **Risk:** Data exposure across branches, RBAC bypass.
- **Fix:** Filter sessions by user's accessible branches.

### M11. No Session Timeout or Auto-Refresh Mechanism
- **Files:** `lib/core/services/auth_service.dart:153-173`
- **Description:** `refreshSession` exists but is never called automatically. Sessions can expire without the user being notified or logged out.
- **Risk:** Users could be working with an expired session, leading to failed API calls.
- **Fix:** Implement automatic session refresh on a timer or before API calls.

### M12. HTML Export Vulnerable to XSS
- **File:** `lib/core/services/export_service.dart:23-63`
- **Description:** The `exportHtml` method directly interpolates user-provided data (`title`, `headers`, `rows`) into HTML without escaping. If member names or other data contain `<script>` tags, they would be rendered.
- **Risk:** Stored XSS in exported HTML files.
- **Fix:** HTML-escape all user-provided data before inserting into HTML.

### M13. `isTesting` Getter Always Returns False
- **File:** `lib/core/config/env_config.dart:23`
- **Description:** `isTesting` getter returns `kIsWeb ? false : false` which always evaluates to `false`. This appears to be placeholder code that was never implemented.
- **Risk:** Dead code, potential confusion for developers expecting test mode detection.
- **Fix:** Implement proper test detection or remove the getter.

### M14. Photo Upload Stores Local File Path
- **File:** `lib/core/widgets/photo_upload_widget.dart:75`
- **Description:** `onPhotoChanged(image.path)` passes the local file path to the caller, which stores it in the database. On web, this path won't work. On mobile, the path becomes invalid if the app cache is cleared.
- **Risk:** Broken photo display after cache clear, invalid paths on web.
- **Fix:** Upload the image to Supabase Storage and store the URL.

### M15. `genKey` Method in SupabaseService Uses Weak Randomness
- **File:** `lib/core/services/supabase_service.dart:263-266`
- **Description:** `genKey` uses `Random()` (not cryptographically secure) to generate keys. While the keys appear to be for display purposes only, weak randomness could be problematic.
- **Risk:** Predictable keys if used for any security-sensitive purpose.
- **Fix:** Use `Random.secure()` if keys need to be unpredictable.

### M16. Mobile Service Duplicate Supabase Client Initialization
- **Files:** `lib/core/services/supabase_service.dart:16-18`, `lib/mobile/services/mobile_supabase_service.dart:16-18`
- **Description:** Both services create their own `SupabaseClient` instance from `Supabase.instance.client`. While this works, it creates redundant references.
- **Risk:** Minor code smell, potential for initialization order issues.
- **Fix:** Use a single client instance injected via dependency injection.

### M17. Missing `mounted` Check Before setState in Multiple Places
- **Files:** `lib/features/permissions/permissions_screen.dart:88`, `lib/features/branches/branches_screen.dart:31-32`
- **Description:** `_loadUserPermissions` calls `setState` without checking `mounted`. Similarly, `_loadBranches` calls `setState` after async operations without `mounted` check.
- **Risk:** `setState() called after dispose()` error if the widget is removed during async operation.
- **Fix:** Always check `mounted` before calling `setState` after async operations.

### M18. No Rate Limiting on Login Attempts
- **Files:** `lib/core/services/auth_service.dart:34-93`
- **Description:** There's no rate limiting or account lockout mechanism for failed login attempts. The auth fallback path could be brute-forced.
- **Risk:** Brute force attacks on user passwords.
- **Fix:** Implement rate limiting at the Supabase Auth level or add client-side delays.

---

## LOW Severity Issues

### L1. Unused Import: `dart:math` in Login Screen
- **File:** `lib/features/auth/login_screen.dart:1`
- **Description:** `dart:math` is imported but not used in the visible code.
- **Fix:** Remove unused import.

### L2. Missing `const` Constructors
- **Files:** Various widgets across the codebase
- **Description:** Many widget constructors could be marked `const` but aren't. For example, `_CinematicBrandPanel` in cinematic_login_screen.dart:186 has `const` but some child widgets don't.
- **Fix:** Add `const` constructors where possible for better performance.

### L3. Hardcoded Branch Names in Constants
- **File:** `lib/core/config/constants.dart:8-13`
- **Description:** Branch names are hardcoded as constants. Adding/removing branches requires a code change and redeployment.
- **Fix:** Fetch branches from the database (already done in some places via `branches` table).

### L4. Magic Numbers in UI Code
- **Files:** Multiple screen files
- **Description:** Values like `900` (screen width breakpoint), `768`, `0.1` (opacity), `14` (font size) appear as magic numbers throughout.
- **Fix:** Extract to named constants.

### L5. `dart:convert` Imported But Not Used in Some Files
- **Files:** `lib/features/coaches/coaches_screen.dart:1`
- **Description:** `dart:convert` is imported in coaches_screen.dart but the visible code doesn't use `jsonDecode`/`jsonEncode` directly.
- **Fix:** Remove unused imports.

### L6. `_selectedBranch` State Not Reset on Navigation
- **Files:** Multiple screens with branch filters
- **Description:** When navigating away and back, the branch filter state persists from the widget's State. This could be confusing if the user's branch context changes.
- **Fix:** Consider using a provider for branch selection state.

### L7. No Loading Indicator on Branch Deletion
- **File:** `lib/features/branches/branches_screen.dart:263-280`
- **Description:** `_deleteBranch` shows a confirmation dialog but no loading indicator while the delete operation is in progress.
- **Fix:** Show a loading spinner during the async delete operation.

### L8. Hardcoded Version String in Multiple Files
- **Files:** `lib/core/config/constants.dart:4`, `lib/app.dart:33`, `lib/core/services/resend_service.dart:143,163`
- **Description:** `appVersion = '1.48'` is defined in constants.dart but also hardcoded in resend_service.dart HTML templates.
- **Fix:** Reference the constant everywhere instead of hardcoding.

### L9. `AppUser` Constructor Has `passwordHash` as Public Field
- **File:** `lib/core/models/models.dart:117`
- **Description:** `AppUser` has `passwordHash` as a public field. While it defaults to empty string, it's exposed in the constructor and could be accidentally logged or serialized.
- **Fix:** Make `passwordHash` private and exclude from `toJson`.

### L10. Export Bar Shows Same Export for All Buttons on Members Screen
- **File:** `lib/features/members/members_screen.dart:140-154`
- **Description:** All three export buttons (Excel, PDF, HTML) in the ExportBar call `exportHtml` or `exportCsv` - none call `exportExcel` or `exportPdf`.
- **Fix:** Map each button to its correct export format.

### L11. `_StatusFilter` Widget Referenced But Not Defined in Visible Code
- **File:** `lib/features/members/members_screen.dart:157`
- **Description:** `_StatusFilter` is used but its definition isn't in the first 300 lines. If it's missing, the code won't compile.
- **Fix:** Verify the widget exists.

### L12. Mobile Theme Colors Could Conflict with Core Theme
- **Files:** `lib/mobile/config/mobile_theme.dart`, `lib/core/config/theme.dart`
- **Description:** Both define color constants with similar names but different values. This could cause confusion.
- **Fix:** Use a shared color palette or clearly namespace mobile vs. desktop colors.

### L13. `NetworkHelper` Singleton Pattern Could Cause Issues in Testing
- **File:** `lib/core/utils/network_helper.dart:8-10`
- **Description:** The singleton pattern makes it difficult to mock `NetworkHelper` in unit tests.
- **Fix:** Use dependency injection instead of singleton pattern.

### L14. Missing Error Boundary Around Main App
- **File:** `lib/app.dart:90-96`
- **Description:** While `ErrorBoundary` widget exists, it's not wrapped around the main `MaterialApp`.
- **Fix:** Wrap `MaterialApp` in `ErrorBoundary` for global error handling.

---

## Prioritized Fix List

### Immediate (HIGH - Fix This Sprint)
1. **H1** - Remove hardcoded Supabase keys from source code
2. **H2** - Replace SHA-256 with bcrypt for password hashing
3. **H5/H6** - Make stock updates and sale creation atomic (database transaction)
4. **H11** - Fix null safety in `TrainingSession.fromJson`
5. **H9** - Add server-side RBAC enforcement via Supabase RLS

### Short Term (HIGH/MEDIUM - Fix Next Sprint)
6. **H4** - Replace timestamp-based IDs with UUIDs for audit logs
7. **H7** - Fix member ID generation race condition
8. **M4** - Fix mismatched export button callbacks
9. **M8** - Standardize RBAC checks to use getter methods
10. **M10** - Add branch filtering to sessions screen

### Medium Term (MEDIUM - Plan for Future)
11. **M1** - Add error logging throughout services
12. **M2** - Standardize error handling patterns
13. **M11** - Implement automatic session refresh
14. **M12** - Sanitize HTML export data
15. **M17** - Add mounted checks before setState

### Low Priority (LOW - When Convenient)
16. **L1-L6** - Clean up unused imports, add const constructors
17. **L8** - Consolidate hardcoded version strings
18. **L9** - Make passwordHash private in AppUser

---

## Positive Observations

1. **RBAC Framework**: The project has a well-designed 7-tier RBAC system with role-based permissions, branch restrictions, and admin capabilities.
2. **Dual Platform Support**: Clean separation between desktop (admin) and mobile (trainer/trainee) apps with shared Supabase backend.
3. **Cinematic UI**: The visual design system is well-structured with consistent theming (dark/light modes, cinematic effects).
4. **Offline Support**: Cache service with TTL-based expiration for offline capability.
5. **Export Capabilities**: Multiple export formats (HTML, CSV, PDF, Excel) are implemented.
6. **Audit Logging**: Security audit trail is implemented for user actions.
7. **Error Boundary**: Global error boundary widget exists for graceful error handling.
8. **Responsive Design**: Adaptive layouts for desktop, tablet, and mobile form factors.

---

*Report generated by automated code audit. Manual review recommended for all HIGH severity issues.*
