import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fitness_center/core/providers.dart';
import 'package:fitness_center/core/models/models.dart';
import 'package:fitness_center/core/models/member.dart';
import 'package:fitness_center/core/models/purchase.dart';
import 'package:fitness_center/core/models/coach.dart';

bool _supabaseInitialized = false;

Future<void> initializeTestSupabase() async {
  if (_supabaseInitialized) return;
  SharedPreferences.setMockInitialValues({});
  await Supabase.initialize(
    url: 'https://test.supabase.co',
    anonKey: 'test-anon-key',
  );
  _supabaseInitialized = true;
}

void suppressOverflowErrors() {
  final oldHandler = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    final msg = details.toString();
    if (msg.contains('overflowed') || msg.contains('RenderFlex')) {
      return;
    }
    if (oldHandler != null) {
      oldHandler(details);
    } else {
      FlutterError.presentError(details);
    }
  };
}

final testUser = AppUser(
  id: 'u1',
  username: 'admin',
  role: 'super_admin',
  fullName: 'Test Admin',
  email: 'admin@test.com',
  branch: 'Downtown HQ',
  isActive: true,
);

final testMembers = [
  Member(
    id: 'm1', systemId: 'FC-000001', firstName: 'John', lastName: 'Doe',
    email: 'john@test.com', phone: '1234567890', branch: 'Downtown HQ',
    subscriptionPlan: 'Premium', status: 'active', trainingCategory: 'Strength',
  ),
  Member(
    id: 'm2', systemId: 'FC-000002', firstName: 'Jane', lastName: 'Smith',
    email: 'jane@test.com', phone: '0987654321', branch: 'Westside Club',
    subscriptionPlan: 'Standard', status: 'inactive', trainingCategory: 'Cardio',
  ),
];

final testCoaches = [
  Coach(
    id: 'c1', firstName: 'Mike', lastName: 'Brown',
    email: 'mike@test.com', specialization: 'Strength Training',
    branch: 'Downtown HQ', rating: 4.5, clientCount: 15,
    certifications: '["NSCA-CSCS"]',
  ),
];

final testPurchases = [
  Purchase(
    id: 'p1', itemName: 'Protein Shake', barcode: '123456',
    sellerName: 'John Doe', amount: 25.00, paymentMethod: 'cash',
    branch: 'Downtown HQ', category: 'Supplements',
    purchasedAt: DateTime.now().toIso8601String(),
  ),
];

final testSubscriptions = [
  SubscriptionPlan(
    id: 's1', name: 'Premium Monthly', type: 'monthly',
    price: 50, durationMonths: 1, features: '["Unlimited Access", "Personal Trainer"]',
  ),
  SubscriptionPlan(
    id: 's2', name: 'Standard Annual', type: 'annual',
    price: 500, durationMonths: 12, features: '["Gym Access", "Classes"]',
  ),
];

final testScheduleSessions = [
  ScheduleSession(
    id: 'ss1', coachName: 'Mike Brown', className: 'HIIT Blast',
    dayOfWeek: 'Mon', startTime: '06:00', durationMinutes: 60,
    branch: 'Downtown HQ', capacity: 20, enrolled: 12, status: 'active',
  ),
];

final testUsers = [
  AppUser(
    id: 'u1', username: 'admin', role: 'super_admin',
    fullName: 'Test Admin', email: 'admin@test.com',
    branch: 'Downtown HQ', isActive: true,
  ),
  AppUser(
    id: 'u2', username: 'receptionist', role: 'receptionist',
    fullName: 'Test Receptionist', email: 'rec@test.com',
    branch: 'Westside Club', isActive: true,
  ),
];

final Map<String, dynamic> testAnalyticsStats = {
  'totalMembers': 2, 'activeMembers': 1, 'totalRevenue': 25.0,
  'totalPurchases': 1, 'totalCoaches': 1, 'avgRating': 4.5,
  'premium': 1, 'standard': 1, 'casual': 0,
  'branchCounts': <String, int>{'Downtown HQ': 1, 'Westside Club': 1},
  'catCounts': <String, int>{'Strength': 1, 'Cardio': 1},
};

List<Override> defaultOverrides() => [
  currentUserProvider.overrideWith((ref) => testUser),
  isDarkProvider.overrideWith((ref) => true),
  selectedBranchProvider.overrideWith((ref) => 'All Branches'),
  membersProvider.overrideWith((ref) => testMembers),
  purchasesProvider.overrideWith((ref) => testPurchases),
  coachesProvider.overrideWith((ref) => testCoaches),
  subscriptionsProvider.overrideWith((ref) => testSubscriptions),
  scheduleProvider.overrideWith((ref) => testScheduleSessions),
  usersProvider.overrideWith((ref) => testUsers),
  activeLicenseProvider.overrideWith((ref) => null),
  analyticsStatsProvider.overrideWith((ref) => testAnalyticsStats),
  trainingCategoriesProvider.overrideWith((ref) => [
    {'name': 'Strength'}, {'name': 'Cardio'}, {'name': 'Yoga'},
  ]),
];

Widget wrapWithApp(Widget child, {List<Override>? overrides}) {
  return ProviderScope(
    overrides: overrides ?? defaultOverrides(),
    child: MaterialApp(
      home: Scaffold(body: child),
    ),
  );
}

/// Call this in testWidgets to set a wide surface before pumping.
Future<void> setWideSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(2560, 1440);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
}
