# Testing Guide

## Overview

FitnessCenter uses Flutter's built-in test framework (`flutter_test`). Tests are in the `test/` directory.

## Running Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/core/utils/validators_test.dart

# Run specific test group
flutter test --name "EnvConfig"

# Run in browser (for web target)
flutter test --platform chrome
```

## Test Structure

```
test/
├── widget_test.dart              # Top-level tests (EnvConfig)
├── core/
│   ├── models/
│   │   └── member_test.dart      # Member model tests
│   └── utils/
│       └── validators_test.dart  # Form validation tests (49 tests)
└── features/
    └── (feature-specific tests)
```

## Existing Tests

### EnvConfig Tests (`test/widget_test.dart`)

Validates environment configuration:

```dart
group('EnvConfig', () {
  test('throws StateError when SUPABASE_URL is not configured', () {
    expect(
      () => EnvConfig.supabaseUrl,
      throwsA(isA<StateError>().having(
        (e) => e.message,
        'message',
        contains('SUPABASE_URL'),
      )),
    );
  });

  test('throws StateError when SUPABASE_ANON_KEY is not configured', () {
    expect(
      () => EnvConfig.supabaseAnonKey,
      throwsA(isA<StateError>().having(
        (e) => e.message,
        'message',
        contains('SUPABASE_ANON_KEY'),
      )),
    );
  });
});
```

### Member Model Tests (`test/core/models/member_test.dart`)

Tests for the `Member` data model including JSON serialization and computed properties.

### Validators Tests (`test/core/utils/validators_test.dart`)

49 tests covering form validation logic:
- Email validation
- Phone number validation
- Name validation
- Required field validation
- Password strength validation

## Writing New Tests

### Test File Naming

Use the pattern `{feature}_test.dart`:

```
test/
├── core/
│   ├── models/
│   │   ├── member_test.dart
│   │   ├── coach_test.dart
│   │   └── purchase_test.dart
│   └── services/
│       └── supabase_service_test.dart
└── features/
    ├── dashboard/
    │   └── dashboard_provider_test.dart
    └── members/
        └── members_screen_test.dart
```

### Unit Test Example

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_center/core/models/member.dart';

void main() {
  group('Member', () {
    test('fromJson creates correct Member', () {
      final json = {
        'id': 'test-id',
        'system_id': 'FC-000001',
        'first_name': 'John',
        'last_name': 'Doe',
        'email': 'john@example.com',
        'phone': '555-0100',
        'branch': 'Downtown HQ',
        'status': 'active',
        'join_date': '2026-01-15',
        'subscription_plan': 'Premium',
        'training_category': 'Strength, Cardio',
      };

      final member = Member.fromJson(json);

      expect(member.systemId, 'FC-000001');
      expect(member.fullName, 'John Doe');
      expect(member.initials, 'JD');
      expect(member.status, 'active');
    });

    test('fullName combines first and last name', () {
      final member = Member(
        id: '1',
        systemId: 'FC-000001',
        firstName: 'Jane',
        lastName: 'Smith',
        email: 'jane@example.com',
        phone: '555-0101',
        branch: 'Downtown HQ',
        status: 'active',
        joinDate: '2026-01-15',
        subscriptionPlan: 'Standard',
        trainingCategory: '',
      );

      expect(member.fullName, 'Jane Smith');
    });

    test('initials returns first letter of first and last name', () {
      final member = Member(
        id: '1',
        systemId: 'FC-000001',
        firstName: 'Alice',
        lastName: 'Johnson',
        email: 'alice@example.com',
        phone: '555-0102',
        branch: 'Westside Club',
        status: 'active',
        joinDate: '2026-02-01',
        subscriptionPlan: 'Premium',
        trainingCategory: 'Yoga',
      );

      expect(member.initials, 'AJ');
    });
  });
}
```

### Widget Test Example

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/core/widgets/kpi_card.dart';

void main() {
  testWidgets('KpiCard displays value and label', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: KpiCard(
              title: 'Active Members',
              value: '156',
              subtitle: '+12 this month',
              color: Colors.green,
              icon: Icons.people,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Active Members'), findsOneWidget);
    expect(find.text('156'), findsOneWidget);
    expect(find.text('+12 this month'), findsOneWidget);
    expect(find.byIcon(Icons.people), findsOneWidget);
  });
}
```

### Provider Test Example

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/core/providers.dart';

void main() {
  group('Providers', () {
    test('currentPageProvider defaults to dashboard', () {
      final container = ProviderContainer();

      expect(
        container.read(currentPageProvider),
        'dashboard',
      );
    });

    test('isDarkProvider defaults to true', () {
      final container = ProviderContainer();

      expect(
        container.read(isDarkProvider),
        true,
      );
    });

    test('currentPageProvider updates on navigation', () {
      final container = ProviderContainer();

      container.read(currentPageProvider.notifier).state = 'members';

      expect(
        container.read(currentPageProvider),
        'members',
      );
    });
  });
}
```

### Model Test with Mock Data

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_center/core/models/purchase.dart';

void main() {
  group('Purchase', () {
    test('fromJson deserializes all fields', () {
      final json = {
        'id': 'purchase-1',
        'member_id': 'member-1',
        'member_name': 'John Doe',
        'item_name': 'Protein Shake',
        'category': 'Nutrition',
        'amount': 1500.0,
        'quantity': 2,
        'branch': 'Downtown HQ',
        'purchased_at': '2026-06-05T10:30:00Z',
        'payment_method': 'cash',
        'barcode': 'FCP00000001',
        'seller_name': 'Admin',
      };

      final purchase = Purchase.fromJson(json);

      expect(purchase.id, 'purchase-1');
      expect(purchase.itemName, 'Protein Shake');
      expect(purchase.amount, 1500.0);
      expect(purchase.barcode, 'FCP00000001');
      expect(purchase.paymentMethod, 'cash');
    });

    test('toJson serializes correctly', () {
      final purchase = Purchase(
        id: 'purchase-2',
        memberId: 'member-2',
        memberName: 'Jane Smith',
        itemName: 'Gym Towel',
        category: 'Accessories',
        amount: 500.0,
        quantity: 1,
        branch: 'Westside Club',
        purchasedAt: '2026-06-05T11:00:00Z',
        paymentMethod: 'card',
        barcode: 'FCP00000002',
        sellerName: 'Staff',
      );

      final json = purchase.toJson();

      expect(json['id'], 'purchase-2');
      expect(json['amount'], 500.0);
      expect(json['payment_method'], 'card');
    });
  });
}
```

## Test Best Practices

1. **Test one thing per test** — Keep tests focused and descriptive
2. **Use descriptive names** — `test('returns next member ID when table is empty')`
3. **Group related tests** — Use `group()` to organize by feature or method
4. **Test edge cases** — Empty inputs, null values, boundary conditions
5. **Mock external dependencies** — Don't call real Supabase in unit tests
6. **Test error paths** — Verify exceptions are thrown for invalid inputs

## Coverage Report

Generate and view coverage:

```bash
# Generate coverage
flutter test --coverage

# View in browser (requires lcov)
genhtml coverage/lcov.info -o coverage/html
start coverage/html/index.html
```

## CI/CD Integration

Add to your CI pipeline:

```yaml
# .github/workflows/test.yml
name: Test
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.12+'
      - run: flutter pub get
      - run: flutter test --coverage
      - run: flutter analyze
```
