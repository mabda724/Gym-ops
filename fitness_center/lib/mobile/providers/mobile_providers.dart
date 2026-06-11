// ═══════════════════════════════════════════════════════════════
// Gym Pro Max - Mobile Providers (Riverpod)
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/models.dart';
import '../models/mobile_models.dart';
import '../services/mobile_supabase_service.dart';

// ─── Service ───────────────────────────────────────────────
final mobileServiceProvider = Provider<MobileSupabaseService>((ref) => MobileSupabaseService());

// ─── Current Mobile User ───────────────────────────────────
class MobileUser {
  final String id;
  final String username;
  final String fullName;
  final String email;
  final String role; // 'trainer' | 'trainee' | 'staff'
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

  bool get isTrainer => role == 'trainer';
  bool get isTrainee => role == 'trainee';
  String get initials {
    if (fullName.isEmpty) return 'U';
    final parts = fullName.trim().split(' ');
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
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

class MobileAuthNotifier extends StateNotifier<MobileUser?> {
  MobileAuthNotifier() : super(null);

  Future<void> login(String username, String password, {String? role}) async {
    final svc = MobileSupabaseService();
    final r = await svc.login(username, password, role: role);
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
      final svc = MobileSupabaseService();
      final r = await svc.getUserProfile(id);
      if (r != null) {
        state = MobileUser.fromJson(r);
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
    final svc = MobileSupabaseService();
    await svc.logout();
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('mobile_user_id');
    await prefs.remove('mobile_user_role');
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (state == null) return;
    final svc = MobileSupabaseService();
    await svc.updateUserProfile(state!.id, data);
    state = MobileUser.fromJson({...state!.raw, ...data});
  }
}

final mobileAuthProvider = StateNotifierProvider<MobileAuthNotifier, MobileUser?>((ref) {
  return MobileAuthNotifier();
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

final mobileDarkProvider = StateNotifierProvider<MobileThemeNotifier, bool>((ref) {
  return MobileThemeNotifier();
});

// ─── Refresh Counters ──────────────────────────────────────
final workoutRefreshProvider = StateProvider<int>((ref) => 0);
final nutritionRefreshProvider = StateProvider<int>((ref) => 0);
final subscriptionRefreshProvider = StateProvider<int>((ref) => 0);
final helpRequestRefreshProvider = StateProvider<int>((ref) => 0);
final attendanceRefreshProvider = StateProvider<int>((ref) => 0);
final notificationRefreshProvider = StateProvider<int>((ref) => 0);
final tipRefreshProvider = StateProvider<int>((ref) => 0);

// ─── Trainer Plans ─────────────────────────────────────────
final trainerPlansProvider = FutureProvider.family<List<TrainerPlan>, String?>((ref, trainerId) async {
  ref.watch(subscriptionRefreshProvider);
  return ref.read(mobileServiceProvider).listTrainerPlans(trainerId: trainerId);
});

// ─── Trainer Subscriptions ─────────────────────────────────
final mySubscriptionsProvider = FutureProvider.family<List<TrainerSubscription>, String>((ref, traineeId) async {
  ref.watch(subscriptionRefreshProvider);
  return ref.read(mobileServiceProvider).listSubscriptions(traineeId: traineeId);
});

final myActiveSubscriptionProvider = FutureProvider.family<TrainerSubscription?, String>((ref, traineeId) async {
  ref.watch(subscriptionRefreshProvider);
  return ref.read(mobileServiceProvider).getActiveSubscriptionForTrainee(traineeId);
});

final trainerSubscribersProvider = FutureProvider.family<List<TrainerSubscription>, String>((ref, trainerId) async {
  ref.watch(subscriptionRefreshProvider);
  return ref.read(mobileServiceProvider).listSubscriptions(trainerId: trainerId);
});

// ─── Coach Help Requests ───────────────────────────────────
final helpRequestsProvider = FutureProvider.family<List<CoachHelpRequest>, String>((ref, userId) async {
  ref.watch(helpRequestRefreshProvider);
  final user = ref.watch(mobileAuthProvider);
  if (user == null) return [];
  final svc = ref.read(mobileServiceProvider);
  if (user.isTrainer) {
    return svc.listHelpRequests(trainerId: userId);
  } else {
    return svc.listHelpRequests(traineeId: userId);
  }
});

final pendingHelpRequestsCountProvider = FutureProvider.family<int, String>((ref, trainerId) async {
  final list = await ref.read(mobileServiceProvider).listHelpRequests(trainerId: trainerId, status: 'pending');
  return list.length;
});

// ─── Workout Programs ──────────────────────────────────────
final workoutProgramsProvider = FutureProvider.family<List<WorkoutProgram>, String?>((ref, trainerId) async {
  ref.watch(workoutRefreshProvider);
  return ref.read(mobileServiceProvider).listWorkoutPrograms(trainerId: trainerId);
});

final workoutProgramProvider = FutureProvider.family<WorkoutProgram?, String>((ref, programId) async {
  ref.watch(workoutRefreshProvider);
  return ref.read(mobileServiceProvider).getWorkoutProgram(programId);
});

final workoutDaysProvider = FutureProvider.family<List<WorkoutDay>, String>((ref, programId) async {
  return ref.read(mobileServiceProvider).listWorkoutDays(programId);
});

final workoutExercisesProvider = FutureProvider.family<List<WorkoutExercise>, String>((ref, dayId) async {
  return ref.read(mobileServiceProvider).listExercises(dayId);
});

final myTraineeProgramProvider = FutureProvider.family<TraineeProgram?, String>((ref, traineeId) async {
  ref.watch(workoutRefreshProvider);
  return ref.read(mobileServiceProvider).getActiveTraineeProgram(traineeId);
});

// ─── Workout Logs ──────────────────────────────────────────
final workoutLogsProvider = FutureProvider.family<List<WorkoutLog>, String>((ref, traineeId) async {
  ref.watch(workoutRefreshProvider);
  return ref.read(mobileServiceProvider).listWorkoutLogs(traineeId: traineeId, limitDays: 90);
});

// ─── Nutrition Plans ───────────────────────────────────────
final nutritionPlansProvider = FutureProvider.family<List<NutritionPlan>, String>((ref, traineeId) async {
  ref.watch(nutritionRefreshProvider);
  return ref.read(mobileServiceProvider).listNutritionPlans(traineeId: traineeId);
});

final activeNutritionPlanProvider = FutureProvider.family<NutritionPlan?, String>((ref, traineeId) async {
  ref.watch(nutritionRefreshProvider);
  final plans = await ref.read(mobileServiceProvider).listNutritionPlans(traineeId: traineeId, activeOnly: true);
  return plans.isNotEmpty ? plans.first : null;
});

final nutritionMealsProvider = FutureProvider.family<List<NutritionMeal>, String>((ref, planId) async {
  return ref.read(mobileServiceProvider).listMeals(planId);
});

// ─── Tips ──────────────────────────────────────────────────
final tipsProvider = FutureProvider.family<List<Tip>, String?>((ref, trainerId) async {
  ref.watch(tipRefreshProvider);
  return ref.read(mobileServiceProvider).listTips(trainerId: trainerId);
});

// ─── Attendance ────────────────────────────────────────────
final activeCheckInProvider = FutureProvider.family<AttendanceLog?, String>((ref, userId) async {
  ref.watch(attendanceRefreshProvider);
  return ref.read(mobileServiceProvider).getActiveCheckIn(userId);
});

final attendanceHistoryProvider = FutureProvider.family<List<AttendanceLog>, String>((ref, userId) async {
  ref.watch(attendanceRefreshProvider);
  return ref.read(mobileServiceProvider).listAttendance(userId: userId, limitDays: 30);
});

// ─── Notifications ─────────────────────────────────────────
final notificationsProvider = FutureProvider.family<List<AppNotification>, String>((ref, userId) async {
  ref.watch(notificationRefreshProvider);
  return ref.read(mobileServiceProvider).listNotifications(userId);
});

final unreadCountProvider = FutureProvider.family<int, String>((ref, userId) async {
  ref.watch(notificationRefreshProvider);
  return ref.read(mobileServiceProvider).unreadNotificationsCount(userId);
});

// ─── Progress ──────────────────────────────────────────────
final progressProvider = FutureProvider.family<List<ProgressMeasurement>, String>((ref, traineeId) async {
  ref.watch(workoutRefreshProvider);
  return ref.read(mobileServiceProvider).listProgress(traineeId, limitDays: 180);
});

// ─── Trainer Directory (for trainees to find trainers) ─────
final trainerDirectoryProvider = FutureProvider<List<TrainerProfile>>((ref) async {
  return ref.read(mobileServiceProvider).listTrainerProfiles(acceptingOnly: true);
});

final trainerProfileProvider = FutureProvider.family<TrainerProfile?, String>((ref, userId) async {
  return ref.read(mobileServiceProvider).getTrainerProfile(userId);
});

// ─── Trainer Search ────────────────────────────────────────
final trainerSearchQueryProvider = StateProvider<String>((ref) => '');
final trainerSearchResultsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final q = ref.watch(trainerSearchQueryProvider);
  if (q.trim().isEmpty) return [];
  return ref.read(mobileServiceProvider).searchTrainers(q);
});

// ─── Stats Helpers ─────────────────────────────────────────
final trainerStatsProvider = FutureProvider.family<Map<String, int>, String>((ref, trainerId) async {
  final svc = ref.read(mobileServiceProvider);
  final subs = await svc.listSubscriptions(trainerId: trainerId);
  final active = subs.where((s) => s.isActive).length;
  final helpReqs = await svc.listHelpRequests(trainerId: trainerId);
  final pending = helpReqs.where((r) => r.status == HelpRequestStatus.pending).length;
  final tips = await svc.listTips(trainerId: trainerId);
  return {
    'totalSubscribers': subs.length,
    'activeSubscribers': active,
    'pendingRequests': pending,
    'totalTips': tips.length,
  };
});

final traineeStatsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, traineeId) async {
  final svc = ref.read(mobileServiceProvider);
  final sub = await svc.getActiveSubscriptionForTrainee(traineeId);
  final logs = await svc.listWorkoutLogs(traineeId: traineeId, limitDays: 30);
  final plans = await svc.listNutritionPlans(traineeId: traineeId, activeOnly: true);
  final helpReqs = await svc.listHelpRequests(traineeId: traineeId);
  final att = await svc.listAttendance(userId: traineeId, limitDays: 30);

  final totalMinutes = logs.fold<int>(0, (s, l) => s + (l.durationMinutes ?? 0));
  final totalCalories = logs.fold<int>(0, (s, l) => s + (l.caloriesBurned ?? 0));

  return {
    'hasActiveSubscription': sub != null,
    'activeSubscription': sub,
    'workoutsThisMonth': logs.length,
    'totalMinutesThisMonth': totalMinutes,
    'totalCaloriesThisMonth': totalCalories,
    'hasNutritionPlan': plans.isNotEmpty,
    'helpRequestsCount': helpReqs.length,
    'attendanceThisMonth': att.length,
  };
});
