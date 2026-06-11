// ═══════════════════════════════════════════════════════════════
// Mobile Supabase Service — Real DB CRUD
// ═══════════════════════════════════════════════════════════════

import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';
import '../models/mobile_models.dart';

class MobileSupabaseService {
  late final SupabaseClient _client;

  static const _safeProfileColumns =
      'id,username,full_name,email,branch,role,mobile_role,is_active,created_at,last_login';

  MobileSupabaseService() {
    _client = Supabase.instance.client;
  }

  String _currentUserId() => _client.auth.currentUser?.id ?? '';

  // ───────────────────────────────────────────────────────────
  // Authentication — auto-detects role from mobile_role column
  // ───────────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> login(String username, String password) async {
    if (username.isEmpty ||
        username.length > 50 ||
        password.isEmpty ||
        password.length > 128) {
      throw Exception('Invalid input: username or password is empty/too long');
    }
    try {
      final sanitizedUsername = username.replaceAll(
        RegExp(r'[^a-zA-Z0-9_.@-]'),
        '',
      );

      // First, look up the user by username to get the actual email
      var userRecord = await _client
          .from('admin_users')
          .select('id, username, email, full_name, mobile_role, is_active')
          .eq('username', sanitizedUsername)
          .maybeSingle();

      if (userRecord == null) {
        throw Exception('User not found: "$sanitizedUsername"');
      }

      // Check if user is active
      final isActive = userRecord['is_active'];
      if (isActive != true && isActive != 1) {
        throw Exception('Account is inactive (is_active=$isActive)');
      }

      // Check mobile_role is valid for mobile app
      final mobileRole = userRecord['mobile_role'];
      if (mobileRole == null || mobileRole == 'staff') {
        throw Exception('Role not allowed for mobile: mobile_role=$mobileRole');
      }

      // Use the actual email from the database to sign in
      final actualEmail = userRecord['email'] as String?;
      if (actualEmail == null || actualEmail.isEmpty) {
        throw Exception('No email found for user: "$sanitizedUsername"');
      }

      final authResponse = await _client.auth.signInWithPassword(
        email: actualEmail,
        password: password,
      );
      if (authResponse.user == null) {
        throw Exception('Supabase auth failed: no user returned');
      }

      // Get full profile
      var response = await _client
          .from('admin_users')
          .select(_safeProfileColumns)
          .eq('id', userRecord['id'])
          .maybeSingle();

      if (response == null) {
        response = userRecord;
      }

      await _client
          .from('admin_users')
          .update({'last_login': DateTime.now().toIso8601String()})
          .eq('id', response['id']);

      return response;
    } on AuthException catch (e) {
      throw Exception('Supabase auth error: ${e.message}');
    } catch (e) {
      // Re-throw known exceptions, wrap unknown ones
      if (e.toString().startsWith('Exception:')) rethrow;
      throw Exception('Login failed: $e');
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
    var r = await _client
        .from('admin_users')
        .select(_safeProfileColumns)
        .eq('id', userId)
        .maybeSingle();
    if (r == null) {
      r = await _client
          .from('admin_users')
          .select('*')
          .eq('id', userId)
          .maybeSingle();
    }
    return r;
  }

  static const _allowedProfileFields = {
    'full_name',
    'branch',
  };

  Future<void> updateUserProfile(
    String userId,
    Map<String, dynamic> data,
  ) async {
    if (_currentUserId() != userId) return;
    final filtered = Map.fromEntries(
      data.entries.where((e) => _allowedProfileFields.contains(e.key)),
    );
    if (filtered.isEmpty) return;
    await _client.from('admin_users').update(filtered).eq('id', userId);
  }

  // ───────────────────────────────────────────────────────────
  // Members (Trainees)
  // ───────────────────────────────────────────────────────────
  Future<List<MobileMember>> getMembers({
    String? coachId,
    String? status,
  }) async {
    var query = _client.from('members').select('*');
    if (coachId != null) query = query.eq('coach_id', coachId);
    if (status != null) query = query.eq('status', status);
    final data = await query.order('first_name');
    return (data as List).map((j) => MobileMember.fromJson(j)).toList();
  }

  Future<MobileMember?> getMemberById(String id) async {
    final r = await _client
        .from('members')
        .select('*')
        .eq('id', id)
        .maybeSingle();
    return r != null ? MobileMember.fromJson(r) : null;
  }

  Future<List<MobileMember>> getMembersByCoach(String coachId) async {
    final data = await _client
        .from('members')
        .select('*')
        .eq('coach_id', coachId)
        .eq('status', 'active')
        .order('first_name');
    return (data as List).map((j) => MobileMember.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Coaches (Trainers)
  // ───────────────────────────────────────────────────────────
  Future<List<MobileCoach>> getCoaches({String? status}) async {
    var query = _client.from('coaches').select('*');
    if (status != null) query = query.eq('status', status);
    final data = await query.order('first_name');
    return (data as List).map((j) => MobileCoach.fromJson(j)).toList();
  }

  Future<MobileCoach?> getCoachById(String id) async {
    final r = await _client
        .from('coaches')
        .select('*')
        .eq('id', id)
        .maybeSingle();
    return r != null ? MobileCoach.fromJson(r) : null;
  }

  Future<MobileCoach?> getCoachByEmail(String email) async {
    final r = await _client
        .from('coaches')
        .select('*')
        .eq('email', email)
        .maybeSingle();
    return r != null ? MobileCoach.fromJson(r) : null;
  }

  // ───────────────────────────────────────────────────────────
  // Training Types (Workout Catalog)
  // ───────────────────────────────────────────────────────────
  Future<List<MobileTrainingType>> getTrainingTypes({String? category}) async {
    var query = _client.from('training_types').select('*');
    if (category != null) query = query.eq('category', category);
    final data = await query.order('name');
    return (data as List).map((j) => MobileTrainingType.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Training Categories
  // ───────────────────────────────────────────────────────────
  Future<List<MobileTrainingCategory>> getTrainingCategories() async {
    final data = await _client
        .from('training_categories')
        .select('*')
        .eq('is_active', 1)
        .order('name');
    return (data as List)
        .map((j) => MobileTrainingCategory.fromJson(j))
        .toList();
  }

  // ───────────────────────────────────────────────────────────
  // Schedule Sessions
  // ───────────────────────────────────────────────────────────
  Future<List<MobileScheduleSession>> getScheduleSessions({
    String? dayOfWeek,
    String? branch,
  }) async {
    var query = _client.from('schedule_sessions').select('*');
    if (dayOfWeek != null) query = query.eq('day_of_week', dayOfWeek);
    if (branch != null) query = query.eq('branch', branch);
    final data = await query.order('start_time');
    return (data as List)
        .map((j) => MobileScheduleSession.fromJson(j))
        .toList();
  }

  // ───────────────────────────────────────────────────────────
  // Nutrition Plans
  // ───────────────────────────────────────────────────────────
  Future<List<MobileNutritionPlan>> getNutritionPlans({
    String? memberId,
    String? status,
  }) async {
    var query = _client.from('nutrition_plans').select('*');
    if (memberId != null) query = query.eq('member_id', memberId);
    if (status != null) query = query.eq('status', status);
    final data = await query.order('created_at', ascending: false);
    return (data as List).map((j) => MobileNutritionPlan.fromJson(j)).toList();
  }

  Future<MobileNutritionPlan?> getNutritionPlanById(String id) async {
    final r = await _client
        .from('nutrition_plans')
        .select('*')
        .eq('id', id)
        .maybeSingle();
    return r != null ? MobileNutritionPlan.fromJson(r) : null;
  }

  // ───────────────────────────────────────────────────────────
  // Nutrition Meals
  // ───────────────────────────────────────────────────────────
  Future<List<MobileNutritionMeal>> getNutritionMeals(String planId) async {
    final data = await _client
        .from('nutrition_meals')
        .select('*')
        .eq('plan_id', planId)
        .order('meal_order');
    return (data as List).map((j) => MobileNutritionMeal.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Analytics
  // ───────────────────────────────────────────────────────────
  Future<List<MobileAnalytics>> getAnalytics(
    String memberId, {
    String? metricType,
  }) async {
    var query = _client.from('analytics').select('*').eq('member_id', memberId);
    if (metricType != null) query = query.eq('metric_type', metricType);
    final data = await query.order('recorded_at', ascending: false);
    return (data as List).map((j) => MobileAnalytics.fromJson(j)).toList();
  }

  Future<Map<String, double>> getAnalyticsSummary(String memberId) async {
    final data = await _client
        .from('analytics')
        .select('metric_type, value')
        .eq('member_id', memberId);
    final summary = <String, double>{};
    for (final row in data as List) {
      final type = row['metric_type'] as String?;
      final val = (row['value'] as num?)?.toDouble();
      if (type != null && val != null) {
        summary[type] = (summary[type] ?? 0) + val;
      }
    }
    return summary;
  }

  // ───────────────────────────────────────────────────────────
  // Dashboard Stats Helpers
  // ───────────────────────────────────────────────────────────
  Future<int> getActiveMemberCount({String? coachId}) async {
    var query = _client.from('members').select('id').eq('status', 'active');
    if (coachId != null) query = query.eq('coach_id', coachId);
    final data = await query;
    return (data as List).length;
  }

  Future<int> getActiveCoachCount() async {
    final data = await _client
        .from('coaches')
        .select('id')
        .eq('status', 'active');
    return (data as List).length;
  }

  Future<int> getTrainingTypeCount() async {
    final data = await _client.from('training_types').select('id');
    return (data as List).length;
  }

  Future<int> getScheduleSessionCount({String? branch}) async {
    var query = _client.from('schedule_sessions').select('id');
    if (branch != null) query = query.eq('branch', branch);
    final data = await query;
    return (data as List).length;
  }

  // ───────────────────────────────────────────────────────────
  // Gym Branches
  // ───────────────────────────────────────────────────────────
  Future<List<MobileBranch>> getBranches() async {
    final data = await _client
        .from('gym_branches')
        .select('*')
        .eq('is_active', true)
        .order('name');
    return (data as List).map((j) => MobileBranch.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Barcode Verification
  // ───────────────────────────────────────────────────────────
  Future<MobileBranch?> verifyBarcode(String barcodeData) async {
    final r = await _client
        .from('gym_barcodes')
        .select('*, gym_branches(*)')
        .eq('barcode_data', barcodeData)
        .eq('is_active', true)
        .maybeSingle();
    if (r == null) return null;
    final branchData = r['gym_branches'];
    if (branchData == null) return null;
    return MobileBranch.fromJson(branchData);
  }

  // ───────────────────────────────────────────────────────────
  // GPS Location Verification
  // ───────────────────────────────────────────────────────────
  bool verifyLocation(double lat, double lng, MobileBranch branch) {
    if (branch.latitude == null || branch.longitude == null) return true;
    final distance = _haversineDistance(
      lat,
      lng,
      branch.latitude!,
      branch.longitude!,
    );
    return distance <= branch.radiusMeters;
  }

  double _haversineDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const R = 6371000.0;
    final dLat = (lat2 - lat1) * pi / 180;
    final dLng = (lng2 - lng1) * pi / 180;
    final lat1Rad = lat1 * pi / 180;
    final lat2Rad = lat2 * pi / 180;
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a.abs()), sqrt((1 - a).abs()));
    return R * c;
  }

  // ───────────────────────────────────────────────────────────
  // Attendance Logs
  // ───────────────────────────────────────────────────────────
  Future<void> createAttendanceLog({
    required String memberId,
    String? branchId,
    bool barcodeScanned = false,
    bool locationVerified = false,
  }) async {
    await _client.from('attendance_logs').insert({
      'member_id': memberId,
      'branch_id': branchId,
      'barcode_scanned': barcodeScanned,
      'location_verified': locationVerified,
      'method': 'barcode',
    });
  }

  Future<List<MobileAttendanceLog>> getAttendanceHistory(
    String memberId,
  ) async {
    final data = await _client
        .from('attendance_logs')
        .select('*')
        .eq('member_id', memberId)
        .order('check_in', ascending: false)
        .limit(20);
    return (data as List).map((j) => MobileAttendanceLog.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Workout Plans
  // ───────────────────────────────────────────────────────────
  Future<List<MobileWorkoutPlan>> getWorkoutPlans({
    String? memberId,
    String? trainerId,
  }) async {
    var query = _client.from('workout_plans').select('*');
    if (memberId != null) query = query.eq('member_id', memberId);
    if (trainerId != null) query = query.eq('trainer_id', trainerId);
    final data = await query
        .eq('is_active', true)
        .order('created_at', ascending: false);
    return (data as List).map((j) => MobileWorkoutPlan.fromJson(j)).toList();
  }

  Future<MobileWorkoutPlan?> getWorkoutPlanById(String id) async {
    final r = await _client
        .from('workout_plans')
        .select('*')
        .eq('id', id)
        .maybeSingle();
    return r != null ? MobileWorkoutPlan.fromJson(r) : null;
  }

  Future<String> createWorkoutPlan(Map<String, dynamic> planData) async {
    final r = await _client
        .from('workout_plans')
        .insert(planData)
        .select('id')
        .single();
    return r['id'];
  }

  Future<void> createWorkoutPlanSimple({
    required String trainerId,
    required String name,
    required String description,
    required String category,
    required int durationWeeks,
  }) async {
    await _client.from('workout_plans').insert({
      'trainer_id': trainerId,
      'name': name,
      'description': description,
      'category': category,
      'duration_weeks': durationWeeks,
      'status': 'active',
    });
  }

  Future<void> updateWorkoutPlan(String id, Map<String, dynamic> data) async {
    await _client
        .from('workout_plans')
        .update({...data, 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', id);
  }

  Future<String> createWorkoutPlanDay(Map<String, dynamic> dayData) async {
    final r = await _client
        .from('workout_plan_days')
        .insert(dayData)
        .select('id')
        .single();
    return r['id'];
  }

  Future<void> createWorkoutPlanExercises(
    List<Map<String, dynamic>> exercises,
  ) async {
    await _client.from('workout_plan_exercises').insert(exercises);
  }

  Future<void> deleteWorkoutPlan(String id) async {
    await _client
        .from('workout_plans')
        .update({'is_active': false})
        .eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Workout Logs
  // ───────────────────────────────────────────────────────────
  Future<String> startWorkoutLog(Map<String, dynamic> logData) async {
    final r = await _client
        .from('workout_logs')
        .insert(logData)
        .select('id')
        .single();
    return r['id'];
  }

  Future<void> completeWorkoutLog(String id, Map<String, dynamic> data) async {
    await _client.from('workout_logs').update(data).eq('id', id);
  }

  Future<List<MobileWorkoutLog>> getWorkoutLogs(String memberId) async {
    final data = await _client
        .from('workout_logs')
        .select('*')
        .eq('member_id', memberId)
        .order('started_at', ascending: false)
        .limit(20);
    return (data as List).map((j) => MobileWorkoutLog.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Progress Measurements
  // ───────────────────────────────────────────────────────────
  Future<void> addProgressMeasurement(Map<String, dynamic> data) async {
    await _client.from('progress_measurements').insert(data);
  }

  Future<List<MobileProgressMeasurement>> getProgressMeasurements(
    String memberId,
  ) async {
    final data = await _client
        .from('progress_measurements')
        .select('*')
        .eq('member_id', memberId)
        .order('measured_at', ascending: false)
        .limit(30);
    return (data as List)
        .map((j) => MobileProgressMeasurement.fromJson(j))
        .toList();
  }

  // ───────────────────────────────────────────────────────────
  // Products
  // ───────────────────────────────────────────────────────────
  Future<List<MobileProduct>> getProducts({String? category}) async {
    var query = _client.from('products').select('*').eq('is_active', true);
    if (category != null && category != 'all')
      query = query.eq('category', category);
    final data = await query.order('name');
    return (data as List).map((j) => MobileProduct.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Product Orders
  // ───────────────────────────────────────────────────────────
  Future<void> createOrder({
    required String memberId,
    required double totalPrice,
    required List<Map<String, dynamic>> items,
    String paymentMethod = 'cash',
  }) async {
    final r = await _client
        .from('product_orders')
        .insert({
          'member_id': memberId,
          'total_price': totalPrice,
          'payment_method': paymentMethod,
        })
        .select('id')
        .single();

    final orderItems = items
        .map((item) => {...item, 'order_id': r['id']})
        .toList();
    await _client.from('order_items').insert(orderItems);
  }

  Future<List<MobileProductOrder>> getOrders(String memberId) async {
    final data = await _client
        .from('product_orders')
        .select('*')
        .eq('member_id', memberId)
        .order('created_at', ascending: false)
        .limit(20);
    return (data as List).map((j) => MobileProductOrder.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Class Bookings
  // ───────────────────────────────────────────────────────────
  Future<void> bookClass({
    required String memberId,
    required String sessionId,
  }) async {
    await _client.from('class_bookings').insert({
      'member_id': memberId,
      'session_id': sessionId,
    });
  }

  Future<List<MobileClassBooking>> getBookings(String memberId) async {
    final data = await _client
        .from('class_bookings')
        .select('*')
        .eq('member_id', memberId)
        .order('booked_at', ascending: false);
    return (data as List).map((j) => MobileClassBooking.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Messages
  // ───────────────────────────────────────────────────────────
  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    await _client.from('messages').insert({
      'sender_id': senderId,
      'receiver_id': receiverId,
      'content': content,
    });
  }

  Future<List<MobileMessage>> getMessages(
    String userId,
    String otherUserId,
  ) async {
    if (_currentUserId() != userId) return [];
    final data = await _client
        .from('messages')
        .select('*')
        .or('and(sender_id.eq.$userId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$userId)')
        .order('created_at', ascending: true);
    return (data as List).map((j) => MobileMessage.fromJson(j)).toList();
  }

  // ───────────────────────────────────────────────────────────
  // Trainer Sessions (One-on-one bookings)
  // ───────────────────────────────────────────────────────────
  Future<List<dynamic>> getTraineeSessions(String traineeId) async {
    final data = await _client
        .from('schedule_sessions')
        .select('*, coaches!inner(first_name, last_name)')
        .eq('trainee_id', traineeId)
        .eq('status', 'confirmed')
        .gte('session_date', DateTime.now().toIso8601String().split('T')[0])
        .order('session_date', ascending: true)
        .order('session_time', ascending: true);
    return data;
  }

  Future<void> bookSession({
    required String traineeId,
    required String trainerId,
    required DateTime date,
    required String time,
  }) async {
    await _client.from('schedule_sessions').insert({
      'trainee_id': traineeId,
      'trainer_id': trainerId,
      'session_date': date.toIso8601String().split('T')[0],
      'session_time': time,
      'status': 'confirmed',
    });
  }

  // ───────────────────────────────────────────────────────────
  // Workout Logs
  // ───────────────────────────────────────────────────────────
  Future<void> createWorkoutLog({
    required String memberId,
    required String activityType,
    required String activityName,
    required int duration,
    String? notes,
  }) async {
    await _client.from('workout_logs').insert({
      'member_id': memberId,
      'activity_type': activityType,
      'activity_name': activityName,
      'duration': duration,
      'notes': notes,
      'log_date': DateTime.now().toIso8601String().split('T')[0],
    });
  }

  // ───────────────────────────────────────────────────────────
  // Tips
  // ───────────────────────────────────────────────────────────
  Future<List<dynamic>> getTips() async {
    final data = await _client
        .from('tips')
        .select('*')
        .eq('status', 'active')
        .order('created_at', ascending: false);
    return data;
  }

  Future<void> createTip({
    required String trainerId,
    required String title,
    required String content,
    required String category,
  }) async {
    await _client.from('tips').insert({
      'trainer_id': trainerId,
      'title': title,
      'content': content,
      'category': category,
      'status': 'active',
    });
  }

  // ───────────────────────────────────────────────────────────
  // Reviews
  // ───────────────────────────────────────────────────────────
  Future<List<dynamic>> getReviews() async {
    final data = await _client
        .from('trainer_reviews')
        .select('*, members!inner(first_name, last_name)')
        .order('created_at', ascending: false);
    return data;
  }

  // ───────────────────────────────────────────────────────────
  // Developer — Licenses
  // ───────────────────────────────────────────────────────────
  Future<List<dynamic>> getLicenses() async {
    final data = await _client
        .from('licenses')
        .select('*')
        .order('created_at', ascending: false);
    return data;
  }

  Future<String> generateLicense({
    required String licenseKey,
    required String licenseType,
    String? organization,
    int branchesAllowed = 1,
    String? expiresAt,
    bool isTrial = false,
    String? notes,
  }) async {
    final r = await _client
        .from('licenses')
        .insert({
          'license_key': licenseKey,
          'license_type': licenseType,
          'organization': organization,
          'branches_allowed': branchesAllowed,
          'expires_at': expiresAt,
          'is_trial': isTrial,
          'status': 'active',
          'notes': notes,
          'issued_at': DateTime.now().toIso8601String(),
        })
        .select('id')
        .single();
    return r['id'];
  }

  Future<void> updateLicense(String id, Map<String, dynamic> data) async {
    await _client.from('licenses').update(data).eq('id', id);
  }

  Future<void> revokeLicense(String id) async {
    await _client.from('licenses').update({'status': 'revoked'}).eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Developer — Branches CRUD
  // ───────────────────────────────────────────────────────────
  Future<String> createBranch({
    required String name,
    String? address,
    double? latitude,
    double? longitude,
    int radiusMeters = 200,
  }) async {
    final r = await _client
        .from('gym_branches')
        .insert({
          'name': name,
          'address': address,
          'latitude': latitude,
          'longitude': longitude,
          'radius_meters': radiusMeters,
          'is_active': true,
        })
        .select('id')
        .single();
    return r['id'];
  }

  Future<void> updateBranch(String id, Map<String, dynamic> data) async {
    await _client.from('gym_branches').update(data).eq('id', id);
  }

  Future<void> deactivateBranch(String id) async {
    await _client
        .from('gym_branches')
        .update({'is_active': false})
        .eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Developer — User Management
  // ───────────────────────────────────────────────────────────

  /// List all admin users (for developer management)
  Future<List<Map<String, dynamic>>> getUsers() async {
    final data = await _client
        .from('admin_users')
        .select(
            'id, username, full_name, email, mobile_role, is_active, branch, phone, avatar_url, created_at, last_login')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  /// Create a new admin user
  Future<String> createUser({
    required String username,
    required String email,
    required String fullName,
    required String password,
    String mobileRole = 'staff',
    String? branch,
    String? phone,
  }) async {
    // 1. Create auth user via Supabase Auth Admin API
    final authResponse = await _client.auth.admin.createUser(
      AdminUserAttributes(
        email: email,
        password: password,
      ),
    );
    final userId = authResponse.user?.id;
    if (userId == null || userId.isEmpty) {
      throw Exception('Failed to create auth user');
    }

    // 2. Insert into admin_users table
    await _client.from('admin_users').insert({
      'id': userId,
      'username': username,
      'email': email,
      'full_name': fullName,
      'mobile_role': mobileRole,
      'branch': branch,
      'phone': phone,
      'is_active': true,
    });

    return userId;
  }

  /// Update a user's role/status/branch
  Future<void> updateUser(String id, Map<String, dynamic> data) async {
    const allowed = {
      'mobile_role',
      'is_active',
      'branch',
      'full_name',
      'phone',
      'email',
    };
    final filtered = Map<String, dynamic>.fromEntries(
      data.entries.where((e) => allowed.contains(e.key)),
    );
    if (filtered.isNotEmpty) {
      await _client.from('admin_users').update(filtered).eq('id', id);
    }
  }

  /// Soft delete (deactivate) a user
  Future<void> deactivateUser(String id) async {
    await _client
        .from('admin_users')
        .update({'is_active': false})
        .eq('id', id);
  }

  // ───────────────────────────────────────────────────────────
  // Developer — Audit Log
  // ───────────────────────────────────────────────────────────
  Future<List<dynamic>> getAuditLog({int limit = 50}) async {
    final data = await _client
        .from('audit_log')
        .select('*')
        .order('timestamp', ascending: false)
        .limit(limit);
    return data;
  }

  Future<void> createAuditLog({
    required String userId,
    required String action,
    String? details,
  }) async {
    await _client.from('audit_log').insert({
      'user_id': userId,
      'action': action,
      'details': details,
    });
  }

  // ───────────────────────────────────────────────────────────
  // Developer — Dashboard Stats
  // ───────────────────────────────────────────────────────────
  Future<Map<String, int>> getDeveloperStats() async {
    final members = await _client
        .from('members')
        .select('id')
        .eq('status', 'active');
    final coaches = await _client
        .from('coaches')
        .select('id')
        .eq('status', 'active');
    final branches = await _client
        .from('gym_branches')
        .select('id')
        .eq('is_active', true);
    final licenses = await _client
        .from('licenses')
        .select('id')
        .eq('status', 'active');
    final products = await _client
        .from('products')
        .select('id')
        .eq('is_active', true);
    final attendance = await _client.from('attendance_logs').select('id');
    final users = await _client
        .from('admin_users')
        .select('id')
        .eq('is_active', true);

    return {
      'members': (members as List).length,
      'coaches': (coaches as List).length,
      'branches': (branches as List).length,
      'licenses': (licenses as List).length,
      'products': (products as List).length,
      'attendance': (attendance as List).length,
      'users': (users as List).length,
    };
  }

  // ───────────────────────────────────────────────────────────
  // Notifications
  // ───────────────────────────────────────────────────────────
  Future<List<MobileAppNotification>> getNotifications(String userId) async {
    final data = await _client
        .from('app_notifications')
        .select('*')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(50);
    return (data as List)
        .map((j) => MobileAppNotification.fromJson(j))
        .toList();
  }

  Future<void> markNotificationRead(String id) async {
    await _client
        .from('app_notifications')
        .update({'is_read': true})
        .eq('id', id);
  }

  Future<int> getUnreadNotificationCount(String userId) async {
    final data = await _client
        .from('app_notifications')
        .select('id')
        .eq('user_id', userId)
        .eq('is_read', false);
    return (data as List).length;
  }

  // ───────────────────────────────────────────────────────────
  // Membership + Services Architecture (New)
  // ───────────────────────────────────────────────────────────

  /// Get customer's active membership
  Future<Map<String, dynamic>?> getCustomerMembership(String customerId) async {
    final data = await _client
        .from('customer_memberships')
        .select('*, membership_types(*), branches(*)')
        .eq('customer_id', customerId)
        .eq('status', 'active')
        .gte('end_date', DateTime.now().toIso8601String())
        .maybeSingle();
    return data;
  }

  /// Get customer's active services
  Future<List<Map<String, dynamic>>> getCustomerServices(
    String customerId,
  ) async {
    final data = await _client
        .from('customer_services')
        .select(
          '*, service_types(*), trainer:admin_users!trainer_id(id,first_name,last_name), branches(*)',
        )
        .eq('customer_id', customerId)
        .eq('status', 'active')
        .order('purchase_date', ascending: false);
    return (data as List).cast<Map<String, dynamic>>();
  }

  /// Get branch visits for a customer
  Future<List<Map<String, dynamic>>> getBranchVisits(String customerId) async {
    final data = await _client
        .from('branch_visits')
        .select('*, branches(*)')
        .eq('customer_id', customerId)
        .order('check_in', ascending: false)
        .limit(50);
    return (data as List).cast<Map<String, dynamic>>();
  }

  /// Get trainer availability
  Future<List<Map<String, dynamic>>> getTrainerAvailability(
    String trainerId,
  ) async {
    final data = await _client
        .from('trainer_availability')
        .select('*, branches(*)')
        .eq('trainer_id', trainerId)
        .eq('is_available', true)
        .order('day_of_week', ascending: true);
    return (data as List).cast<Map<String, dynamic>>();
  }

  /// Get available trainers for a branch and day
  Future<List<Map<String, dynamic>>> getAvailableTrainers(
    String branchId,
    int dayOfWeek,
  ) async {
    final data = await _client
        .from('trainer_availability')
        .select(
          '*, trainer:admin_users!trainer_id(id,first_name,last_name,avatar_url)',
        )
        .eq('branch_id', branchId)
        .eq('day_of_week', dayOfWeek)
        .eq('is_available', true);
    return (data as List).cast<Map<String, dynamic>>();
  }

  /// Log a transaction
  Future<String> logTransaction({
    required String customerId,
    required String branchId,
    required String transactionType,
    double amount = 0,
    String? paymentMethod,
    String? referenceId,
    String? referenceTable,
    String? description,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await _client.rpc(
      'log_transaction',
      params: {
        'p_customer_id': customerId,
        'p_branch_id': branchId,
        'p_transaction_type': transactionType,
        'p_amount': amount,
        'p_payment_method': paymentMethod,
        'p_reference_id': referenceId,
        'p_reference_table': referenceTable,
        'p_description': description,
        'p_metadata': metadata,
      },
    );
    return response as String;
  }

  /// Check if customer can access a branch
  Future<bool> canAccessBranch(String customerId, String branchId) async {
    final response = await _client.rpc(
      'can_access_branch',
      params: {'p_customer_id': customerId, 'p_branch_id': branchId},
    );
    return response as bool? ?? false;
  }

  /// Decrement service quantity (for PT sessions, etc.)
  Future<bool> decrementServiceQuantity(
    String serviceId, {
    int quantity = 1,
  }) async {
    final response = await _client.rpc(
      'decrement_service_quantity',
      params: {'p_service_id': serviceId, 'p_quantity': quantity},
    );
    return response as bool? ?? false;
  }

}
