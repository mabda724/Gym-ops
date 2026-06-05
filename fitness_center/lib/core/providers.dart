import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models/models.dart';
import 'models/member.dart';
import 'models/purchase.dart';
import 'models/coach.dart';
import 'services/supabase_service.dart';
import 'services/auth_service.dart';

final supabaseServiceProvider = Provider<SupabaseService>((ref) => SupabaseService());

final currentUserProvider = StateProvider<AppUser?>((ref) => null);
final isDarkProvider = StateProvider<bool>((ref) => true);
final currentPageProvider = StateProvider<String>((ref) => 'dashboard');
final selectedBranchProvider = StateProvider<String>((ref) => 'All Branches');

// Auth state
final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null;
});

final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.isAdmin ?? false;
});

// Auth actions
final authActionsProvider = Provider<AuthService>((ref) => authService);

// Members
final _membersRefreshProvider = StateProvider<int>((ref) => 0);
final membersProvider = FutureProvider<List<Member>>((ref) async {
  ref.watch(_membersRefreshProvider);
  return ref.read(supabaseServiceProvider).allMembers();
});
void refreshMembers(WidgetRef ref) {
  ref.read(_membersRefreshProvider.notifier).state++;
}

// Purchases
final _purchasesRefreshProvider = StateProvider<int>((ref) => 0);
final purchasesProvider = FutureProvider<List<Purchase>>((ref) async {
  ref.watch(_purchasesRefreshProvider);
  return ref.read(supabaseServiceProvider).allPurchases();
});
void refreshPurchases(WidgetRef ref) {
  ref.read(_purchasesRefreshProvider.notifier).state++;
}

// Coaches
final _coachesRefreshProvider = StateProvider<int>((ref) => 0);
final coachesProvider = FutureProvider<List<Coach>>((ref) async {
  ref.watch(_coachesRefreshProvider);
  return ref.read(supabaseServiceProvider).allCoaches();
});
void refreshCoaches(WidgetRef ref) {
  ref.read(_coachesRefreshProvider.notifier).state++;
}

// Subscriptions
final _subscriptionsRefreshProvider = StateProvider<int>((ref) => 0);
final subscriptionsProvider = FutureProvider<List<SubscriptionPlan>>((ref) async {
  ref.watch(_subscriptionsRefreshProvider);
  return ref.read(supabaseServiceProvider).allSubscriptions();
});
void refreshSubscriptions(WidgetRef ref) {
  ref.read(_subscriptionsRefreshProvider.notifier).state++;
}

// Licenses
final _licensesRefreshProvider = StateProvider<int>((ref) => 0);
final licensesProvider = FutureProvider<List<License>>((ref) async {
  ref.watch(_licensesRefreshProvider);
  return ref.read(supabaseServiceProvider).allLicenses();
});
void refreshLicenses(WidgetRef ref) {
  ref.read(_licensesRefreshProvider.notifier).state++;
}

final activeLicenseProvider = FutureProvider<License?>((ref) async {
  ref.watch(_licensesRefreshProvider);
  return ref.read(supabaseServiceProvider).activeLicense();
});

// Users
final _usersRefreshProvider = StateProvider<int>((ref) => 0);
final usersProvider = FutureProvider<List<AppUser>>((ref) async {
  ref.watch(_usersRefreshProvider);
  return ref.read(supabaseServiceProvider).allUsers();
});
void refreshUsers(WidgetRef ref) {
  ref.read(_usersRefreshProvider.notifier).state++;
}

// Email
final _emailRefreshProvider = StateProvider<int>((ref) => 0);
final emailConfigProvider = FutureProvider<EmailConfig?>((ref) async {
  ref.watch(_emailRefreshProvider);
  return ref.read(supabaseServiceProvider).getEmailConfig();
});
final emailRecipientsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  ref.watch(_emailRefreshProvider);
  return ref.read(supabaseServiceProvider).allEmailRecipients();
});
final emailSchedulesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  ref.watch(_emailRefreshProvider);
  return ref.read(supabaseServiceProvider).allEmailSchedules();
});
final emailLogProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  ref.watch(_emailRefreshProvider);
  return ref.read(supabaseServiceProvider).allEmailLog();
});
void refreshEmail(WidgetRef ref) {
  ref.read(_emailRefreshProvider.notifier).state++;
}

// Audit
final _auditRefreshProvider = StateProvider<int>((ref) => 0);
final auditLogsProvider = FutureProvider<List<AuditLog>>((ref) async {
  ref.watch(_auditRefreshProvider);
  return ref.read(supabaseServiceProvider).allAuditLogs();
});

// Roles
final rolesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.read(supabaseServiceProvider).allRoles();
});

// Training categories
final trainingCategoriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.read(supabaseServiceProvider).allTrainingCategories();
});

// Schedule
final _scheduleRefreshProvider = StateProvider<int>((ref) => 0);
final scheduleProvider = FutureProvider<List<ScheduleSession>>((ref) async {
  ref.watch(_scheduleRefreshProvider);
  return ref.read(supabaseServiceProvider).allScheduleSessions();
});
void refreshSchedule(WidgetRef ref) {
  ref.read(_scheduleRefreshProvider.notifier).state++;
}

// Analytics stats
final _analyticsRefreshProvider = StateProvider<int>((ref) => 0);
final analyticsStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  ref.watch(_analyticsRefreshProvider);
  return ref.read(supabaseServiceProvider).getAnalyticsStats();
});
void refreshAnalytics(WidgetRef ref) {
  ref.read(_analyticsRefreshProvider.notifier).state++;
}
