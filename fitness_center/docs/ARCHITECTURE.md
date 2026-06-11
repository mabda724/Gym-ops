# Architecture

## Overview

FitnessCenter uses a **feature-based architecture** with clear separation between desktop admin and mobile app codebases, sharing core models and services.

## Layer Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                     │
│  ┌──────────────────┐  ┌──────────────────────────────┐ │
│  │  Desktop (app.dart)│  │  Mobile (mobile_app.dart)    │ │
│  │  - Sidebar nav     │  │  - Bottom nav (trainee/trainer)│ │
│  │  - 17 screens      │  │  - 9 screens                 │ │
│  │  - ResponsiveLayout│  │  - Role-based navigation      │ │
│  └──────────────────┘  └──────────────────────────────┘ │
├─────────────────────────────────────────────────────────┤
│                  State Management (Riverpod)              │
│  ┌─────────────────────────────────────────────────────┐ │
│  │ providers.dart (24 providers)                       │ │
│  │ - currentUserProvider, isDarkProvider, currentPage  │ │
│  │ - membersProvider, purchasesProvider, coachesProvider│ │
│  │ - FutureProvider<T> for all data sources            │ │
│  └─────────────────────────────────────────────────────┘ │
├─────────────────────────────────────────────────────────┤
│                    Business Logic                        │
│  ┌─────────────────────────────────────────────────────┐ │
│  │ use_cases/  - Domain-specific business rules        │ │
│  │ repositories/ - Data access abstraction             │ │
│  └─────────────────────────────────────────────────────┘ │
├─────────────────────────────────────────────────────────┤
│                    Service Layer                         │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────────┐ │
│  │SupabaseService│ │ AuthService  │ │  CacheService    │ │
│  │ (47 methods)  │ │ (login/logout)│ │ (Hive-based TTL) │ │
│  ├──────────────┤ ├──────────────┤ ├──────────────────┤ │
│  │ExportService  │ │ResendService │ │PermissionService │ │
│  │ (HTML/CSV)    │ │ (SMTP/Email) │ │ (RBAC)           │ │
│  └──────────────┘ └──────────────┘ └──────────────────┘ │
├─────────────────────────────────────────────────────────┤
│                    Data Layer                             │
│  ┌─────────────────────────────────────────────────────┐ │
│  │ Supabase (PostgreSQL)                               │ │
│  │ - 20+ tables (members, coaches, purchases, etc.)    │ │
│  │ - Row Level Security (RLS)                          │ │
│  │ - Edge Functions (send-email)                       │ │
│  └─────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

## Data Flow

```
User Action → Widget → Provider (ref.read) → Service → Supabase → Provider (ref.watch) → Widget Rebuild
```

1. **User interacts** with a screen (e.g., taps "Add Member")
2. **Widget calls** a provider method (e.g., `ref.read(membersProvider.notifier).add(...)`)
3. **Provider** delegates to the appropriate service (e.g., `SupabaseService.addMember(...)`)
4. **Service** executes Supabase RPC or query
5. **Provider** calls `ref.refresh(membersProvider)` to trigger re-fetch
6. **Widget rebuilds** with new data via `ref.watch(membersProvider)`

### Example: Adding a Member

```dart
// 1. Widget calls provider
onTap: () => ref.read(membersProvider.notifier).addMember(memberData)

// 2. Provider delegates to service
Future<void> addMember(Map<String, dynamic> data) async {
  await SupabaseService.add('members', data);
  ref.refresh(membersProvider); // triggers re-fetch
}

// 3. SupabaseService executes query
static Future<void> add(String table, Map<String, dynamic> data) async {
  await _client.from(table).insert(data);
}

// 4. Widget rebuilds
final membersAsync = ref.watch(membersProvider);
membersAsync.when(data: (list) => buildTable(list), ...);
```

## State Management

### Provider Types

| Provider | Type | Purpose |
|----------|------|---------|
| `currentUserProvider` | `StateProvider<AppUser?>` | Currently logged-in user |
| `isDarkProvider` | `StateProvider<bool>` | Theme mode |
| `currentPageProvider` | `StateProvider<String>` | Active sidebar tab |
| `selectedBranchProvider` | `StateProvider<String?>` | Branch filter |
| `membersProvider` | `FutureProvider<List<Member>>` | Members list |
| `purchasesProvider` | `FutureProvider<List<Purchase>>` | Purchases list |
| `coachesProvider` | `FutureProvider<List<Coach>>` | Coaches list |
| `subscriptionsProvider` | `FutureProvider<List<SubscriptionPlan>>` | Plans list |
| `scheduleProvider` | `FutureProvider<List<ScheduleSession>>` | Schedule sessions |
| `analyticsStatsProvider` | `FutureProvider<Map>` | Analytics data |
| `usersProvider` | `FutureProvider<List<AppUser>>` | Users list |
| `rolesProvider` | `FutureProvider<List<Map>>` | RBAC roles |

### Refresh Pattern

All data providers use `FutureProvider` with a manual refresh mechanism:

```dart
final membersProvider = FutureProvider<List<Member>>((ref) async {
  final data = await SupabaseService.getAll('members');
  return data.map((json) => Member.fromJson(json)).toList();
});

// To refresh after mutation:
ref.refresh(membersProvider);
```

## Supabase Integration

### Configuration

Environment variables passed via `--dart-define`:

```dart
// lib/core/config/env_config.dart
class EnvConfig {
  static String get supabaseUrl => String.fromEnvironment('SUPABASE_URL');
  static String get supabaseAnonKey => String.fromEnvironment('SUPABASE_ANON_KEY');
}
```

### SupabaseService Methods (47 total)

| Category | Methods |
|----------|---------|
| **Generic CRUD** | `getAll`, `getAllCount`, `add`, `update`, `remove` |
| **Members** | `getAllMembers`, `getNextMemberId` |
| **Purchases** | `getAllPurchases`, `getNextBarcode` |
| **Coaches** | `getAllCoaches` |
| **Subscriptions** | `getAllSubscriptions` |
| **Licenses** | `getActiveLicense`, `getAllLicenses`, `createLicense`, `updateLicense` |
| **Users** | `getAllUsers` |
| **Email** | `getEmailConfig`, `getRecipients`, `getSchedules`, `getEmailLog` |
| **Config** | `getConfig`, `setConfig` |
| **Roles** | `getRoles` |
| **Training** | `getTrainingCategories`, `getUpsellServices` |
| **Payments** | `lookupCode`, `generateKey`, `getPayments` |
| **Schedule** | `getAllScheduleSessions`, `addScheduleSession`, `updateScheduleSession`, `removeScheduleSession` |
| **Analytics** | `getAnalyticsStats` |
| **Audit** | `logAudit` |

### Edge Functions

| Function | Purpose |
|----------|---------|
| `send-email` | SMTP email delivery via Gmail (port 465, TLS) |

## Platform Detection

The app detects platform at startup and dispatches to the appropriate entry point:

```dart
// lib/main.dart
void main() async {
  const mode = String.fromEnvironment('mode', defaultValue: 'desktop');

  await Supabase.initialize(...);

  if (mode == 'mobile') {
    runApp(const ProviderScope(child: mobile.MobileApp()));
  } else {
    runApp(const ProviderScope(child: FitnessCenterApp()));
  }
}
```

### Desktop Features
- Sidebar navigation (collapsible)
- Full 17-screen admin panel
- `ResponsiveLayout` switches between desktop sidebar and mobile drawer at 768px

### Mobile Features
- Bottom navigation with role-based tabs
- Trainee view: Home, Workouts, Nutrition, Subscription, Profile
- Trainer view: Home, Subscribers, Programs, Tips, Profile
- Separate theme system (`MobileTheme`)

## Shared Core

### Models (`lib/core/models/`)

| Model | Fields |
|-------|--------|
| `Member` | id, systemId, firstName, lastName, email, phone, branch, coachId, subscriptionPlan, status, joinDate, lastVisit, notes, trainingCategory |
| `Coach` | id, firstName, lastName, email, phone, specialization, certifications, branch, rating, sessionsPerWeek, clientCount, status |
| `Purchase` | id, memberId, memberName, itemName, category, amount, quantity, branch, purchasedAt, paymentMethod, barcode, sellerName |
| `ScheduleSession` | id, coachName, className, dayOfWeek, startTime, durationMinutes, branch, capacity, enrolled, status |
| `AppUser` | id, username, passwordHash, role, fullName, email, branch, isActive |
| `License` | id, licenseKey, licenseType, organization, branchesAllowed, issuedAt, expiresAt, status |

### Shared Widgets (`lib/core/widgets/`)

| Widget | Purpose |
|--------|---------|
| `KpiCard` | Metric card with icon, value, subtitle, gradient |
| `AppTable` | Customizable data table |
| `SectionHeader` | Section title with icon and trailing action |
| `ExportBar` | Excel/PDF/HTML export buttons |
| `AppActionChip` | Colored chip with label and icon |
| `AppFormFields` | Standardized form inputs |
| `SearchOverlay` | Global search modal (Ctrl+K) |
| `MobileBottomNav` | Bottom navigation bar |
| `LoadingSkeleton` | Skeleton placeholder for loading states |
| `ErrorBoundary` | Error catch wrapper |
| `OfflineIndicator` | Network status display |

## Color System

### Dark Theme
```dart
darkBg      = Color(0xFF0F1117)    // Background
darkSurface = Color(0xFF1A1D27)    // Card backgrounds
darkSurface2= Color(0xFF252836)    // Elevated surfaces
darkBorder  = Color(0xFF363A4E)    // Borders
accent      = Color(0xFF00E88F)    // Primary accent (emerald)
accent2     = Color(0xFF00D4FF)    // Secondary accent (cyan)
warm        = Color(0xFFFF8C42)    // Warning/warm
blue        = Color(0xFF4D8BFF)    // Info
purple      = Color(0xFFB266FF)    // Highlight
red         = Color(0xFFFF4D6A)    // Danger
```

### Light Theme
```dart
lightBg      = Color(0xFFF0F2F5)
lightSurface = Color(0xFFFFFFFF)
// ... complementary light palette
```

## Responsive Breakpoints

| Width | Layout |
|-------|--------|
| ≥ 768px | Desktop sidebar (collapsible 72px ↔ 220px) |
| < 768px | Mobile drawer + bottom navigation |
