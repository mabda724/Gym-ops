// ═══════════════════════════════════════════════════════════════
// Gym Pro Max - Mobile App Models
// Trainer & Trainee shared models
// ═══════════════════════════════════════════════════════════════

import 'dart:convert';

dynamic _tryParse(String s) {
  try {
    return jsonDecode(s);
  } catch (_) {
    return null;
  }
}

List<String> _parseStringList(dynamic v) {
  if (v == null) return const [];
  if (v is List) return v.map((e) => e.toString()).toList();
  if (v is String && v.isNotEmpty) {
    final parsed = _tryParse(v);
    if (parsed is List) return parsed.map((e) => e.toString()).toList();
    return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }
  return const [];
}

Map<String, String> _parseStringMap(dynamic v) {
  if (v is String && v.isNotEmpty) {
    final parsed = _tryParse(v);
    if (parsed is Map) {
      return parsed.map((k, val) => MapEntry(k.toString(), val.toString()));
    }
  }
  return const {'from': '09:00', 'to': '18:00'};
}

// ─── Trainer Profile ────────────────────────────────────────
class TrainerProfile {
  final String id;
  final String userId;
  final String? specialization;
  final int yearsExperience;
  final double hourlyRate;
  final String? bio;
  final List<String> certifications;
  final List<String> availableDays;
  final Map<String, String> availableHours;
  final double rating;
  final int totalSessions;
  final int activeClients;
  final bool isAcceptingClients;
  final String createdAt;
  final String updatedAt;

  TrainerProfile({
    required this.id,
    required this.userId,
    this.specialization,
    this.yearsExperience = 0,
    this.hourlyRate = 0,
    this.bio,
    this.certifications = const [],
    this.availableDays = const [],
    this.availableHours = const {'from': '09:00', 'to': '18:00'},
    this.rating = 0,
    this.totalSessions = 0,
    this.activeClients = 0,
    this.isAcceptingClients = true,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory TrainerProfile.fromJson(Map<String, dynamic> json) => TrainerProfile(
        id: json['id'] ?? '',
        userId: json['user_id'] ?? '',
        specialization: json['specialization'],
        yearsExperience: json['years_experience'] ?? 0,
        hourlyRate: (json['hourly_rate'] ?? 0).toDouble(),
        bio: json['bio'],
        certifications: _parseStringList(json['certifications']),
        availableDays: _parseStringList(json['available_days']),
        availableHours: _parseStringMap(json['available_hours']),
        rating: (json['rating'] ?? 0).toDouble(),
        totalSessions: json['total_sessions'] ?? 0,
        activeClients: json['active_clients'] ?? 0,
        isAcceptingClients: json['is_accepting_clients'] == true || json['is_accepting_clients'] == 1,
        createdAt: json['created_at'] ?? '',
        updatedAt: json['updated_at'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'specialization': specialization,
        'years_experience': yearsExperience,
        'hourly_rate': hourlyRate,
        'bio': bio,
        'certifications': certifications,
        'available_days': availableDays,
        'available_hours': availableHours,
        'rating': rating,
        'total_sessions': totalSessions,
        'active_clients': activeClients,
        'is_accepting_clients': isAcceptingClients,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}

// ─── Trainer Plan (offered by trainer) ─────────────────────
class TrainerPlan {
  final String id;
  final String trainerId;
  final String name;
  final String? description;
  final int durationDays;
  final double price;
  final int sessionsPerWeek;
  final List<String> features;
  final bool isActive;
  final String createdAt;

  TrainerPlan({
    required this.id,
    required this.trainerId,
    required this.name,
    this.description,
    this.durationDays = 30,
    this.price = 0,
    this.sessionsPerWeek = 3,
    this.features = const [],
    this.isActive = true,
    this.createdAt = '',
  });

  factory TrainerPlan.fromJson(Map<String, dynamic> json) => TrainerPlan(
        id: json['id'] ?? '',
        trainerId: json['trainer_id'] ?? '',
        name: json['name'] ?? '',
        description: json['description'],
        durationDays: json['duration_days'] ?? 30,
        price: (json['price'] ?? 0).toDouble(),
        sessionsPerWeek: json['sessions_per_week'] ?? 3,
        features: _parseStringList(json['features']),
        isActive: json['is_active'] == true || json['is_active'] == 1,
        createdAt: json['created_at'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainer_id': trainerId,
        'name': name,
        'description': description,
        'duration_days': durationDays,
        'price': price,
        'sessions_per_week': sessionsPerWeek,
        'features': features,
        'is_active': isActive,
        'created_at': createdAt,
      };
}

// ─── Trainer Subscription (trainee subscribes to trainer) ──
enum SubscriptionStatus { active, expired, cancelled, paused }

SubscriptionStatus _parseSubStatus(String? s) {
  switch (s) {
    case 'active':
      return SubscriptionStatus.active;
    case 'expired':
      return SubscriptionStatus.expired;
    case 'cancelled':
      return SubscriptionStatus.cancelled;
    case 'paused':
      return SubscriptionStatus.paused;
    default:
      return SubscriptionStatus.active;
  }
}

class TrainerSubscription {
  final String id;
  final String traineeId;
  final String trainerId;
  final String? planId;
  final String? planName;
  final DateTime startedAt;
  final DateTime expiresAt;
  final double price;
  final SubscriptionStatus status;
  final String? paymentMethod;
  final String? notes;
  final DateTime createdAt;

  TrainerSubscription({
    required this.id,
    required this.traineeId,
    required this.trainerId,
    this.planId,
    this.planName,
    required this.startedAt,
    required this.expiresAt,
    this.price = 0,
    this.status = SubscriptionStatus.active,
    this.paymentMethod,
    this.notes,
    required this.createdAt,
  });

  bool get isActive => status == SubscriptionStatus.active && expiresAt.isAfter(DateTime.now());
  int get daysRemaining {
    final d = expiresAt.difference(DateTime.now()).inDays;
    return d < 0 ? 0 : d;
  }

  factory TrainerSubscription.fromJson(Map<String, dynamic> json) => TrainerSubscription(
        id: json['id'] ?? '',
        traineeId: json['trainee_id'] ?? '',
        trainerId: json['trainer_id'] ?? '',
        planId: json['plan_id'],
        planName: json['plan_name'],
        startedAt: DateTime.tryParse(json['started_at'] ?? '') ?? DateTime.now(),
        expiresAt: DateTime.tryParse(json['expires_at'] ?? '') ?? DateTime.now(),
        price: (json['price'] ?? 0).toDouble(),
        status: _parseSubStatus(json['status']),
        paymentMethod: json['payment_method'],
        notes: json['notes'],
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainee_id': traineeId,
        'trainer_id': trainerId,
        'plan_id': planId,
        'plan_name': planName,
        'started_at': startedAt.toIso8601String(),
        'expires_at': expiresAt.toIso8601String(),
        'price': price,
        'status': status.name,
        'payment_method': paymentMethod,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };
}

// ─── Coach Help Request (one-time) ─────────────────────────
enum HelpRequestStatus { pending, accepted, rejected, completed, cancelled }

HelpRequestStatus _parseHelpStatus(String? s) {
  switch (s) {
    case 'pending':
      return HelpRequestStatus.pending;
    case 'accepted':
      return HelpRequestStatus.accepted;
    case 'rejected':
      return HelpRequestStatus.rejected;
    case 'completed':
      return HelpRequestStatus.completed;
    case 'cancelled':
      return HelpRequestStatus.cancelled;
    default:
      return HelpRequestStatus.pending;
  }
}

class CoachHelpRequest {
  final String id;
  final String traineeId;
  final String? trainerId;
  final DateTime requestedDate;
  final String? requestedTime;
  final int durationMinutes;
  final String? focusArea;
  final String? notes;
  final HelpRequestStatus status;
  final String? trainerResponse;
  final DateTime? respondedAt;
  final DateTime createdAt;

  CoachHelpRequest({
    required this.id,
    required this.traineeId,
    this.trainerId,
    required this.requestedDate,
    this.requestedTime,
    this.durationMinutes = 60,
    this.focusArea,
    this.notes,
    this.status = HelpRequestStatus.pending,
    this.trainerResponse,
    this.respondedAt,
    required this.createdAt,
  });

  factory CoachHelpRequest.fromJson(Map<String, dynamic> json) => CoachHelpRequest(
        id: json['id'] ?? '',
        traineeId: json['trainee_id'] ?? '',
        trainerId: json['trainer_id'],
        requestedDate: DateTime.tryParse(json['requested_date'] ?? '') ?? DateTime.now(),
        requestedTime: json['requested_time'],
        durationMinutes: json['duration_minutes'] ?? 60,
        focusArea: json['focus_area'],
        notes: json['notes'],
        status: _parseHelpStatus(json['status']),
        trainerResponse: json['trainer_response'],
        respondedAt: json['responded_at'] != null ? DateTime.tryParse(json['responded_at']) : null,
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainee_id': traineeId,
        'trainer_id': trainerId,
        'requested_date': requestedDate.toIso8601String().split('T').first,
        'requested_time': requestedTime,
        'duration_minutes': durationMinutes,
        'focus_area': focusArea,
        'notes': notes,
        'status': status.name,
        'trainer_response': trainerResponse,
        'responded_at': respondedAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };
}

// ─── Workout Program ───────────────────────────────────────
enum WorkoutDifficulty { beginner, intermediate, advanced }

WorkoutDifficulty _parseDifficulty(String? s) {
  switch (s) {
    case 'beginner':
      return WorkoutDifficulty.beginner;
    case 'intermediate':
      return WorkoutDifficulty.intermediate;
    case 'advanced':
      return WorkoutDifficulty.advanced;
    default:
      return WorkoutDifficulty.beginner;
  }
}

class WorkoutProgram {
  final String id;
  final String? trainerId;
  final String title;
  final String? description;
  final String? category;
  final WorkoutDifficulty difficulty;
  final int durationWeeks;
  final String? coverImageUrl;
  final bool isTemplate;
  final bool isActive;
  final String createdAt;

  WorkoutProgram({
    required this.id,
    this.trainerId,
    required this.title,
    this.description,
    this.category,
    this.difficulty = WorkoutDifficulty.beginner,
    this.durationWeeks = 4,
    this.coverImageUrl,
    this.isTemplate = true,
    this.isActive = true,
    this.createdAt = '',
  });

  factory WorkoutProgram.fromJson(Map<String, dynamic> json) => WorkoutProgram(
        id: json['id'] ?? '',
        trainerId: json['trainer_id'],
        title: json['title'] ?? '',
        description: json['description'],
        category: json['category'],
        difficulty: _parseDifficulty(json['difficulty']),
        durationWeeks: json['duration_weeks'] ?? 4,
        coverImageUrl: json['cover_image_url'],
        isTemplate: json['is_template'] == true || json['is_template'] == 1,
        isActive: json['is_active'] == true || json['is_active'] == 1,
        createdAt: json['created_at'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainer_id': trainerId,
        'title': title,
        'description': description,
        'category': category,
        'difficulty': difficulty.name,
        'duration_weeks': durationWeeks,
        'cover_image_url': coverImageUrl,
        'is_template': isTemplate,
        'is_active': isActive,
        'created_at': createdAt,
      };
}

// ─── Workout Day ───────────────────────────────────────────
class WorkoutDay {
  final String id;
  final String programId;
  final int dayNumber;
  final String? dayName;
  final String? muscleGroup;
  final int estimatedMinutes;
  final String? notes;
  final int sortOrder;

  WorkoutDay({
    required this.id,
    required this.programId,
    required this.dayNumber,
    this.dayName,
    this.muscleGroup,
    this.estimatedMinutes = 60,
    this.notes,
    this.sortOrder = 0,
  });

  factory WorkoutDay.fromJson(Map<String, dynamic> json) => WorkoutDay(
        id: json['id'] ?? '',
        programId: json['program_id'] ?? '',
        dayNumber: json['day_number'] ?? 1,
        dayName: json['day_name'],
        muscleGroup: json['muscle_group'],
        estimatedMinutes: json['estimated_minutes'] ?? 60,
        notes: json['notes'],
        sortOrder: json['sort_order'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'program_id': programId,
        'day_number': dayNumber,
        'day_name': dayName,
        'muscle_group': muscleGroup,
        'estimated_minutes': estimatedMinutes,
        'notes': notes,
        'sort_order': sortOrder,
      };
}

// ─── Workout Exercise ──────────────────────────────────────
class WorkoutExercise {
  final String id;
  final String dayId;
  final String name;
  final String? description;
  final int sets;
  final String? reps;
  final int restSeconds;
  final double? weightKg;
  final String? videoUrl;
  final String? imageUrl;
  final int sortOrder;

  WorkoutExercise({
    required this.id,
    required this.dayId,
    required this.name,
    this.description,
    this.sets = 3,
    this.reps,
    this.restSeconds = 60,
    this.weightKg,
    this.videoUrl,
    this.imageUrl,
    this.sortOrder = 0,
  });

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) => WorkoutExercise(
        id: json['id'] ?? '',
        dayId: json['day_id'] ?? '',
        name: json['name'] ?? '',
        description: json['description'],
        sets: json['sets'] ?? 3,
        reps: json['reps'],
        restSeconds: json['rest_seconds'] ?? 60,
        weightKg: (json['weight_kg'] as num?)?.toDouble(),
        videoUrl: json['video_url'],
        imageUrl: json['image_url'],
        sortOrder: json['sort_order'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'day_id': dayId,
        'name': name,
        'description': description,
        'sets': sets,
        'reps': reps,
        'rest_seconds': restSeconds,
        'weight_kg': weightKg,
        'video_url': videoUrl,
        'image_url': imageUrl,
        'sort_order': sortOrder,
      };
}

// ─── Trainee Program (assignment) ───────────────────────────
class TraineeProgram {
  final String id;
  final String traineeId;
  final String programId;
  final String? assignedBy;
  final DateTime startedAt;
  final int currentDay;
  final bool isActive;
  final String? notes;
  final DateTime createdAt;

  TraineeProgram({
    required this.id,
    required this.traineeId,
    required this.programId,
    this.assignedBy,
    required this.startedAt,
    this.currentDay = 1,
    this.isActive = true,
    this.notes,
    required this.createdAt,
  });

  factory TraineeProgram.fromJson(Map<String, dynamic> json) => TraineeProgram(
        id: json['id'] ?? '',
        traineeId: json['trainee_id'] ?? '',
        programId: json['program_id'] ?? '',
        assignedBy: json['assigned_by'],
        startedAt: DateTime.tryParse(json['started_at'] ?? '') ?? DateTime.now(),
        currentDay: json['current_day'] ?? 1,
        isActive: json['is_active'] == true || json['is_active'] == 1,
        notes: json['notes'],
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainee_id': traineeId,
        'program_id': programId,
        'assigned_by': assignedBy,
        'started_at': startedAt.toIso8601String(),
        'current_day': currentDay,
        'is_active': isActive,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };
}

// ─── Workout Log (tracking) ────────────────────────────────
class WorkoutLog {
  final String id;
  final String traineeId;
  final String? programId;
  final String? dayId;
  final String? exerciseId;
  final DateTime performedAt;
  final int setsCompleted;
  final String? repsCompleted;
  final double? weightKg;
  final int? durationMinutes;
  final int? caloriesBurned;
  final int? difficultyRating;
  final String? notes;

  WorkoutLog({
    required this.id,
    required this.traineeId,
    this.programId,
    this.dayId,
    this.exerciseId,
    required this.performedAt,
    this.setsCompleted = 0,
    this.repsCompleted,
    this.weightKg,
    this.durationMinutes,
    this.caloriesBurned,
    this.difficultyRating,
    this.notes,
  });

  factory WorkoutLog.fromJson(Map<String, dynamic> json) => WorkoutLog(
        id: json['id'] ?? '',
        traineeId: json['trainee_id'] ?? '',
        programId: json['program_id'],
        dayId: json['day_id'],
        exerciseId: json['exercise_id'],
        performedAt: DateTime.tryParse(json['performed_at'] ?? '') ?? DateTime.now(),
        setsCompleted: json['sets_completed'] ?? 0,
        repsCompleted: json['reps_completed'],
        weightKg: (json['weight_kg'] as num?)?.toDouble(),
        durationMinutes: json['duration_minutes'],
        caloriesBurned: json['calories_burned'],
        difficultyRating: json['difficulty_rating'],
        notes: json['notes'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainee_id': traineeId,
        'program_id': programId,
        'day_id': dayId,
        'exercise_id': exerciseId,
        'performed_at': performedAt.toIso8601String(),
        'sets_completed': setsCompleted,
        'reps_completed': repsCompleted,
        'weight_kg': weightKg,
        'duration_minutes': durationMinutes,
        'calories_burned': caloriesBurned,
        'difficulty_rating': difficultyRating,
        'notes': notes,
      };
}

// ─── Nutrition Plan ────────────────────────────────────────
class NutritionPlan {
  final String id;
  final String? trainerId;
  final String traineeId;
  final String title;
  final String? goal;
  final int? dailyCalories;
  final int? proteinG;
  final int? carbsG;
  final int? fatsG;
  final String? description;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;
  final DateTime createdAt;

  NutritionPlan({
    required this.id,
    this.trainerId,
    required this.traineeId,
    required this.title,
    this.goal,
    this.dailyCalories,
    this.proteinG,
    this.carbsG,
    this.fatsG,
    this.description,
    this.startDate,
    this.endDate,
    this.isActive = true,
    required this.createdAt,
  });

  factory NutritionPlan.fromJson(Map<String, dynamic> json) => NutritionPlan(
        id: json['id'] ?? '',
        trainerId: json['trainer_id'],
        traineeId: json['trainee_id'] ?? '',
        title: json['title'] ?? '',
        goal: json['goal'],
        dailyCalories: json['daily_calories'],
        proteinG: json['protein_g'],
        carbsG: json['carbs_g'],
        fatsG: json['fats_g'],
        description: json['description'],
        startDate: json['start_date'] != null ? DateTime.tryParse(json['start_date']) : null,
        endDate: json['end_date'] != null ? DateTime.tryParse(json['end_date']) : null,
        isActive: json['is_active'] == true || json['is_active'] == 1,
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainer_id': trainerId,
        'trainee_id': traineeId,
        'title': title,
        'goal': goal,
        'daily_calories': dailyCalories,
        'protein_g': proteinG,
        'carbs_g': carbsG,
        'fats_g': fatsG,
        'description': description,
        'start_date': startDate?.toIso8601String().split('T').first,
        'end_date': endDate?.toIso8601String().split('T').first,
        'is_active': isActive,
        'created_at': createdAt.toIso8601String(),
      };
}

// ─── Nutrition Meal ────────────────────────────────────────
class NutritionMeal {
  final String id;
  final String planId;
  final int dayNumber;
  final String? mealType;
  final String? mealTime;
  final String name;
  final String? description;
  final int? calories;
  final int? proteinG;
  final int? carbsG;
  final int? fatsG;
  final List<String> ingredients;
  final int sortOrder;

  NutritionMeal({
    required this.id,
    required this.planId,
    this.dayNumber = 1,
    this.mealType,
    this.mealTime,
    required this.name,
    this.description,
    this.calories,
    this.proteinG,
    this.carbsG,
    this.fatsG,
    this.ingredients = const [],
    this.sortOrder = 0,
  });

  factory NutritionMeal.fromJson(Map<String, dynamic> json) => NutritionMeal(
        id: json['id'] ?? '',
        planId: json['plan_id'] ?? '',
        dayNumber: json['day_number'] ?? 1,
        mealType: json['meal_type'],
        mealTime: json['meal_time'],
        name: json['name'] ?? '',
        description: json['description'],
        calories: json['calories'],
        proteinG: json['protein_g'],
        carbsG: json['carbs_g'],
        fatsG: json['fats_g'],
        ingredients: _parseStringList(json['ingredients']),
        sortOrder: json['sort_order'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'plan_id': planId,
        'day_number': dayNumber,
        'meal_type': mealType,
        'meal_time': mealTime,
        'name': name,
        'description': description,
        'calories': calories,
        'protein_g': proteinG,
        'carbs_g': carbsG,
        'fats_g': fatsG,
        'ingredients': ingredients,
        'sort_order': sortOrder,
      };
}

// ─── Tip (advice) ──────────────────────────────────────────
class Tip {
  final String id;
  final String? trainerId;
  final String title;
  final String body;
  final String? category;
  final String? coverImageUrl;
  final String targetAudience;
  final bool isPublished;
  final DateTime? publishedAt;
  final DateTime createdAt;

  Tip({
    required this.id,
    this.trainerId,
    required this.title,
    required this.body,
    this.category,
    this.coverImageUrl,
    this.targetAudience = 'all',
    this.isPublished = true,
    this.publishedAt,
    required this.createdAt,
  });

  factory Tip.fromJson(Map<String, dynamic> json) => Tip(
        id: json['id'] ?? '',
        trainerId: json['trainer_id'],
        title: json['title'] ?? '',
        body: json['body'] ?? '',
        category: json['category'],
        coverImageUrl: json['cover_image_url'],
        targetAudience: json['target_audience'] ?? 'all',
        isPublished: json['is_published'] == true || json['is_published'] == 1,
        publishedAt: json['published_at'] != null ? DateTime.tryParse(json['published_at']) : null,
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainer_id': trainerId,
        'title': title,
        'body': body,
        'category': category,
        'cover_image_url': coverImageUrl,
        'target_audience': targetAudience,
        'is_published': isPublished,
        'published_at': publishedAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };
}

// ─── Attendance Log ────────────────────────────────────────
class AttendanceLog {
  final String id;
  final String userId;
  final String? branch;
  final DateTime checkIn;
  final DateTime? checkOut;
  final String method;
  final String? notes;
  final DateTime createdAt;

  AttendanceLog({
    required this.id,
    required this.userId,
    this.branch,
    required this.checkIn,
    this.checkOut,
    this.method = 'mobile',
    this.notes,
    required this.createdAt,
  });

  bool get isActive => checkOut == null;
  Duration? get duration => checkOut?.difference(checkIn);

  factory AttendanceLog.fromJson(Map<String, dynamic> json) => AttendanceLog(
        id: json['id'] ?? '',
        userId: json['user_id'] ?? '',
        branch: json['branch'],
        checkIn: DateTime.tryParse(json['check_in'] ?? '') ?? DateTime.now(),
        checkOut: json['check_out'] != null ? DateTime.tryParse(json['check_out']) : null,
        method: json['method'] ?? 'mobile',
        notes: json['notes'],
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'branch': branch,
        'check_in': checkIn.toIso8601String(),
        'check_out': checkOut?.toIso8601String(),
        'method': method,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };
}

// ─── Notification ──────────────────────────────────────────
class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String? body;
  final String? type;
  final String? payload;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    this.body,
    this.type,
    this.payload,
    this.isRead = false,
    this.readAt,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] ?? '',
        userId: json['user_id'] ?? '',
        title: json['title'] ?? '',
        body: json['body'],
        type: json['type'],
        payload: json['payload'],
        isRead: json['is_read'] == true || json['is_read'] == 1,
        readAt: json['read_at'] != null ? DateTime.tryParse(json['read_at']) : null,
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'body': body,
        'type': type,
        'payload': payload,
        'is_read': isRead,
        'read_at': readAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };
}

// ─── Progress Measurement ──────────────────────────────────
class ProgressMeasurement {
  final String id;
  final String traineeId;
  final DateTime measuredAt;
  final double? weightKg;
  final double? bodyFatPct;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? armsCm;
  final double? thighsCm;
  final String? notes;
  final DateTime createdAt;

  ProgressMeasurement({
    required this.id,
    required this.traineeId,
    required this.measuredAt,
    this.weightKg,
    this.bodyFatPct,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.armsCm,
    this.thighsCm,
    this.notes,
    required this.createdAt,
  });

  factory ProgressMeasurement.fromJson(Map<String, dynamic> json) => ProgressMeasurement(
        id: json['id'] ?? '',
        traineeId: json['trainee_id'] ?? '',
        measuredAt: DateTime.tryParse(json['measured_at'] ?? '') ?? DateTime.now(),
        weightKg: (json['weight_kg'] as num?)?.toDouble(),
        bodyFatPct: (json['body_fat_pct'] as num?)?.toDouble(),
        chestCm: (json['chest_cm'] as num?)?.toDouble(),
        waistCm: (json['waist_cm'] as num?)?.toDouble(),
        hipsCm: (json['hips_cm'] as num?)?.toDouble(),
        armsCm: (json['arms_cm'] as num?)?.toDouble(),
        thighsCm: (json['thighs_cm'] as num?)?.toDouble(),
        notes: json['notes'],
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainee_id': traineeId,
        'measured_at': measuredAt.toIso8601String().split('T').first,
        'weight_kg': weightKg,
        'body_fat_pct': bodyFatPct,
        'chest_cm': chestCm,
        'waist_cm': waistCm,
        'hips_cm': hipsCm,
        'arms_cm': armsCm,
        'thighs_cm': thighsCm,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };
}
