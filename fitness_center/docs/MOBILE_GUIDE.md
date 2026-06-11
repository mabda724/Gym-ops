# Mobile App Guide

**Platform:** Android | **Entry:** `lib/mobile/mobile_app.dart`

The mobile app provides a separate, role-based experience for trainees and trainers. It uses its own theme system, providers, and navigation.

## Launch

```bash
flutter run --dart-define=mode=mobile --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## Role-Based Navigation

The app detects the user's role and shows different bottom navigation tabs:

### Trainee Bottom Nav
| Tab | Label (Arabic) | Screen |
|-----|----------------|--------|
| Home | الرئيسية | `TraineeHomeScreen` |
| Workouts | التمارين | `WorkoutsListScreen` |
| Nutrition | التغذية | `NutritionListScreen` |
| Subscription | الاشتراك | `SubscriptionScreen` |
| Profile | حسابي | `ProfileScreen` |

### Trainer Bottom Nav
| Tab | Label (Arabic) | Screen |
|-----|----------------|--------|
| Home | الرئيسية | `TrainerHomeScreen` |
| Subscribers | المتدربين | `TrainerSubscribersScreen` |
| Programs | البرامج | `WorkoutsListScreen` |
| Tips | النصائح | `TipsListScreen` |
| Profile | حسابي | `ProfileScreen` |

## Screens

### Trainee Home

**File:** `lib/mobile/features/home/trainee_home_screen.dart`

Dashboard showing the trainee's overview:
- Active subscription status
- Upcoming sessions
- Quick actions (workouts, nutrition)
- Progress summary

### Trainer Home

**File:** `lib/mobile/features/home/trainer_home_screen.dart`

Dashboard for trainers:
- Assigned subscribers count
- Today's sessions
- Quick actions
- Performance metrics

### Workouts

**File:** `lib/mobile/features/workouts/workouts_list_screen.dart`

Workout library shared between trainees and trainers:
- Browse workout programs
- Filter by category/difficulty
- View exercise details
- Track completed workouts

### Nutrition

**File:** `lib/mobile/features/nutrition/nutrition_list_screen.dart`

Nutrition plans and tracking (trainee-only):
- Meal plans
- Calorie tracking
- Nutrition tips
- Progress photos

### Subscription

**File:** `lib/mobile/features/subscription/subscription_screen.dart`

Subscription management for trainees:
- Current plan details
- Renewal date
- Payment history
- Upgrade options

### Trainer Subscribers

**File:** `lib/mobile/features/subscription/trainer_subscribers_screen.dart`

Trainer's assigned members:
- Subscriber list with status
- Session history
- Progress notes
- Quick contact

### Tips

**File:** `lib/mobile/features/tips/tips_list_screen.dart`

Training and nutrition tips (trainer-facing):
- Create new tips
- Categorize by topic
- Share with subscribers
- Tip templates

### Attendance

**File:** `lib/mobile/features/attendance/attendance_screen.dart`

Session attendance tracking:
- Check-in/check-out
- Attendance history
- QR code scanning for entry
- Peak hours analysis

### Profile

**File:** `lib/mobile/features/profile/profile_screen.dart`

User profile management:
- Personal information
- Account settings
- Theme toggle (dark/light)
- Logout

## Mobile-Specific Features

### Notifications

**File:** `lib/mobile/features/mobile_shell.dart`

In-app notification system:
- Session reminders
- Subscription expiry alerts
- Tip notifications
- Help request updates

Notification types:
- `session` — Training session alerts
- `subscription` — Subscription status changes
- `tip` — New tips from trainers
- `help_request` — Support requests
- `workout` — Workout reminders

### Mobile Theme

**File:** `lib/mobile/config/mobile_theme.dart`

Separate theme system optimized for mobile:
- Dark and light modes
- Mobile-optimized spacing
- Touch-friendly tap targets
- Consistent color palette with desktop

### Mobile Widgets

**File:** `lib/mobile/widgets/mobile_widgets.dart`

Shared mobile components:
- `MobileAppBar` — Standardized app bar
- `MobileBottomNav` — Bottom navigation
- `MobileQuickAction` — Quick action cards
- `MobileEmptyState` — Empty state displays
- `MobileLoading` — Loading indicators
- `MobileErrorView` — Error displays

## Mobile Providers

**File:** `lib/mobile/providers/mobile_providers.dart`

Mobile-specific Riverpod providers:
- `mobileAuthProvider` — Current mobile user
- `mobileDarkProvider` — Theme preference
- `notificationsProvider` — User notifications
- Data providers for workouts, nutrition, subscriptions

## Mobile Services

**File:** `lib/mobile/services/`

Mobile-specific service layer:
- Authentication
- Data fetching
- Push notification handling
- Offline caching

## Mobile Models

**File:** `lib/mobile/models/`

Mobile-specific data models:
- `MobileUser` — User with `isTrainer` flag
- `Workout` — Exercise program
- `NutritionPlan` — Meal plan
- `Notification` — In-app notification
- `Attendance` — Check-in record

## Architecture Notes

- **Separate codebase:** Mobile code is isolated under `lib/mobile/`
- **Shared core:** Uses `lib/core/` for models, services, and config
- **Independent providers:** Mobile has its own provider tree
- **Role detection:** `user.isTrainer` flag determines navigation
- **Arabic labels:** UI labels are in Arabic (right-to-left support planned)
- **IndexedStack:** Maintains screen state across tab switches
