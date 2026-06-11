# Architecture Review — FitnessCenter Flutter App

**Date:** 2026-06-06  
**Reviewer:** Agent 4 — Architecture Review

---

## 1. Current Architecture Assessment

### Layer Analysis

```
┌─────────────────────────────────────────────┐
│  UI Layer (features/*/screen.dart)          │  ← Contains business logic
├─────────────────────────────────────────────┤
│  State Management (providers.dart)          │  ← Thin, uses refresh counters
├─────────────────────────────────────────────┤
│  Services (core/services/*)                 │  ← God objects, mixed concerns
├─────────────────────────────────────────────┤
│  Models (core/models/*)                     │  ← Reasonable, some inconsistencies
├─────────────────────────────────────────────┤
│  Data Source (Supabase Client)              │  ← Direct from services
└─────────────────────────────────────────────┘
```

**Actual dependency direction:**
```
UI → Service → Supabase Client
   ↗ (no repository layer)
```

### Service/Repository Pattern Compliance

| Criterion | Status | Notes |
|-----------|--------|-------|
| Repository pattern | **MISSING** | No abstraction between services and data source |
| Use case layer | **MISSING** | Business logic embedded in screens |
| Single Responsibility | **VIOLATED** | `SupabaseService` (456 lines) handles members, purchases, coaches, sessions, products, sales, schedules, analytics, config, email, licenses, users |
| Dependency Injection | **PARTIAL** | Global singletons (`authService`, `cacheService`), some Provider injection |
| Separation of Concerns | **VIOLATED** | Dashboard screen contains RBAC logic, filtering, chart data computation |

---

## 2. Issues Found

### 2.1 Services Mixed with Business Logic in Screens

**`dashboard_screen.dart`** (599 lines) contains:
- RBAC branch filtering logic (lines 35-50)
- Revenue chart data aggregation (lines 261-284)
- Member status counting (lines 478-487)
- Category revenue sorting (lines 545-552)
- Format helper functions (lines 204-208, 594-598)

**`members_screen.dart`** (621 lines) contains:
- RBAC branch filtering (duplicated from dashboard, lines 39-55)
- Add member form logic with direct service calls (lines 207-279)
- Edit member form logic (lines 281-394)
- Export data preparation (lines 140-155)
- Block/activate dialog logic (lines 503-575)

### 2.2 Missing Repository Layer

Services talk directly to Supabase. There is no:
- Abstraction for testing/mocking
- Data transformation layer
- Caching strategy per repository
- Error wrapping for domain-specific errors

### 2.3 Providers Not Following Best Practices

```dart
// Current: Refresh counter anti-pattern
final _membersRefreshProvider = StateProvider<int>((ref) => 0);
final membersProvider = FutureProvider<List<Member>>((ref) async {
  ref.watch(_membersRefreshProvider); // Watches just to trigger refresh
  return ref.read(supabaseServiceProvider).allMembers();
});
```

**Problems:**
- `StateProvider<int>` incrementing is a hack for cache invalidation
- No `AsyncNotifier` for proper state management
- No error/loading state management in UI beyond `when()`
- Global singleton services (`authService`, `cacheService`) bypass DI

### 2.4 Model Serialization Issues

- `Member` uses `String` for dates (`joinDate`, `lastVisit`, `createdAt`) but `DateTime` for `blockedAt`/`unblockedAt`
- `AppUser` uses `String` for `createdAt` and `lastLogin`
- `Coach` uses `String` for `createdAt`
- `Purchase` uses `String` for all dates
- Inconsistent: some models parse dates, others keep as strings

### 2.5 God Service: SupabaseService

`supabase_service.dart` is a 456-line monolith containing:
- Member CRUD + nextMemberId generation
- Purchase CRUD + nextPurchaseBarcode
- Coach CRUD
- Subscription CRUD
- License CRUD
- User CRUD
- Email config CRUD
- Schedule CRUD
- Product CRUD
- Sale creation with stock updates
- Analytics aggregation
- Config management
- Audit logging

### 2.6 Error Handling Inconsistencies

- Some services throw exceptions
- Some return null
- Some silently fail (`authService.audit`, `authService.initializeSession`)
- No unified error model

---

## 3. Recommended Improvements

### 3.1 Add Repository Layer

```
UI → UseCase → Repository → Service (data source)
```

Repositories provide:
- Type-safe data access methods
- Domain-specific query methods
- Caching strategy per entity
- Error wrapping

### 3.2 Add Use Cases for Complex Operations

Use cases encapsulate business rules:
- `CreateMemberUseCase` — validates, generates IDs, persists
- `GetDashboardStatsUseCase` — aggregates across repositories
- `ProcessMemberBlockUseCase` — validates business rules

### 3.3 Improve Provider Organization

```dart
// Before (anti-pattern):
final _membersRefreshProvider = StateProvider<int>((ref) => 0);
final membersProvider = FutureProvider<List<Member>>((ref) async {
  ref.watch(_membersRefreshProvider);
  return ref.read(supabaseServiceProvider).allMembers();
});

// After (proper Notifier):
final membersProvider = AsyncNotifierProvider<MembersNotifier, List<Member>>(
  MembersNotifier.new,
);

class MembersNotifier extends AsyncNotifier<List<Member>> {
  @override
  Future<List<Member>> build() => ref.read(memberRepositoryProvider).getAll();

  Future<void> refresh() async => ref.invalidateSelf();
}
```

### 3.4 Extract Business Logic from Screens

Screens should only:
1. Watch providers
2. Build UI
3. Dispatch actions to use cases/notifiers

All filtering, aggregation, and validation belong in the business logic layer.

---

## 4. Specific File Improvements

### dashboard_screen.dart

| Logic to Extract | Target |
|-----------------|--------|
| RBAC branch filtering | `UserAccessUseCase` or `BranchAccessService` |
| Revenue chart data computation | `DashboardChartUseCase` |
| Member status counting | `MemberStatusUseCase` |
| Category revenue aggregation | `PurchaseAnalyticsUseCase` |
| `_fmt()` helper | `AppUtils.formatCompactNumber()` |

### members_screen.dart

| Logic to Extract | Target |
|-----------------|--------|
| Add member form + validation | `CreateMemberUseCase` |
| Edit member form + validation | `UpdateMemberUseCase` |
| Export data preparation | `MemberExportUseCase` |
| Block/activate logic | `MemberStatusUseCase` |
| Branch filtering (duplicated) | Shared `BranchFilterMixin` or provider |
| QR code / ID card generation | `MemberIdCardUseCase` |

### supabase_service.dart

| Responsibility | Target |
|---------------|--------|
| Member methods | → `MemberRepository` |
| Purchase methods | → `PurchaseRepository` |
| Coach methods | → `CoachRepository` |
| Subscription methods | → `SubscriptionRepository` |
| License methods | → `LicenseRepository` |
| Schedule methods | → `ScheduleRepository` |
| Product/Sale methods | → `ProductRepository` |
| Email config methods | → `EmailConfigRepository` |
| Analytics aggregation | → `AnalyticsUseCase` (across repositories) |
| Config management | → `ConfigRepository` |

### auth_service.dart

| Responsibility | Target |
|---------------|--------|
| RBAC permission checks | → `PermissionService` (already exists, extend) |
| Role checking methods | → `RoleService` |
| Core auth (login/logout) | Keep in `AuthService` |

---

## 5. Architecture Diagram (Target State)

```
┌────────────────────────────────────────────────────────────┐
│                      UI Layer                              │
│  screens, widgets, dialogs — PURE UI + state watching      │
└──────────────────────────────┬─────────────────────────────┘
                               │ dispatch actions
┌──────────────────────────────▼─────────────────────────────┐
│                  State Management Layer                     │
│  AsyncNotifierProvider per entity — owns UI state           │
│  Exposes methods screens call: load(), create(), update()  │
└──────────────────────────────┬─────────────────────────────┘
                               │ delegates to
┌──────────────────────────────▼─────────────────────────────┐
│                     Use Case Layer                          │
│  Encapsulates business rules, validation, cross-repo ops   │
│  CreateMemberUseCase, GetDashboardStatsUseCase, etc.       │
└──────────────────────────────┬─────────────────────────────┘
                               │ uses
┌──────────────────────────────▼─────────────────────────────┐
│                   Repository Layer                          │
│  Type-safe data access per entity domain                    │
│  MemberRepo, CoachRepo, PurchaseRepo, etc.                 │
│  Handles caching, error wrapping, data transformation       │
└──────────────────────────────┬─────────────────────────────┘
                               │ uses
┌──────────────────────────────▼─────────────────────────────┐
│                   Data Source Layer                          │
│  SupabaseService — thin wrapper around SupabaseClient       │
│  Or: individual data source classes per table                │
└────────────────────────────────────────────────────────────┘
```

---

## 6. Priority Fixes

| Priority | Issue | Impact | Effort |
|----------|-------|--------|--------|
| **P0** | Add Repository layer | Testability, separation of concerns | Medium |
| **P0** | Replace `SupabaseService` god object | Maintainability | Medium |
| **P1** | Extract business logic from screens | Screen maintainability | Low |
| **P1** | Standardize model date handling | Data consistency | Low |
| **P1** | Replace refresh-counter providers with Notifiers | State management quality | Low |
| **P2** | Add unified error handling | Reliability | Medium |
| **P2** | Remove global singletons | Testability | Low |
| **P2** | Add domain-specific error types | Error handling clarity | Low |

---

## 7. Files Created (Implementation)

The following files implement the repository and use case layers:

- `lib/core/repositories/member_repository.dart` — Member data access
- `lib/core/repositories/subscription_repository.dart` — Subscription data access
- `lib/core/repositories/coach_repository.dart` — Coach data access
- `lib/core/use_cases/member_use_cases.dart` — Member business operations
- `lib/core/use_cases/subscription_use_cases.dart` — Subscription business operations
