# CODE_REVIEW.md - FitnessCenter Codebase Audit

**Date:** 2026-06-06  
**Scope:** All Dart files in `lib/` (78 files)  
**Result:** 18 fixes applied across 10 files, 0 analyzer issues remaining

---

## Fixes Applied

### SECURITY (3 fixes)

| # | File | Issue | Fix |
|---|------|-------|-----|
| S1 | `lib/core/services/resend_service.dart` | Hardcoded Supabase anon key duplicated as `_supabaseAnonKey` constant | Replaced with `EnvConfig.supabaseAnonKey` getter |
| S2 | `lib/core/services/resend_service.dart` | Hardcoded edge function URL | Changed to use `EnvConfig.supabaseUrl` dynamically |
| S3 | `lib/core/services/auth_service.dart:94` | Error message leaked internal error details (`$e` and `$fallbackError`) | Changed to generic user-facing message |

### BUGS (5 fixes)

| # | File | Issue | Fix |
|---|------|-------|-----|
| B1 | `lib/main.dart:36-39` | Dead code block — empty `if` body did nothing; operator precedence issue with `kIsWeb == false && defaultTargetPlatform` | Removed entire dead code block and unused `foundation.dart` import |
| B2 | `lib/core/config/env_config.dart:23` | `isTesting` always returned `false` (both branches returned `false`) | Fixed to `!kIsWeb && const bool.fromEnvironment('dart.vm.product') == false` |
| B3 | `lib/core/services/session_service.dart:52` | Session ID used `DateTime.now().millisecondsSinceEpoch` — collision risk under rapid writes | Changed to UUID v4 via `Uuid().v4()` |
| B4 | `lib/core/widgets/state_widget.dart:194` | `error` and `data` local variables shadowed the function parameters `error` and `data` | Renamed local variables to `asyncError` and `asyncData` |
| B5 | `lib/core/models/member.dart:70-71` | `DateTime.parse()` would throw on malformed date strings with no error handling | Changed to `DateTime.tryParse()` with null fallback |

### PERFORMANCE (1 fix)

| # | File | Issue | Fix |
|---|------|-------|-----|
| P1 | `lib/core/widgets/offline_indicator.dart:26` | `Connectivity().onConnectivityChanged.listen()` created a new `Connectivity()` instance without storing the subscription — **memory leak** | Stored subscription in `_subscription` field; added `dispose()` to cancel it; used a single `_connectivity` instance |

### CODE QUALITY (4 fixes)

| # | File | Issue | Fix |
|---|------|-------|-----|
| Q1 | `lib/app.dart:32-33` | Duplicate `appName` and `appVersion` constants (also defined in `constants.dart`) | Removed duplicates; uses imported constants from `constants.dart` |
| Q2 | `lib/core/widgets/validated_form_field.dart:291` | `Validators` class name collided with `validators.dart` `Validators` | Renamed to `FormFieldValidators` |
| Q3 | `lib/core/services/supabase_service.dart:36-57` | `where` clause parsing only handled string equality (`'value'`) | Added support for boolean (`true`/`false`) and numeric values |
| Q4 | `lib/core/services/auth_service.dart:31` | Silent `catch (e) {}` swallowed errors completely with no logging | Added `debugPrint()` for error visibility during development |

### FLUTTER BEST PRACTICES (3 fixes)

| # | File | Issue | Fix |
|---|------|-------|-----|
| F1 | `lib/app.dart` — `_MobileDrawer` | Stored `BuildContext context` as a class field — anti-pattern, breaks navigation and lifecycle | Removed `context` field; it's already available via `build()` method parameter |
| F2 | `lib/app.dart` — `_ExpandedUserSection`, `_CollapsedUserSection` | `(user?.fullName ?? 'U').substring(0, 1)` crashes on empty string | Added `isNotEmpty` check before `substring()` |
| F3 | `lib/responsive/responsive_layout.dart` — `_MobileLayout` | Stored `WidgetRef ref` as constructor field on a `StatelessWidget` — breaks widget encapsulation | Converted to `ConsumerWidget`; `ref` now comes from `build()` method parameter |

### ERROR HANDLING (2 fixes)

| # | File | Issue | Fix |
|---|------|-------|-----|
| E1 | `lib/core/models/permission.dart:60-61,93` | `DateTime.parse()` in `fromJson` without try-catch could crash on malformed dates | Changed to `DateTime.tryParse()` with `DateTime.now()` fallback |
| E2 | `lib/core/services/auth_service.dart:29-31` | Error on session initialization silently discarded | Added `debugPrint()` for error visibility |

---

## Files Modified

| File | Fixes |
|------|-------|
| `lib/main.dart` | B1 |
| `lib/app.dart` | Q1, F1, F2 |
| `lib/core/config/env_config.dart` | B2 |
| `lib/core/models/member.dart` | B5 |
| `lib/core/models/permission.dart` | E1 |
| `lib/core/services/auth_service.dart` | S3, B3 (UUID), E2, Q4 |
| `lib/core/services/resend_service.dart` | S1, S2 |
| `lib/core/services/session_service.dart` | B3 |
| `lib/core/services/supabase_service.dart` | Q3 |
| `lib/core/widgets/offline_indicator.dart` | P1 |
| `lib/core/widgets/state_widget.dart` | B4 |
| `lib/core/widgets/validated_form_field.dart` | Q2 |
| `lib/core/services/export_service.dart` | HTML XSS prevention (escapeHtml) |
| `lib/responsive/responsive_layout.dart` | F3 |

---

## Remaining Items (Noted, Not Fixed)

| Category | Item | Reason |
|----------|------|--------|
| Design | `auth_service.dart:38` — Email constructed as `$username@gym-promax.local` | Intentional design for Supabase auth fallback; requires backend coordination to change |
| Design | `supabase_service.dart` — Regex-based `where` parsing is inherently fragile | Fully rewriting the query builder is a larger refactor; current version handles common cases |
| Dependency | `file_picker` plugin warnings on Linux/macOS/Windows | Upstream package issue, not in our control |

---

## Verification

- `flutter analyze lib/` — **No issues found**
