# FitnessCenter Flutter - Migration Plan

## Tech Stack
- **Framework**: Flutter 3.x (Desktop + Mobile)
- **State Management**: Riverpod 2.x
- **Backend**: Supabase (existing)
- **Barcode**: mobile_scanner + barcode_widget
- **QR**: qr_flutter
- **Export**: syncfusion_flutter_xlsio, pdf, printing
- **Charts**: fl_chart
- **Theming**: Material 3 with custom dark/light themes

## Project Structure
```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/
│   │   ├── theme.dart          # Dark/Light themes matching original colors
│   │   ├── constants.dart      # BRANCHES, NAV, CURRENCY, etc.
│   │   └── env.dart            # Environment config
│   ├── services/
│   │   ├── supabase_service.dart
│   │   ├── auth_service.dart
│   │   ├── email_service.dart
│   │   ├── backup_service.dart
│   │   ├── export_service.dart
│   │   └── scanner_service.dart
│   ├── models/
│   │   ├── member.dart
│   │   ├── purchase.dart
│   │   ├── coach.dart
│   │   ├── subscription.dart
│   │   ├── license.dart
│   │   ├── user.dart
│   │   ├── email_config.dart
│   │   └── audit_log.dart
│   └── widgets/
│       ├── sidebar.dart
│       ├── kpi_card.dart
│       ├── app_table.dart
│       ├── toast.dart
│       └── export_bar.dart
├── features/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── auth_provider.dart
│   ├── dashboard/
│   │   ├── dashboard_screen.dart
│   │   └── dashboard_provider.dart
│   ├── members/
│   │   ├── members_screen.dart
│   │   ├── member_form.dart
│   │   ├── member_id_card.dart
│   │   ├── member_qr.dart
│   │   └── members_provider.dart
│   ├── subscriptions/
│   │   ├── subscriptions_screen.dart
│   │   ├── plan_form.dart
│   │   └── subscriptions_provider.dart
│   ├── coaches/
│   │   ├── coaches_screen.dart
│   │   ├── coach_form.dart
│   │   └── coaches_provider.dart
│   ├── schedule/
│   │   ├── schedule_screen.dart
│   │   └── schedule_provider.dart
│   ├── purchases/
│   │   ├── purchases_screen.dart
│   │   ├── purchase_form.dart
│   │   ├── scanner_panel.dart
│   │   └── purchases_provider.dart
│   ├── analytics/
│   │   ├── analytics_screen.dart
│   │   └── analytics_provider.dart
│   ├── insights/
│   │   ├── insights_screen.dart
│   │   └── insights_provider.dart
│   ├── users/
│   │   ├── users_screen.dart
│   │   ├── user_form.dart
│   │   └── users_provider.dart
│   ├── licensing/
│   │   ├── licensing_screen.dart
│   │   ├── license_form.dart
│   │   └── licensing_provider.dart
│   ├── access_control/
│   │   ├── access_screen.dart
│   │   └── access_provider.dart
│   ├── security/
│   │   ├── security_screen.dart
│   │   └── security_provider.dart
│   └── email/
│       ├── email_screen.dart
│       ├── email_config_form.dart
│       ├── schedule_form.dart
│       └── email_provider.dart
└── responsive/
    ├── responsive_layout.dart
    └── breakpoints.dart
```

## Migration Mapping (Python → Flutter)

| Python (CustomTkinter) | Flutter (Riverpod) |
|---|---|
| `customtkinter.CTk` | `MaterialApp` + custom theme |
| `CTkFrame` | `Container` / `Card` / `Theme` |
| `CTkButton` | `ElevatedButton` / custom widget |
| `CTkEntry` | `TextFormField` |
| `CTkLabel` | `Text` |
| `CTkOptionMenu` | `DropdownButton` |
| `CTkRadioButton` | `Radio` / `RadioListTile` |
| `CTkCheckBox` | `Checkbox` |
| `CTkScrollableFrame` | `ListView` / `SingleChildScrollView` |
| `CTkToplevel` (dialog) | `showDialog()` / `Dialog` |
| `CTkProgressBar` | `LinearProgressIndicator` |
| `ttk.Treeview` | `DataTable` / custom table |
| `messagebox` | `showDialog` / SnackBar |
| `filedialog` | `file_picker` package |
| `threading.Thread` | `Future` / `Isolate` |
| `Toast` class | `SnackBar` / custom overlay |

## Color Mapping
```dart
// Dark theme
const darkBg = Color(0xFF0F1117);
const darkSurface = Color(0xFF1A1D27);
const darkSurface2 = Color(0xFF252836);
const darkSurface3 = Color(0xFF2E3142);
const darkBorder = Color(0xFF363A4E);
const accent = Color(0xFF00E88F);
const accent2 = Color(0xFF00D4FF);
const warm = Color(0xFFFF8C42);
const blue = Color(0xFF4D8BFF);
const purple = Color(0xFFB266FF);
const red = Color(0xFFFF4D6A);

// Light theme
const lightBg = Color(0xFFF0F2F5);
const lightSurface = Color(0xFFFFFFFF);
// ... etc
```

## Key Dependencies (pubspec.yaml)
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.4.0
  supabase_flutter: ^2.3.0
  mobile_scanner: ^3.5.0
  barcode_widget: ^2.0.0
  qr_flutter: ^4.1.0
  fl_chart: ^0.66.0
  file_picker: ^6.1.0
  path_provider: ^2.1.0
  share_plus: ^7.2.0
  url_launcher: ^6.2.0
  intl: ^0.19.0
  crypto: ^3.0.0
  encrypt: ^5.0.0
  hive_flutter: ^1.1.0
```

## Phases
1. **Core** - Supabase setup, theme, models, services
2. **Auth** - Login screen, role-based routing
3. **Layout** - Sidebar navigation, responsive shell
4. **Members** - Full CRUD + ID card + QR + search
5. **Subscriptions** - Plans management
6. **Coaches** - Coach management with certifications
7. **Purchases** - Sales + barcode generation + scanner panel
8. **Schedule** - Class timetable
9. **Analytics** - Charts and metrics
10. **Insights** - AI insights display
11. **Admin** - Users, Licensing, Access Control, Security
12. **Email** - SMTP config, recipients, schedules, reports
13. **Export** - Excel, PDF, HTML export
14. **Backup** - Encrypted backup/restore
15. **Polish** - Responsive layout, animations, testing
