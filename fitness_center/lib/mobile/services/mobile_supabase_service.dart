// ═══════════════════════════════════════════════════════════════
// Gym Pro Max - Mobile Supabase Service
// Trainer & Trainee data access
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../core/models/models.dart';
import '../models/mobile_models.dart';

class MobileSupabaseService {
  late final SupabaseClient _client;
  final _uuid = const Uuid();

  static const _safeProfileColumns =
      'id,username,full_name,email,phone,avatar_url,branch,branch_id,role,mobile_role,is_active,can_manage_permissions,created_at,last_login,fcm_token';

  MobileSupabaseService() {
    _client = Supabase.instance.client;
  }

  String _currentUserId() => _client.auth.currentUser?.id ?? '';

  // ───────────────────────────────────────────────────────────
  // Authentication (mobile_role aware)
  // ───────────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> login(String username, String password, {String? role}) async {
    if (username.isEmpty || username.length > 50 || password.isEmpty || password.length > 128) {
      return null;
    }
    try {
      final sanitizedUsername = username.replaceAll(RegExp(r'[^a-zA-Z0-9_.@-]'), '');

      // First, look up the user by username to get the actual email
      var userRecord = await _client
          .from('admin_users')
          .select('id, username, email, full_name, mobile_role, is_active')
          .eq('username', sanitizedUsername)
          .maybeSingle();

      if (userRecord == null) return null;

      // Check if user is active
      final isActive = userRecord['is_active'];
      if (isActive != true && isActive != 1) return null;

      // Check mobile_role matches selected role
      if (role != null && userRecord['mobile_role'] != role) return null;

      // Use the actual email from the database to sign in
      final actualEmail = userRecord['email'] as String?;
      if (actualEmail == null || actualEmail.isEmpty) return null;

      final authResponse = await _client.auth.signInWithPassword(
        email: actualEmail,
        password: password,
      );
      if (authResponse.user == null) return null;

      // Get full profile
      var response = await _client
          .from('admin_users')
          .select(_safeProfileColumns)
          .eq('id', userRecord['id'])
          .maybeSingle();

      if (response == null) {
        response = userRecord;
      }

      await _client.from('admin_users').update({
        'last_login': DateTime.now().toIso8601String(),
      }).eq('id', response['id']);

      return response;
    } catch (e) {
      debugPrint('Login error: $e');
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } catch (_) {}
  }

  // ───────────────────────────────────────────────────────────
  // User / Profile
  // ───────────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    var r = await _client.from('admin_users').select(_safeProfileColumns).eq('id', userId).maybeSingle();
    if (r == null) {
      r = await _client.from('admin_users').select('*').eq('id', userId).maybeSingle();
    }
    return r;
  }

  static const _allowedProfileFields = {'full_name', 'phone', 'avatar_url', 'fcm_token'};

  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    if (_currentUserId() != userId) return;
    final filtered = Map.fromEntries(
      data.entries.where((e) => _allowedProfileFields.contains(e.key)),
    );
    if (filtered.isEmpty) return;
    await _client.from('admin_users').update(filtered).eq('id', userId);
  }

  // ───────────────────────────────────────────────────────────
  // Trainer Profiles
  // ───────────────────────────────────────────────────────────
  Future<TrainerProfile?> getTrainerProfile(String userId) async {
    final r = await _client
        .from('trainer_profiles')
        .select('*')
        .eq('user_id', userId)
        .maybeSingle();
    return r == null ? null : TrainerProfile.fromJson(r);
  }

  Future<List<TrainerProfile>> listTrainerProfiles({bool? acceptingOnly}) async {
    var q = _client.from('trainer_profiles').select('*, admin_users!trainer_profiles_user_id_fkey(full_name, email, phone, avatar_url, branch)');
    if (acceptingOnly == true) q = q.eq('is_accepting_clients', true);
    final r = await q;
    return (r as List).map((j) => TrainerProfile.fromJson(j)).toList();
  }

  Future<void> upsertTrainerProfile(Map<String, dynamic> data) async {
    final existing = await _client
        .from('trainer_profiles')
        .select('id')
        .eq('user_id', data['user_id'])
        .maybeSingle();
    if (existing != null) {
      await _client.from('trainer_profiles').update(data).eq('id', existing['id']);
    } else {
      data['id'] = _uuid.v4();
      data['created_at'] = DateTime.now().toIso8601String();
      await _client.from('trainer_profiles').insert(data);
    }
  }

  // ───────────────────────────────────────────────────────────
  // Trainer Plans
  // ───────────────────────────────────────────────────────────
  Future<List<TrainerPlan>> listTrainerPlans({String? trainerId}) async {
    var q = _client.from('trainer_plans').select('*').eq('is_active', true);
    if (trainerId != null) q = q.eq('trainer_id', trainerId);
    final r = await q.order('price', ascending: true);
    return (r as List).map((j) => TrainerPlan.fromJson(j)).toList();
  }

  Future<TrainerPlan?> getTrainerPlan(String id) async {
    final r = await _client.from('trainer_plans').select('*').eq('id', id).maybeSingle();
    return r == null ? null : TrainerPlan.fromJson(r);
  }

  Future<String> createTrainerPlan(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    data['is_active'] = true;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('trainer_plans').insert(data);
    return id;
  }

  Future<void> updateTrainerPlan(String id, Map<String, dynamic> data) async {
    await _client.from('trainer_plans').update(data).eq('id', id);
  }

  Future<void> deleteTrainerPlan(String id) async {
    await _client.from('trainer_plans').update({'is_active': false}).eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Trainer Subscriptions
  // ───────────────────────────────────────────────────────────
  Future<List<TrainerSubscription>> listSubscriptions({String? traineeId, String? trainerId}) async {
    var q = _client.from('trainer_subscriptions').select('*');
    if (traineeId != null) q = q.eq('trainee_id', traineeId);
    if (trainerId != null) q = q.eq('trainer_id', trainerId);
    final r = await q.order('created_at', ascending: false);
    return (r as List).map((j) => TrainerSubscription.fromJson(j)).toList();
  }

  Future<TrainerSubscription?> getActiveSubscriptionForTrainee(String traineeId) async {
    final r = await _client
        .from('trainer_subscriptions')
        .select('*')
        .eq('trainee_id', traineeId)
        .eq('status', 'active')
        .gt('expires_at', DateTime.now().toIso8601String())
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return r == null ? null : TrainerSubscription.fromJson(r);
  }

  Future<String> createSubscription(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    data['status'] = 'active';
    data['created_at'] = DateTime.now().toIso8601String();
    if (data['started_at'] == null) data['started_at'] = DateTime.now().toIso8601String();
    await _client.from('trainer_subscriptions').insert(data);
    return id;
  }

  Future<void> updateSubscription(String id, Map<String, dynamic> data) async {
    await _client.from('trainer_subscriptions').update(data).eq('id', id);
  }

  Future<void> cancelSubscription(String id) async {
    await _client.from('trainer_subscriptions').update({'status': 'cancelled'}).eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Coach Help Requests (one-time)
  // ───────────────────────────────────────────────────────────
  Future<List<CoachHelpRequest>> listHelpRequests({String? traineeId, String? trainerId, String? status}) async {
    var q = _client.from('coach_help_requests').select('*');
    if (traineeId != null) q = q.eq('trainee_id', traineeId);
    if (trainerId != null) q = q.eq('trainer_id', trainerId);
    if (status != null) q = q.eq('status', status);
    final r = await q.order('requested_date', ascending: false);
    return (r as List).map((j) => CoachHelpRequest.fromJson(j)).toList();
  }

  Future<CoachHelpRequest?> getHelpRequest(String id) async {
    final r = await _client.from('coach_help_requests').select('*').eq('id', id).maybeSingle();
    return r == null ? null : CoachHelpRequest.fromJson(r);
  }

  Future<String> createHelpRequest(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    data['status'] = 'pending';
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('coach_help_requests').insert(data);
    return id;
  }

  Future<void> respondHelpRequest(String id, {required bool accept, String? response}) async {
    await _client.from('coach_help_requests').update({
      'status': accept ? 'accepted' : 'rejected',
      'trainer_response': response,
      'responded_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  Future<void> completeHelpRequest(String id) async {
    await _client.from('coach_help_requests').update({'status': 'completed'}).eq('id', id);
  }

  Future<void> cancelHelpRequest(String id) async {
    await _client.from('coach_help_requests').update({'status': 'cancelled'}).eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Workout Programs
  // ───────────────────────────────────────────────────────────
  Future<List<WorkoutProgram>> listWorkoutPrograms({String? trainerId, bool? isTemplate}) async {
    var q = _client.from('workout_programs').select('*').eq('is_active', true);
    if (trainerId != null) q = q.eq('trainer_id', trainerId);
    if (isTemplate != null) q = q.eq('is_template', isTemplate);
    final r = await q.order('created_at', ascending: false);
    return (r as List).map((j) => WorkoutProgram.fromJson(j)).toList();
  }

  Future<WorkoutProgram?> getWorkoutProgram(String id) async {
    final r = await _client.from('workout_programs').select('*').eq('id', id).maybeSingle();
    return r == null ? null : WorkoutProgram.fromJson(r);
  }

  Future<String> createWorkoutProgram(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    data['is_active'] = true;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('workout_programs').insert(data);
    return id;
  }

  Future<void> updateWorkoutProgram(String id, Map<String, dynamic> data) async {
    await _client.from('workout_programs').update(data).eq('id', id);
  }

  Future<void> deleteWorkoutProgram(String id) async {
    await _client.from('workout_programs').update({'is_active': false}).eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Workout Days
  // ───────────────────────────────────────────────────────────
  Future<List<WorkoutDay>> listWorkoutDays(String programId) async {
    final r = await _client
        .from('workout_days')
        .select('*')
        .eq('program_id', programId)
        .order('day_number', ascending: true);
    return (r as List).map((j) => WorkoutDay.fromJson(j)).toList();
  }

  Future<String> createWorkoutDay(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    await _client.from('workout_days').insert(data);
    return id;
  }

  Future<void> updateWorkoutDay(String id, Map<String, dynamic> data) async {
    await _client.from('workout_days').update(data).eq('id', id);
  }

  Future<void> deleteWorkoutDay(String id) async {
    await _client.from('workout_days').delete().eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Workout Exercises
  // ───────────────────────────────────────────────────────────
  Future<List<WorkoutExercise>> listExercises(String dayId) async {
    final r = await _client
        .from('workout_exercises')
        .select('*')
        .eq('day_id', dayId)
        .order('sort_order', ascending: true);
    return (r as List).map((j) => WorkoutExercise.fromJson(j)).toList();
  }

  Future<String> createExercise(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    await _client.from('workout_exercises').insert(data);
    return id;
  }

  Future<void> updateExercise(String id, Map<String, dynamic> data) async {
    await _client.from('workout_exercises').update(data).eq('id', id);
  }

  Future<void> deleteExercise(String id) async {
    await _client.from('workout_exercises').delete().eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Trainee Programs (assignment)
  // ───────────────────────────────────────────────────────────
  Future<List<TraineeProgram>> listTraineePrograms(String traineeId, {bool? activeOnly}) async {
    var q = _client.from('trainee_programs').select('*').eq('trainee_id', traineeId);
    if (activeOnly == true) q = q.eq('is_active', true);
    final r = await q.order('created_at', ascending: false);
    return (r as List).map((j) => TraineeProgram.fromJson(j)).toList();
  }

  Future<TraineeProgram?> getActiveTraineeProgram(String traineeId) async {
    final r = await _client
        .from('trainee_programs')
        .select('*')
        .eq('trainee_id', traineeId)
        .eq('is_active', true)
        .limit(1)
        .maybeSingle();
    return r == null ? null : TraineeProgram.fromJson(r);
  }

  Future<String> assignProgramToTrainee(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    data['is_active'] = true;
    data['created_at'] = DateTime.now().toIso8601String();
    if (data['started_at'] == null) data['started_at'] = DateTime.now().toIso8601String();
    await _client.from('trainee_programs').insert(data);
    return id;
  }

  Future<void> updateTraineeProgram(String id, Map<String, dynamic> data) async {
    await _client.from('trainee_programs').update(data).eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Workout Logs
  // ───────────────────────────────────────────────────────────
  Future<List<WorkoutLog>> listWorkoutLogs({String? traineeId, String? programId, int? limitDays}) async {
    var q = _client.from('workout_logs').select('*');
    if (traineeId != null) q = q.eq('trainee_id', traineeId);
    if (programId != null) q = q.eq('program_id', programId);
    if (limitDays != null) {
      final since = DateTime.now().subtract(Duration(days: limitDays)).toIso8601String();
      q = q.gte('performed_at', since);
    }
    final r = await q.order('performed_at', ascending: false);
    return (r as List).map((j) => WorkoutLog.fromJson(j)).toList();
  }

  Future<String> logWorkout(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    if (data['performed_at'] == null) data['performed_at'] = DateTime.now().toIso8601String();
    await _client.from('workout_logs').insert(data);
    return id;
  }

  // ───────────────────────────────────────────────────────────
  // Nutrition Plans
  // ───────────────────────────────────────────────────────────
  Future<List<NutritionPlan>> listNutritionPlans({String? traineeId, String? trainerId, bool? activeOnly}) async {
    var q = _client.from('nutrition_plans').select('*');
    if (traineeId != null) q = q.eq('trainee_id', traineeId);
    if (trainerId != null) q = q.eq('trainer_id', trainerId);
    if (activeOnly == true) q = q.eq('is_active', true);
    final r = await q.order('created_at', ascending: false);
    return (r as List).map((j) => NutritionPlan.fromJson(j)).toList();
  }

  Future<NutritionPlan?> getNutritionPlan(String id) async {
    final r = await _client.from('nutrition_plans').select('*').eq('id', id).maybeSingle();
    return r == null ? null : NutritionPlan.fromJson(r);
  }

  Future<String> createNutritionPlan(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    data['is_active'] = true;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('nutrition_plans').insert(data);
    return id;
  }

  Future<void> updateNutritionPlan(String id, Map<String, dynamic> data) async {
    await _client.from('nutrition_plans').update(data).eq('id', id);
  }

  Future<void> deleteNutritionPlan(String id) async {
    await _client.from('nutrition_plans').update({'is_active': false}).eq('id', id);
  }

  Future<List<NutritionMeal>> listMeals(String planId) async {
    final r = await _client
        .from('nutrition_meals')
        .select('*')
        .eq('plan_id', planId)
        .order('day_number', ascending: true)
        .order('sort_order', ascending: true);
    return (r as List).map((j) => NutritionMeal.fromJson(j)).toList();
  }

  Future<String> createMeal(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    await _client.from('nutrition_meals').insert(data);
    return id;
  }

  Future<void> updateMeal(String id, Map<String, dynamic> data) async {
    await _client.from('nutrition_meals').update(data).eq('id', id);
  }

  Future<void> deleteMeal(String id) async {
    await _client.from('nutrition_meals').delete().eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Tips
  // ───────────────────────────────────────────────────────────
  Future<List<Tip>> listTips({String? trainerId, String? category, int? limit}) async {
    var q = _client.from('tips').select('*').eq('is_published', true);
    if (trainerId != null) q = q.eq('trainer_id', trainerId);
    if (category != null) q = q.eq('category', category);
    final r = limit != null ? await q.limit(limit).order('published_at', ascending: false) : await q.order('published_at', ascending: false);
    return (r as List).map((j) => Tip.fromJson(j)).toList();
  }

  Future<Tip?> getTip(String id) async {
    final r = await _client.from('tips').select('*').eq('id', id).maybeSingle();
    return r == null ? null : Tip.fromJson(r);
  }

  Future<String> createTip(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    data['is_published'] = true;
    data['created_at'] = DateTime.now().toIso8601String();
    if (data['published_at'] == null) data['published_at'] = DateTime.now().toIso8601String();
    await _client.from('tips').insert(data);
    return id;
  }

  Future<void> updateTip(String id, Map<String, dynamic> data) async {
    await _client.from('tips').update(data).eq('id', id);
  }

  Future<void> deleteTip(String id) async {
    await _client.from('tips').update({'is_published': false}).eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Attendance
  // ───────────────────────────────────────────────────────────
  Future<AttendanceLog?> getActiveCheckIn(String userId) async {
    final r = await _client
        .from('attendance_log')
        .select('*')
        .eq('user_id', userId)
        .isFilter('check_out', null)
        .order('check_in', ascending: false)
        .limit(1)
        .maybeSingle();
    return r == null ? null : AttendanceLog.fromJson(r);
  }

  Future<List<AttendanceLog>> listAttendance({String? userId, int? limitDays}) async {
    var q = _client.from('attendance_log').select('*');
    if (userId != null) q = q.eq('user_id', userId);
    if (limitDays != null) {
      final since = DateTime.now().subtract(Duration(days: limitDays)).toIso8601String();
      q = q.gte('check_in', since);
    }
    final r = await q.order('check_in', ascending: false);
    return (r as List).map((j) => AttendanceLog.fromJson(j)).toList();
  }

  Future<String> checkIn(String userId, {String? branch, String? notes}) async {
    final id = _uuid.v4();
    await _client.from('attendance_log').insert({
      'id': id,
      'user_id': userId,
      'branch': branch,
      'check_in': DateTime.now().toIso8601String(),
      'method': 'mobile',
      'notes': notes,
      'created_at': DateTime.now().toIso8601String(),
    });
    return id;
  }

  Future<void> checkOut(String attendanceId) async {
    await _client.from('attendance_log').update({
      'check_out': DateTime.now().toIso8601String(),
    }).eq('id', attendanceId);
  }

  // ───────────────────────────────────────────────────────────
  // Notifications
  // ───────────────────────────────────────────────────────────
  Future<List<AppNotification>> listNotifications(String userId, {bool? unreadOnly}) async {
    var q = _client.from('notifications').select('*').eq('user_id', userId);
    if (unreadOnly == true) q = q.eq('is_read', false);
    final r = await q.order('created_at', ascending: false).limit(100);
    return (r as List).map((j) => AppNotification.fromJson(j)).toList();
  }

  Future<int> unreadNotificationsCount(String userId) async {
    final r = await _client
        .from('notifications')
        .select('id')
        .eq('user_id', userId)
        .eq('is_read', false);
    return (r as List).length;
  }

  Future<void> markNotificationRead(String id) async {
    await _client.from('notifications').update({
      'is_read': true,
      'read_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  Future<void> markAllNotificationsRead(String userId) async {
    await _client.from('notifications').update({
      'is_read': true,
      'read_at': DateTime.now().toIso8601String(),
    }).eq('user_id', userId).eq('is_read', false);
  }

  Future<String> createNotification(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    data['is_read'] = false;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('notifications').insert(data);
    return id;
  }

  // ───────────────────────────────────────────────────────────
  // Progress Measurements
  // ───────────────────────────────────────────────────────────
  Future<List<ProgressMeasurement>> listProgress(String traineeId, {int? limitDays}) async {
    var q = _client.from('progress_measurements').select('*').eq('trainee_id', traineeId);
    if (limitDays != null) {
      final since = DateTime.now().subtract(Duration(days: limitDays)).toIso8601String();
      q = q.gte('measured_at', since);
    }
    final r = await q.order('measured_at', ascending: false);
    return (r as List).map((j) => ProgressMeasurement.fromJson(j)).toList();
  }

  Future<String> addProgress(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    data['id'] = id;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('progress_measurements').insert(data);
    return id;
  }

  // ───────────────────────────────────────────────────────────
  // Search (trainers, exercises, etc.)
  // ───────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> searchTrainers(String query) async {
    final sanitized = query.replaceAll(RegExp(r'[,().%]'), '');
    final r = await _client
        .from('admin_users')
        .select('id, full_name, email, phone, avatar_url, branch, mobile_role, trainer_profiles!trainer_profiles_user_id_fkey(*)')
        .eq('mobile_role', 'trainer')
        .or('full_name.ilike.%$sanitized%,email.ilike.%$sanitized%')
        .limit(20);
    return List<Map<String, dynamic>>.from(r);
  }

  Future<List<AppUser>> listAllTrainers() async {
    final r = await _client
        .from('admin_users')
        .select(_safeProfileColumns)
        .eq('mobile_role', 'trainer')
        .eq('is_active', true);
    return (r as List).map((j) => AppUser.fromJson(j)).toList();
  }

  Future<List<AppUser>> listAllTrainees() async {
    final r = await _client
        .from('admin_users')
        .select(_safeProfileColumns)
        .eq('mobile_role', 'trainee')
        .eq('is_active', true);
    return (r as List).map((j) => AppUser.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Real-time subscriptions
  // ───────────────────────────────────────────────────────────
  Stream<List<CoachHelpRequest>> streamHelpRequestsForTrainer(String trainerId) {
    return _client
        .from('coach_help_requests')
        .stream(primaryKey: ['id'])
        .eq('trainer_id', trainerId)
        .map((data) => data.map((j) => CoachHelpRequest.fromJson(j)).toList());
  }

  Stream<List<AppNotification>> streamNotifications(String userId) {
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((data) => data.map((j) => AppNotification.fromJson(j)).toList());
  }

  // ───────────────────────────────────────────────────────────
  // Helper — proper SHA-256 for password hashing
  // ───────────────────────────────────────────────────────────
  String _sha256(String s) {
    return sha256.convert(utf8.encode(s)).toString();
  }
}
