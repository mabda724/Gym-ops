import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/member.dart';
import '../models/purchase.dart';
import '../models/coach.dart';
import '../models/models.dart';
import '../repositories/member_repository.dart';
import '../repositories/purchase_repository.dart';
import '../repositories/coach_repository.dart';
import '../repositories/subscription_repository.dart';
import '../use_cases/member_use_cases.dart';
import '../use_cases/subscription_use_cases.dart';
import '../services/auth_service.dart';
import '../services/supabase_service.dart';

// ═══════════════════════════════════════════════════════════════
// REPOSITORY PROVIDERS
// ═══════════════════════════════════════════════════════════════

/// Supabase client — shared across all repositories.
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

/// Repositories — each depends only on the Supabase client.
final memberRepositoryProvider = Provider<MemberRepository>(
  (ref) => MemberRepository(client: ref.watch(supabaseClientProvider)),
);

final purchaseRepositoryProvider = Provider<PurchaseRepository>(
  (ref) => PurchaseRepository(client: ref.watch(supabaseClientProvider)),
);

final coachRepositoryProvider = Provider<CoachRepository>(
  (ref) => CoachRepository(client: ref.watch(supabaseClientProvider)),
);

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>(
  (ref) => SubscriptionRepository(client: ref.watch(supabaseClientProvider)),
);

// ═══════════════════════════════════════════════════════════════
// USE CASE PROVIDERS
// ═══════════════════════════════════════════════════════════════

final createMemberUseCaseProvider = Provider<CreateMemberUseCase>(
  (ref) => CreateMemberUseCase(ref.watch(memberRepositoryProvider)),
);

final updateMemberUseCaseProvider = Provider<UpdateMemberUseCase>(
  (ref) => UpdateMemberUseCase(ref.watch(memberRepositoryProvider)),
);

final blockMemberUseCaseProvider = Provider<BlockMemberUseCase>(
  (ref) => BlockMemberUseCase(ref.watch(memberRepositoryProvider)),
);

final unblockMemberUseCaseProvider = Provider<UnblockMemberUseCase>(
  (ref) => UnblockMemberUseCase(ref.watch(memberRepositoryProvider)),
);

final getFilteredMembersUseCaseProvider = Provider<GetFilteredMembersUseCase>(
  (ref) => GetFilteredMembersUseCase(ref.watch(memberRepositoryProvider)),
);

final getMemberStatsUseCaseProvider = Provider<GetMemberStatsUseCase>(
  (ref) => GetMemberStatsUseCase(ref.watch(memberRepositoryProvider)),
);

final createSubscriptionUseCaseProvider = Provider<CreateSubscriptionUseCase>(
  (ref) => CreateSubscriptionUseCase(ref.watch(subscriptionRepositoryProvider)),
);

final getSubscriptionStatsUseCaseProvider =
    Provider<GetSubscriptionStatsUseCase>(
  (ref) => GetSubscriptionStatsUseCase(ref.watch(subscriptionRepositoryProvider)),
);

// ═══════════════════════════════════════════════════════════════
// ASYNC NOTIFIER PROVIDERS — proper state management
// ═══════════════════════════════════════════════════════════════

/// Members state — replaces the old FutureProvider + refresh counter pattern.
final membersProvider =
    AsyncNotifierProvider<MembersNotifier, List<Member>>(
  MembersNotifier.new,
);

class MembersNotifier extends AsyncNotifier<List<Member>> {
  @override
  Future<List<Member>> build() async {
    final repo = ref.read(memberRepositoryProvider);
    return repo.getAll();
  }

  /// Refresh the members list.
  Future<void> refresh() async => ref.invalidateSelf();

  /// Create a member and refresh the list.
  Future<Member> createMember({
    required String firstName,
    required String lastName,
    String email = '',
    String phone = '',
    String branch = '',
    String subscriptionPlan = 'Standard',
    String notes = '',
    String trainingCategory = '',
    String photoUrl = '',
  }) async {
    final useCase = ref.read(createMemberUseCaseProvider);
    final member = await useCase(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      branch: branch,
      subscriptionPlan: subscriptionPlan,
      notes: notes,
      trainingCategory: trainingCategory,
      photoUrl: photoUrl,
    );
    await refresh();
    return member;
  }

  /// Update a member and refresh the list.
  Future<Member> updateMember(String id, Map<String, dynamic> data) async {
    final repo = ref.read(memberRepositoryProvider);
    final member = await repo.update(id, data);
    await refresh();
    return member;
  }

  /// Block a member and refresh.
  Future<Member> blockMember(String memberId, String reason) async {
    final useCase = ref.read(blockMemberUseCaseProvider);
    final member = await useCase(memberId: memberId, reason: reason);
    await refresh();
    return member;
  }

  /// Unblock a member and refresh.
  Future<Member> unblockMember(String memberId) async {
    final useCase = ref.read(unblockMemberUseCaseProvider);
    final member = await useCase(memberId: memberId);
    await refresh();
    return member;
  }
}

/// Purchases state.
final purchasesProvider =
    AsyncNotifierProvider<PurchasesNotifier, List<Purchase>>(
  PurchasesNotifier.new,
);

class PurchasesNotifier extends AsyncNotifier<List<Purchase>> {
  @override
  Future<List<Purchase>> build() async {
    final repo = ref.read(purchaseRepositoryProvider);
    return repo.getAll();
  }

  Future<void> refresh() async => ref.invalidateSelf();
}

/// Coaches state.
final coachesProvider =
    AsyncNotifierProvider<CoachesNotifier, List<Coach>>(
  CoachesNotifier.new,
);

class CoachesNotifier extends AsyncNotifier<List<Coach>> {
  @override
  Future<List<Coach>> build() async {
    final repo = ref.read(coachRepositoryProvider);
    return repo.getAll();
  }

  Future<void> refresh() async => ref.invalidateSelf();
}

/// Subscriptions state.
final subscriptionsProvider =
    AsyncNotifierProvider<SubscriptionsNotifier, List<SubscriptionPlan>>(
  SubscriptionsNotifier.new,
);

class SubscriptionsNotifier extends AsyncNotifier<List<SubscriptionPlan>> {
  @override
  Future<List<SubscriptionPlan>> build() async {
    final repo = ref.read(subscriptionRepositoryProvider);
    return repo.getAll();
  }

  Future<void> refresh() async => ref.invalidateSelf();
}

// ═══════════════════════════════════════════════════════════════
// UI STATE PROVIDERS
// ═══════════════════════════════════════════════════════════════

/// Current authenticated user.
final currentUserProvider = StateProvider<AppUser?>((ref) => null);

/// Theme mode toggle.
final isDarkProvider = StateProvider<bool>((ref) => true);

/// Active navigation page.
final currentPageProvider = StateProvider<String>((ref) => 'dashboard');

/// Selected branch filter (shared across screens).
final selectedBranchProvider = StateProvider<String>((ref) => 'All Branches');

/// Derived auth state.
final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null;
});

final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.isAdmin ?? false;
});

/// Auth actions.
final authActionsProvider = Provider<AuthService>((ref) => authService);

// ═══════════════════════════════════════════════════════════════
// CONVENIENCE REFRESHERS (for backward compatibility during migration)
// ═══════════════════════════════════════════════════════════════

void refreshMembers(WidgetRef ref) {
  ref.read(membersProvider.notifier).refresh();
}

void refreshPurchases(WidgetRef ref) {
  ref.read(purchasesProvider.notifier).refresh();
}

void refreshCoaches(WidgetRef ref) {
  ref.read(coachesProvider.notifier).refresh();
}

void refreshSubscriptions(WidgetRef ref) {
  ref.read(subscriptionsProvider.notifier).refresh();
}

// ═══════════════════════════════════════════════════════════════
// LEGACY PROVIDERS — SupabaseService for screens not yet migrated
// ═══════════════════════════════════════════════════════════════

final supabaseServiceProvider = Provider<SupabaseService>(
  (ref) => SupabaseService(),
);

// ═══════════════════════════════════════════════════════════════
// EMAIL / LICENSE / AUDIT / SCHEDULE providers
// Migrate these to AsyncNotifierProviders in follow-up work.
// ═══════════════════════════════════════════════════════════════

final _emailRefreshProvider = StateProvider<int>((ref) => 0);
final emailConfigProvider = FutureProvider<EmailConfig?>((ref) async {
  ref.watch(_emailRefreshProvider);
  return ref.read(supabaseServiceProvider).getEmailConfig();
});
final emailRecipientsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  ref.watch(_emailRefreshProvider);
  return ref.read(supabaseServiceProvider).allEmailRecipients();
});
final emailSchedulesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  ref.watch(_emailRefreshProvider);
  return ref.read(supabaseServiceProvider).allEmailSchedules();
});
final emailLogProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  ref.watch(_emailRefreshProvider);
  return ref.read(supabaseServiceProvider).allEmailLog();
});
void refreshEmail(WidgetRef ref) {
  ref.read(_emailRefreshProvider.notifier).state++;
}

final _auditRefreshProvider = StateProvider<int>((ref) => 0);
final auditLogsProvider = FutureProvider<List<AuditLog>>((ref) async {
  ref.watch(_auditRefreshProvider);
  return ref.read(supabaseServiceProvider).allAuditLogs();
});

final rolesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.read(supabaseServiceProvider).allRoles();
});

final trainingCategoriesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.read(supabaseServiceProvider).allTrainingCategories();
});

final _scheduleRefreshProvider = StateProvider<int>((ref) => 0);
final scheduleProvider = FutureProvider<List<ScheduleSession>>((ref) async {
  ref.watch(_scheduleRefreshProvider);
  return ref.read(supabaseServiceProvider).allScheduleSessions();
});
void refreshSchedule(WidgetRef ref) {
  ref.read(_scheduleRefreshProvider.notifier).state++;
}

final _analyticsRefreshProvider = StateProvider<int>((ref) => 0);
final analyticsStatsProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  ref.watch(_analyticsRefreshProvider);
  return ref.read(supabaseServiceProvider).getAnalyticsStats();
});
void refreshAnalytics(WidgetRef ref) {
  ref.read(_analyticsRefreshProvider.notifier).state++;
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
