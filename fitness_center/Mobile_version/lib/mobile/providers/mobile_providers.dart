// ═══════════════════════════════════════════════════════════════
// Mobile Providers (Riverpod) — Role auto-detected from DB
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/mobile_models.dart';
import '../services/mobile_supabase_service.dart';

// ─── Service ───────────────────────────────────────────────
final mobileServiceProvider = Provider<MobileSupabaseService>(
  (ref) => MobileSupabaseService(),
);

// ─── User States (Pillar 1: User-State Adaptive Logic) ─────
enum UserState { new_user, repeat_user, super_user }

// ─── Current Mobile User ───────────────────────────────────
class MobileUser {
  final String id;
  final String username;
  final String fullName;
  final String email;
  final String role;
  final String? phone;
  final String? avatarUrl;
  final String? branch;
  final Map<String, dynamic> raw;

  const MobileUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    required this.role,
    this.phone,
    this.avatarUrl,
    this.branch,
    required this.raw,
  });

  String get customerId => id;

  String get firstName => fullName.split(' ').first;

  UserState get userState {
    final r = raw['user_state'] as String?;
    switch (r) {
      case 'repeat_user':
        return UserState.repeat_user;
      case 'super_user':
        return UserState.super_user;
      default:
        return UserState.new_user;
    }
  }

  bool get isTrainer => role == 'trainer';
  bool get isTrainee => role == 'trainee';
  bool get isDeveloper => role == 'developer';
  String get initials {
    if (fullName.isEmpty) return 'U';
    final parts = fullName.trim().split(' ');
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  factory MobileUser.fromJson(Map<String, dynamic> j) => MobileUser(
    id: j['id'] ?? '',
    username: j['username'] ?? '',
    fullName: j['full_name'] ?? '',
    email: j['email'] ?? '',
    role: j['mobile_role'] ?? 'staff',
    phone: j['phone'],
    avatarUrl: j['avatar_url'],
    branch: j['branch'],
    raw: j,
  );
}

/// Shell scaffold key — set by [MobileMainShell] for drawer access from tabs.
final mobileShellScaffoldKeyProvider =
    StateProvider<GlobalKey<ScaffoldState>?>((ref) => null);

class MobileAuthNotifier extends StateNotifier<MobileUser?> {
  MobileAuthNotifier(this._ref) : super(null);

  final Ref _ref;

  MobileSupabaseService get _svc => _ref.read(mobileServiceProvider);

  /// Login — auto-detects role from DB mobile_role column
  Future<void> login(String username, String password) async {
    final r = await _svc.login(username, password);
    if (r != null) {
      state = MobileUser.fromJson(r);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mobile_user_id', state!.id);
      await prefs.setString('mobile_user_role', state!.role);
    }
  }

  Future<void> tryRestore() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('mobile_user_id');
    if (id == null) return;
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) {
        await prefs.remove('mobile_user_id');
        await prefs.remove('mobile_user_role');
        return;
      }
      // Check if session is expired
      if (session.isExpired) {
        await prefs.remove('mobile_user_id');
        await prefs.remove('mobile_user_role');
        return;
      }
      final r = await _svc.getUserProfile(id);
      if (r != null) {
        final mobileRole = r['mobile_role'];
        if (mobileRole != null && mobileRole != 'staff') {
          state = MobileUser.fromJson(r);
        }
      } else {
        await prefs.remove('mobile_user_id');
        await prefs.remove('mobile_user_role');
      }
    } catch (_) {
      await prefs.remove('mobile_user_id');
      await prefs.remove('mobile_user_role');
    }
  }

  Future<void> logout() async {
    await _svc.logout();
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('mobile_user_id');
    await prefs.remove('mobile_user_role');
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (state == null) return;
    await _svc.updateUserProfile(state!.id, data);
    state = MobileUser.fromJson({...state!.raw, ...data});
  }
}

final mobileAuthProvider =
    StateNotifierProvider<MobileAuthNotifier, MobileUser?>((ref) {
      return MobileAuthNotifier(ref);
    });

final isMobileAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(mobileAuthProvider) != null;
});

// ─── Theme ─────────────────────────────────────────────────
class MobileThemeNotifier extends StateNotifier<bool> {
  MobileThemeNotifier() : super(true);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('mobile_is_dark') ?? true;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mobile_is_dark', state);
  }
}

final mobileDarkProvider = StateNotifierProvider<MobileThemeNotifier, bool>((
  ref,
) {
  return MobileThemeNotifier();
});

// ─── Data Providers (async loading from Supabase) ──────────

/// Members list — for trainer dashboard
final membersProvider = FutureProvider<List<MobileMember>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getMembers(status: 'active');
});

/// Members by coach — for trainer showing their trainees
final membersByCoachProvider =
    FutureProvider.family<List<MobileMember>, String>((ref, coachId) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getMembersByCoach(coachId);
    });

/// Coaches list
final coachesProvider = FutureProvider<List<MobileCoach>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getCoaches(status: 'active');
});

/// Training types (workout catalog)
final trainingTypesProvider = FutureProvider<List<MobileTrainingType>>((
  ref,
) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getTrainingTypes();
});

/// Training types by category
final trainingTypesByCategoryProvider =
    FutureProvider.family<List<MobileTrainingType>, String>((
      ref,
      category,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getTrainingTypes(category: category);
    });

/// Training categories
final trainingCategoriesProvider = FutureProvider<List<MobileTrainingCategory>>(
  (ref) async {
    final svc = ref.watch(mobileServiceProvider);
    return svc.getTrainingCategories();
  },
);

/// Schedule sessions
final scheduleSessionsProvider = FutureProvider<List<MobileScheduleSession>>((
  ref,
) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getScheduleSessions();
});

/// Nutrition plans for a member
final nutritionPlansProvider =
    FutureProvider.family<List<MobileNutritionPlan>, String>((
      ref,
      memberId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getNutritionPlans(memberId: memberId, status: 'active');
    });

/// Nutrition meals for a plan
final nutritionMealsProvider =
    FutureProvider.family<List<MobileNutritionMeal>, String>((
      ref,
      planId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getNutritionMeals(planId);
    });

/// Analytics for a member
final analyticsProvider = FutureProvider.family<List<MobileAnalytics>, String>((
  ref,
  memberId,
) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getAnalytics(memberId);
});

/// Analytics summary for a member
final analyticsSummaryProvider =
    FutureProvider.family<Map<String, double>, String>((ref, memberId) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getAnalyticsSummary(memberId);
    });

/// Dashboard stats
final dashboardStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  final members = await svc.getActiveMemberCount();
  final coaches = await svc.getActiveCoachCount();
  final trainingTypes = await svc.getTrainingTypeCount();
  final sessions = await svc.getScheduleSessionCount();
  return {
    'members': members,
    'coaches': coaches,
    'trainingTypes': trainingTypes,
    'sessions': sessions,
  };
});

/// Gym branches
final branchesProvider = FutureProvider<List<MobileBranch>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getBranches();
});

/// Attendance history for a member
final attendanceHistoryProvider =
    FutureProvider.family<List<MobileAttendanceLog>, String>((
      ref,
      memberId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getAttendanceHistory(memberId);
    });

/// Products for shop
final productsProvider = FutureProvider<List<MobileProduct>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getProducts();
});

/// Products by category
final productsByCategoryProvider =
    FutureProvider.family<List<MobileProduct>, String>((ref, category) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getProducts(category: category);
    });

/// Workout plans for a member
final workoutPlansProvider =
    FutureProvider.family<List<MobileWorkoutPlan>, String>((
      ref,
      memberId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getWorkoutPlans(memberId: memberId);
    });

/// Workout plans created by trainer
final trainerWorkoutPlansProvider =
    FutureProvider.family<List<MobileWorkoutPlan>, String>((
      ref,
      trainerId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getWorkoutPlans(trainerId: trainerId);
    });

/// Workout logs for a member
final workoutLogsProvider =
    FutureProvider.family<List<MobileWorkoutLog>, String>((
      ref,
      memberId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getWorkoutLogs(memberId);
    });

/// Progress measurements for a member
final progressMeasurementsProvider =
    FutureProvider.family<List<MobileProgressMeasurement>, String>((
      ref,
      memberId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getProgressMeasurements(memberId);
    });

/// Orders for a member
final ordersProvider = FutureProvider.family<List<MobileProductOrder>, String>((
  ref,
  memberId,
) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getOrders(memberId);
});

/// Sessions for a trainee
final traineeSessionsProvider = FutureProvider.family<List<dynamic>, String>((
  ref,
  traineeId,
) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getTraineeSessions(traineeId);
});

/// Tips for trainers
final tipsProvider = FutureProvider<List<dynamic>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getTips();
});

/// Reviews for trainers
final reviewsProvider = FutureProvider<List<dynamic>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getReviews();
});

/// Licenses (developer)
final licensesProvider = FutureProvider<List<dynamic>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getLicenses();
});

/// Audit log (developer)
final auditLogProvider = FutureProvider<List<dynamic>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getAuditLog();
});

/// All admin users (developer management)
final adminUsersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getUsers();
});

/// Developer dashboard stats
final developerStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getDeveloperStats();
});

/// Customer services for a customer
final customerServicesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, customerId) async {
  final svc = ref.watch(mobileServiceProvider);
  return svc.getCustomerServices(customerId);
});

/// Notifications for a user
final notificationsProvider =
    FutureProvider.family<List<MobileAppNotification>, String>((
      ref,
      userId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getNotifications(userId);
    });

/// Unread notification count
final unreadNotificationCountProvider =
    FutureProvider.family<int, String>((ref, userId) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getUnreadNotificationCount(userId);
    });

/// Bookings for a member
final classBookingsProvider =
    FutureProvider.family<List<MobileClassBooking>, String>((
      ref,
      memberId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getBookings(memberId);
    });

// ─── Refresh Counters ──────────────────────────────────────
final workoutRefreshProvider = StateProvider<int>((ref) => 0);
final nutritionRefreshProvider = StateProvider<int>((ref) => 0);
final subscriptionRefreshProvider = StateProvider<int>((ref) => 0);
final helpRequestRefreshProvider = StateProvider<int>((ref) => 0);
final attendanceRefreshProvider = StateProvider<int>((ref) => 0);
final notificationRefreshProvider = StateProvider<int>((ref) => 0);
final tipRefreshProvider = StateProvider<int>((ref) => 0);
final developerRefreshProvider = StateProvider<int>((ref) => 0);
