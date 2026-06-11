# FitnessCenter - Gym Management System

**Version:** 1.48 | **Platform:** Desktop + Mobile | **Backend:** Supabase | **State:** Riverpod 2.x

A comprehensive gym management system built with Flutter, targeting both desktop (Windows/Mac/Linux) and mobile (Android) platforms. Manages members, coaches, subscriptions, purchases, scheduling, analytics, and AI-powered insights for multi-branch fitness centers.

## Features

### Desktop Admin (17 screens)
- **Dashboard** — KPIs, revenue charts, recent transactions, branch filtering
- **Members** — Full CRUD, ID cards with barcodes, QR codes, search
- **Subscriptions** — Plan management with feature lists, pricing tiers
- **Coaches** — Directory with ratings, certifications, client assignments
- **Schedule** — Training session calendar with capacity tracking
- **Purchases** — Sales tracking, barcode generation, scanner panel
- **POS** — Point-of-sale interface
- **Sessions** — Training session management
- **Branches** — Multi-location management (4 hardcoded branches)
- **Analytics** — Revenue, member growth, category breakdowns
- **AI Insights** — Model performance metrics, recommendations
- **Users** — Account management with role-based access
- **Permissions** — Role definitions and permission matrix
- **Access Control** — Role-based access configuration
- **Security** — Audit logs, encryption status, backup
- **Email Reports** — SMTP config, scheduling, recipient management
- **Licensing** — License validation and history

### Mobile App (Android)
- **Trainee** — Home dashboard, workouts, nutrition, subscription, profile
- **Trainer** — Home dashboard, subscriber management, programs, tips, profile
- **Role-based navigation** — Different bottom nav for trainees vs trainers

## Getting Started

### Prerequisites
- Flutter SDK 3.12+
- Supabase project with database and Edge Functions
- Android SDK (for mobile builds)

### Configuration

Create environment variables via `--dart-define`:

```bash
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Or for mobile mode:

```bash
flutter run --dart-define=mode=mobile --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

### Running

**Desktop (default):**
```bash
flutter run
```

**Mobile (Android):**
```bash
flutter run --dart-define=mode=mobile
```

**Build:**
```bash
# Desktop
flutter build windows  # or macos, linux

# Android
flutter build apk
```

## Architecture

```
lib/
├── main.dart                    # Entry point with platform detection
├── app.dart                     # Desktop app shell + sidebar
├── core/
│   ├── config/                  # Theme, constants, env config
│   ├── models/                  # Data models (Member, Coach, Purchase, etc.)
│   ├── providers.dart           # Global Riverpod providers
│   ├── repositories/            # Data access layer
│   ├── services/                # Supabase, auth, cache, export services
│   ├── use_cases/               # Business logic
│   ├── utils/                   # Validators, helpers
│   └── widgets/                 # Shared UI components
├── features/                    # Desktop feature modules (18 screens)
│   ├── auth/                    # Login screen
│   ├── dashboard/               # Main dashboard
│   ├── members/                 # Member management
│   ├── subscriptions/           # Subscription plans
│   ├── coaches/                 # Coach management
│   ├── schedule/                # Training schedule
│   ├── purchases/               # Sales & purchases
│   ├── pos/                     # Point of sale
│   ├── sessions/                # Training sessions
│   ├── branches/                # Branch management
│   ├── analytics/               # Analytics & charts
│   ├── insights/                # AI insights
│   ├── users/                   # User management
│   ├── permissions/             # Permission management
│   ├── licensing/               # License management
│   ├── access_control/          # Access control
│   ├── security/                # Security settings
│   └── email/                   # Email reports
├── mobile/                      # Mobile-specific code
│   ├── mobile_app.dart          # Mobile entry point
│   ├── config/                  # Mobile theme
│   ├── features/                # Mobile screens (trainee/trainer)
│   ├── models/                  # Mobile models
│   ├── providers/               # Mobile providers
│   ├── services/                # Mobile services
│   └── widgets/                 # Mobile shared widgets
└── responsive/
    └── responsive_layout.dart   # Desktop/mobile layout switching
```

## Tech Stack

| Component | Technology |
|-----------|------------|
| Framework | Flutter 3.12+ |
| State Management | Riverpod 2.x |
| Backend | Supabase (PostgreSQL + Edge Functions) |
| Authentication | SHA-256 hashing, session-based |
| Charts | fl_chart |
| Barcodes | barcode_widget, mobile_scanner |
| QR Codes | qr_flutter |
| PDF Export | pdf package |
| Excel Export | syncfusion_flutter_xlsio |
| Local Storage | Hive (cache) |
| Fonts | Google Fonts (Space Grotesk, Inter) |
| Theming | Material 3 with dark/light modes |

## Testing

```bash
flutter test
```

Tests are in `test/` directory:
- `test/widget_test.dart` — Environment config validation
- `test/core/models/member_test.dart` — Member model tests
- `test/core/utils/validators_test.dart` — Form validation tests (49 tests)

## Project Structure Stats

| Category | Count |
|----------|-------|
| Screens | 18 (17 desktop + login) |
| Mobile Screens | 9 |
| Services | 7 |
| Models | 6 |
| Shared Widgets | 11 |
| Riverpod Providers | 24 |
| Edge Functions | 1 (send-email) |
| Tests | 50+ |

## Currency

Default currency: **GYD (G$)** — Guyanese Dollar

## Branches

4 pre-configured locations:
1. Downtown HQ
2. Westside Club
3. Northgate Arena
4. Harbor Point

## Deployment

### Android
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Windows
```bash
flutter build windows --release
# Output: build/windows/x64/runner/Release/
```

### Supabase Edge Functions
```bash
cd supabase
supabase functions deploy send-email
```

## License

Proprietary — Gym Pro Max
