// ═══════════════════════════════════════════════════════════════
// Mobile Models — matching real Supabase DB schema
// Enhanced with health tracking, goals, and medical history
// ═══════════════════════════════════════════════════════════════

// ─── Member (Trainee) ─────────────────────────────────────
class MobileMember {
  final String id;
  final String? systemId;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? branch;
  final String? coachId;
  final String? subscriptionPlan;
  final String status;
  final String? joinDate;
  final String? lastVisit;
  final String? trainingCategory;
  final Map<String, dynamic> raw;

  const MobileMember({
    required this.id,
    this.systemId,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.branch,
    this.coachId,
    this.subscriptionPlan,
    this.status = 'active',
    this.joinDate,
    this.lastVisit,
    this.trainingCategory,
    required this.raw,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory MobileMember.fromJson(Map<String, dynamic> j) => MobileMember(
    id: j['id'] ?? '',
    systemId: j['system_id'],
    firstName: j['first_name'] ?? '',
    lastName: j['last_name'] ?? '',
    email: j['email'] ?? '',
    phone: j['phone'],
    branch: j['branch'],
    coachId: j['coach_id'],
    subscriptionPlan: j['subscription_plan'],
    status: j['status'] ?? 'active',
    joinDate: j['join_date'],
    lastVisit: j['last_visit'],
    trainingCategory: j['training_category'],
    raw: j,
  );
}

// ─── Coach (Trainer) ──────────────────────────────────────
class MobileCoach {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? specialization;
  final String? certifications;
  final String? branch;
  final double? rating;
  final int? sessionsPerWeek;
  final int clientCount;
  final String status;
  final Map<String, dynamic> raw;

  const MobileCoach({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.specialization,
    this.certifications,
    this.branch,
    this.rating,
    this.sessionsPerWeek,
    this.clientCount = 0,
    this.status = 'active',
    required this.raw,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory MobileCoach.fromJson(Map<String, dynamic> j) => MobileCoach(
    id: j['id'] ?? '',
    firstName: j['first_name'] ?? '',
    lastName: j['last_name'] ?? '',
    email: j['email'] ?? '',
    phone: j['phone'],
    specialization: j['specialization'],
    certifications: j['certifications'],
    branch: j['branch'],
    rating: (j['rating'] as num?)?.toDouble(),
    sessionsPerWeek: j['sessions_per_week'],
    clientCount: j['client_count'] ?? 0,
    status: j['status'] ?? 'active',
    raw: j,
  );
}

// ─── Training Type (Workout Class) ────────────────────────
class MobileTrainingType {
  final String id;
  final String name;
  final String? category;
  final int? durationMinutes;
  final int? maxParticipants;
  final double? price;
  final String? description;
  final Map<String, dynamic> raw;

  const MobileTrainingType({
    required this.id,
    required this.name,
    this.category,
    this.durationMinutes,
    this.maxParticipants,
    this.price,
    this.description,
    required this.raw,
  });

  factory MobileTrainingType.fromJson(Map<String, dynamic> j) =>
      MobileTrainingType(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        category: j['category'],
        durationMinutes: j['duration_minutes'],
        maxParticipants: j['max_participants'],
        price: (j['price'] as num?)?.toDouble(),
        description: j['description'],
        raw: j,
      );
}

// ─── Training Category ────────────────────────────────────
class MobileTrainingCategory {
  final String id;
  final String name;
  final String? description;
  final bool isActive;

  const MobileTrainingCategory({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
  });

  factory MobileTrainingCategory.fromJson(Map<String, dynamic> j) =>
      MobileTrainingCategory(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        description: j['description'],
        isActive: j['is_active'] == true || j['is_active'] == 1,
      );
}

// ─── Schedule Session ─────────────────────────────────────
class MobileScheduleSession {
  final String id;
  final String? className;
  final String? coachName;
  final String? dayOfWeek;
  final String? startTime;
  final int? durationMinutes;
  final String? branch;
  final int? capacity;
  final int? enrolled;
  final String? status;
  final String? sessionDate;
  final Map<String, dynamic> raw;

  const MobileScheduleSession({
    required this.id,
    this.className,
    this.coachName,
    this.dayOfWeek,
    this.startTime,
    this.durationMinutes,
    this.branch,
    this.capacity,
    this.enrolled,
    this.status,
    this.sessionDate,
    required this.raw,
  });

  factory MobileScheduleSession.fromJson(Map<String, dynamic> j) =>
      MobileScheduleSession(
        id: j['id'] ?? '',
        className: j['class_name'],
        coachName: j['coach_name'],
        dayOfWeek: j['day_of_week'],
        startTime: j['start_time'],
        durationMinutes: j['duration_minutes'],
        branch: j['branch'],
        capacity: j['capacity'],
        enrolled: j['enrolled'],
        status: j['status'],
        sessionDate: j['session_date'],
        raw: j,
      );
}

// ─── Nutrition Plan ───────────────────────────────────────
class MobileNutritionPlan {
  final String id;
  final String? memberId;
  final String? createdBy;
  final String? title;
  final int? dailyCalories;
  final double? dailyProteinG;
  final double? dailyCarbsG;
  final double? dailyFatG;
  final String? goal;
  final String? status;
  final String? startDate;
  final String? endDate;
  final Map<String, dynamic> raw;

  const MobileNutritionPlan({
    required this.id,
    this.memberId,
    this.createdBy,
    this.title,
    this.dailyCalories,
    this.dailyProteinG,
    this.dailyCarbsG,
    this.dailyFatG,
    this.goal,
    this.status,
    this.startDate,
    this.endDate,
    required this.raw,
  });

  factory MobileNutritionPlan.fromJson(Map<String, dynamic> j) =>
      MobileNutritionPlan(
        id: j['id'] ?? '',
        memberId: j['member_id'],
        createdBy: j['created_by'],
        title: j['title'],
        dailyCalories: j['daily_calories'],
        dailyProteinG: (j['daily_protein_g'] as num?)?.toDouble(),
        dailyCarbsG: (j['daily_carbs_g'] as num?)?.toDouble(),
        dailyFatG: (j['daily_fat_g'] as num?)?.toDouble(),
        goal: j['goal'],
        status: j['status'],
        startDate: j['start_date'],
        endDate: j['end_date'],
        raw: j,
      );
}

// ─── Nutrition Meal ───────────────────────────────────────
class MobileNutritionMeal {
  final String id;
  final String? planId;
  final String? mealName;
  final int? mealOrder;
  final int? calories;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final dynamic foods;
  final String? notes;
  final Map<String, dynamic> raw;

  const MobileNutritionMeal({
    required this.id,
    this.planId,
    this.mealName,
    this.mealOrder,
    this.calories,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.foods,
    this.notes,
    required this.raw,
  });

  factory MobileNutritionMeal.fromJson(Map<String, dynamic> j) =>
      MobileNutritionMeal(
        id: j['id'] ?? '',
        planId: j['plan_id'],
        mealName: j['meal_name'],
        mealOrder: j['meal_order'],
        calories: j['calories'],
        proteinG: (j['protein_g'] as num?)?.toDouble(),
        carbsG: (j['carbs_g'] as num?)?.toDouble(),
        fatG: (j['fat_g'] as num?)?.toDouble(),
        foods: j['foods'],
        notes: j['notes'],
        raw: j,
      );
}

// ─── Gym Branch ───────────────────────────────────────────
class MobileBranch {
  final String id;
  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int radiusMeters;
  final bool isActive;

  const MobileBranch({
    required this.id,
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.radiusMeters = 200,
    this.isActive = true,
  });

  factory MobileBranch.fromJson(Map<String, dynamic> j) => MobileBranch(
    id: j['id'] ?? '',
    name: j['name'] ?? '',
    address: j['address'],
    latitude: (j['latitude'] as num?)?.toDouble(),
    longitude: (j['longitude'] as num?)?.toDouble(),
    radiusMeters: j['radius_meters'] ?? 200,
    isActive: j['is_active'] == true,
  );
}

// ─── Attendance Log ───────────────────────────────────────
class MobileAttendanceLog {
  final String id;
  final String? memberId;
  final String? branchId;
  final DateTime checkIn;
  final DateTime? checkOut;
  final bool barcodeScanned;
  final bool locationVerified;
  final String? branch;
  final String? method;

  const MobileAttendanceLog({
    required this.id,
    this.memberId,
    this.branchId,
    required this.checkIn,
    this.checkOut,
    this.barcodeScanned = false,
    this.locationVerified = false,
    this.branch,
    this.method,
  });

  bool get isCheckedIn => checkOut == null;

  factory MobileAttendanceLog.fromJson(
    Map<String, dynamic> j,
  ) => MobileAttendanceLog(
    id: j['id'] ?? '',
    memberId: j['member_id'],
    branchId: j['branch_id'],
    checkIn: DateTime.parse(j['check_in'] ?? DateTime.now().toIso8601String()),
    checkOut: j['check_out'] != null ? DateTime.tryParse(j['check_out']) : null,
    barcodeScanned: j['barcode_scanned'] == true,
    locationVerified: j['location_verified'] == true,
    branch: j['branch'],
    method: j['method'],
  );
}

// ─── Workout Plan ─────────────────────────────────────────
class MobileWorkoutPlan {
  final String id;
  final String? trainerId;
  final String? memberId;
  final String name;
  final String? description;
  final String? difficulty;
  final bool isActive;
  final String? startDate;
  final String? endDate;
  final List<MobileWorkoutPlanDay> days;
  final Map<String, dynamic> raw;

  const MobileWorkoutPlan({
    required this.id,
    this.trainerId,
    this.memberId,
    required this.name,
    this.description,
    this.difficulty,
    this.isActive = true,
    this.startDate,
    this.endDate,
    this.days = const [],
    required this.raw,
  });

  factory MobileWorkoutPlan.fromJson(Map<String, dynamic> j) =>
      MobileWorkoutPlan(
        id: j['id'] ?? '',
        trainerId: j['trainer_id'],
        memberId: j['member_id'],
        name: j['name'] ?? '',
        description: j['description'],
        difficulty: j['difficulty'],
        isActive: j['is_active'] == true,
        startDate: j['start_date'],
        endDate: j['end_date'],
        days: j['days'] != null
            ? (j['days'] as List)
                  .map((d) => MobileWorkoutPlanDay.fromJson(d))
                  .toList()
            : [],
        raw: j,
      );
}

// ─── Workout Plan Day ─────────────────────────────────────
class MobileWorkoutPlanDay {
  final String id;
  final String? planId;
  final int dayNumber;
  final String name;
  final String? description;
  final List<MobileWorkoutPlanExercise> exercises;

  const MobileWorkoutPlanDay({
    required this.id,
    this.planId,
    required this.dayNumber,
    required this.name,
    this.description,
    this.exercises = const [],
  });

  factory MobileWorkoutPlanDay.fromJson(Map<String, dynamic> j) =>
      MobileWorkoutPlanDay(
        id: j['id'] ?? '',
        planId: j['plan_id'],
        dayNumber: j['day_number'] ?? 1,
        name: j['name'] ?? '',
        description: j['description'],
        exercises: j['exercises'] != null
            ? (j['exercises'] as List)
                  .map((e) => MobileWorkoutPlanExercise.fromJson(e))
                  .toList()
            : [],
      );
}

// ─── Workout Plan Exercise ────────────────────────────────
class MobileWorkoutPlanExercise {
  final String id;
  final String? dayId;
  final String name;
  final String? description;
  final int sets;
  final int reps;
  final double? weightKg;
  final int? durationSeconds;
  final int restSeconds;
  final int sortOrder;

  const MobileWorkoutPlanExercise({
    required this.id,
    this.dayId,
    required this.name,
    this.description,
    this.sets = 3,
    this.reps = 10,
    this.weightKg,
    this.durationSeconds,
    this.restSeconds = 60,
    this.sortOrder = 0,
  });

  factory MobileWorkoutPlanExercise.fromJson(Map<String, dynamic> j) =>
      MobileWorkoutPlanExercise(
        id: j['id'] ?? '',
        dayId: j['day_id'],
        name: j['name'] ?? '',
        description: j['description'],
        sets: j['sets'] ?? 3,
        reps: j['reps'] ?? 10,
        weightKg: (j['weight_kg'] as num?)?.toDouble(),
        durationSeconds: j['duration_seconds'],
        restSeconds: j['rest_seconds'] ?? 60,
        sortOrder: j['sort_order'] ?? 0,
      );
}

// ─── Workout Log ──────────────────────────────────────────
class MobileWorkoutLog {
  final String id;
  final String? memberId;
  final String? planId;
  final String? dayName;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int? durationMinutes;
  final int? caloriesBurned;
  final String? notes;

  const MobileWorkoutLog({
    required this.id,
    this.memberId,
    this.planId,
    this.dayName,
    required this.startedAt,
    this.completedAt,
    this.durationMinutes,
    this.caloriesBurned,
    this.notes,
  });

  bool get isCompleted => completedAt != null;

  factory MobileWorkoutLog.fromJson(Map<String, dynamic> j) => MobileWorkoutLog(
    id: j['id'] ?? '',
    memberId: j['member_id'],
    planId: j['plan_id'],
    dayName: j['day_name'],
    startedAt: DateTime.parse(
      j['started_at'] ?? DateTime.now().toIso8601String(),
    ),
    completedAt: j['completed_at'] != null
        ? DateTime.tryParse(j['completed_at'])
        : null,
    durationMinutes: j['duration_minutes'],
    caloriesBurned: j['calories_burned'],
    notes: j['notes'],
  );
}

// ─── Progress Measurement ─────────────────────────────────
class MobileProgressMeasurement {
  final String id;
  final String? memberId;
  final DateTime measuredAt;
  final double? weightKg;
  final double? bodyFatPercent;
  final double? muscleMassKg;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final String? notes;

  const MobileProgressMeasurement({
    required this.id,
    this.memberId,
    required this.measuredAt,
    this.weightKg,
    this.bodyFatPercent,
    this.muscleMassKg,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.notes,
  });

  factory MobileProgressMeasurement.fromJson(Map<String, dynamic> j) =>
      MobileProgressMeasurement(
        id: j['id'] ?? '',
        memberId: j['member_id'],
        measuredAt: DateTime.parse(
          j['measured_at'] ?? DateTime.now().toIso8601String(),
        ),
        weightKg: (j['weight_kg'] as num?)?.toDouble(),
        bodyFatPercent: (j['body_fat_percent'] as num?)?.toDouble(),
        muscleMassKg: (j['muscle_mass_kg'] as num?)?.toDouble(),
        chestCm: (j['chest_cm'] as num?)?.toDouble(),
        waistCm: (j['waist_cm'] as num?)?.toDouble(),
        hipsCm: (j['hips_cm'] as num?)?.toDouble(),
        notes: j['notes'],
      );
}

// ─── Product ──────────────────────────────────────────────
class MobileProduct {
  final String id;
  final String name;
  final String? description;
  final String category;
  final double price;
  final String? imageUrl;
  final int stock;
  final bool isActive;

  const MobileProduct({
    required this.id,
    required this.name,
    this.description,
    required this.category,
    required this.price,
    this.imageUrl,
    this.stock = 0,
    this.isActive = true,
  });

  factory MobileProduct.fromJson(Map<String, dynamic> j) => MobileProduct(
    id: j['id'] ?? '',
    name: j['name'] ?? '',
    description: j['description'],
    category: j['category'] ?? '',
    price: (j['price'] as num?)?.toDouble() ?? 0.0,
    imageUrl: j['image_url'],
    stock: j['stock'] ?? 0,
    isActive: j['is_active'] == true,
  );
}

// ─── Product Order ────────────────────────────────────────
class MobileProductOrder {
  final String id;
  final String? memberId;
  final String status;
  final double totalPrice;
  final String? paymentMethod;
  final DateTime? createdAt;
  final List<Map<String, dynamic>> items;

  const MobileProductOrder({
    required this.id,
    this.memberId,
    this.status = 'pending',
    required this.totalPrice,
    this.paymentMethod,
    this.createdAt,
    this.items = const [],
  });

  factory MobileProductOrder.fromJson(Map<String, dynamic> j) =>
      MobileProductOrder(
        id: j['id'] ?? '',
        memberId: j['member_id'],
        status: j['status'] ?? 'pending',
        totalPrice: (j['total_price'] as num?)?.toDouble() ?? 0.0,
        paymentMethod: j['payment_method'],
        createdAt: j['created_at'] != null
            ? DateTime.tryParse(j['created_at'])
            : null,
        items: j['items'] != null
            ? List<Map<String, dynamic>>.from(j['items'])
            : [],
      );
}

// ─── Class Booking ────────────────────────────────────────
class MobileClassBooking {
  final String id;
  final String? memberId;
  final String? sessionId;
  final String status;
  final DateTime? bookedAt;

  const MobileClassBooking({
    required this.id,
    this.memberId,
    this.sessionId,
    this.status = 'booked',
    this.bookedAt,
  });

  factory MobileClassBooking.fromJson(Map<String, dynamic> j) =>
      MobileClassBooking(
        id: j['id'] ?? '',
        memberId: j['member_id'],
        sessionId: j['session_id'],
        status: j['status'] ?? 'booked',
        bookedAt: j['booked_at'] != null
            ? DateTime.tryParse(j['booked_at'])
            : null,
      );
}

// ─── Message ──────────────────────────────────────────────
class MobileMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final bool isRead;
  final DateTime? createdAt;

  const MobileMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.isRead = false,
    this.createdAt,
  });

  factory MobileMessage.fromJson(Map<String, dynamic> j) => MobileMessage(
    id: j['id'] ?? '',
    senderId: j['sender_id'] ?? '',
    receiverId: j['receiver_id'] ?? '',
    content: j['content'] ?? '',
    isRead: j['is_read'] == true,
    createdAt: j['created_at'] != null
        ? DateTime.tryParse(j['created_at'])
        : null,
  );
}

// ─── Notification ─────────────────────────────────────────
class MobileAppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String? type;
  final bool isRead;
  final DateTime? createdAt;

  const MobileAppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.type,
    this.isRead = false,
    this.createdAt,
  });

  factory MobileAppNotification.fromJson(Map<String, dynamic> j) =>
      MobileAppNotification(
        id: j['id'] ?? '',
        userId: j['user_id'] ?? '',
        title: j['title'] ?? '',
        body: j['body'] ?? '',
        type: j['type'],
        isRead: j['is_read'] == true,
        createdAt: j['created_at'] != null
            ? DateTime.tryParse(j['created_at'])
            : null,
      );
}

// ─── Analytics Entry ──────────────────────────────────────
class MobileAnalytics {
  final String id;
  final String? memberId;
  final String? metricType;
  final double? value;
  final DateTime? recordedAt;
  final Map<String, dynamic> raw;

  const MobileAnalytics({
    required this.id,
    this.memberId,
    this.metricType,
    this.value,
    this.recordedAt,
    required this.raw,
  });

  factory MobileAnalytics.fromJson(Map<String, dynamic> j) => MobileAnalytics(
    id: j['id'] ?? '',
    memberId: j['member_id'],
    metricType: j['metric_type'],
    value: (j['value'] as num?)?.toDouble(),
    recordedAt: j['recorded_at'] != null
        ? DateTime.tryParse(j['recorded_at'])
        : null,
    raw: j,
  );

  int? get calories {
    if (metricType != 'calories') return null;
    return value?.toInt();
  }

  int? get durationMinutes {
    if (metricType != 'duration_minutes') return null;
    return value?.toInt();
  }
}

// ─── Tip (Fitness Tips) ─────────────────────────────────────
class MobileTip {
  final String id;
  final String? trainerId;
  final String title;
  final String content;
  final String? category;
  final String status;
  final DateTime? createdAt;
  final Map<String, dynamic> raw;

  const MobileTip({
    required this.id,
    this.trainerId,
    required this.title,
    required this.content,
    this.category,
    this.status = 'active',
    this.createdAt,
    required this.raw,
  });

  factory MobileTip.fromJson(Map<String, dynamic> j) => MobileTip(
    id: j['id'] ?? '',
    trainerId: j['trainer_id'],
    title: j['title'] ?? '',
    content: j['content'] ?? '',
    category: j['category'],
    status: j['status'] ?? 'active',
    createdAt: j['created_at'] != null
        ? DateTime.tryParse(j['created_at'])
        : null,
    raw: j,
  );
}

// ─── Trainer Review ────────────────────────────────────────
class MobileReview {
  final String id;
  final String? trainerId;
  final String? memberId;
  final int rating;
  final String? comment;
  final DateTime? createdAt;
  final Map<String, dynamic> raw;

  const MobileReview({
    required this.id,
    this.trainerId,
    this.memberId,
    required this.rating,
    this.comment,
    this.createdAt,
    required this.raw,
  });

  factory MobileReview.fromJson(Map<String, dynamic> j) => MobileReview(
    id: j['id'] ?? '',
    trainerId: j['trainer_id'],
    memberId: j['member_id'],
    rating: j['rating'] ?? 5,
    comment: j['comment'],
    createdAt: j['created_at'] != null
        ? DateTime.tryParse(j['created_at'])
        : null,
    raw: j,
  );
}

// ─── License (Device/Branch License) ───────────────────────
class MobileLicense {
  final String id;
  final String serialKey;
  final String? branchId;
  final String? machineId;
  final String status;
  final DateTime? activatedAt;
  final DateTime? expiresAt;
  final Map<String, dynamic> raw;

  const MobileLicense({
    required this.id,
    required this.serialKey,
    this.branchId,
    this.machineId,
    this.status = 'pending',
    this.activatedAt,
    this.expiresAt,
    required this.raw,
  });

  bool get isActive => status == 'active';

  factory MobileLicense.fromJson(Map<String, dynamic> j) => MobileLicense(
    id: j['id'] ?? '',
    serialKey: j['serial_key'] ?? '',
    branchId: j['branch_id'],
    machineId: j['machine_id'],
    status: j['status'] ?? 'pending',
    activatedAt: j['activated_at'] != null
        ? DateTime.tryParse(j['activated_at'])
        : null,
    expiresAt: j['expires_at'] != null
        ? DateTime.tryParse(j['expires_at'])
        : null,
    raw: j,
  );
}

// ─── Health Tracking ───────────────────────────────────────
enum FitnessGoal {
  weightLoss('weight_loss', 'Weight Loss'),
  muscleGain('muscle_gain', 'Muscle Gain'),
  strength('strength', 'Strength'),
  endurance('endurance', 'Endurance'),
  bodyComposition('body_composition', 'Body Composition'),
  flexibility('flexibility', 'Flexibility'),
  generalFitness('general_fitness', 'General Fitness');

  const FitnessGoal(this.value, this.label);
  final String value;
  final String label;
}

enum HealthMetric {
  weight('weight', 'kg'),
  bodyFat('body_fat', '%'),
  muscleMass('muscle_mass', 'kg'),
  bmi('bmi', ''),
  heartRate('heart_rate', 'bpm'),
  bloodPressure('blood_pressure', 'mmHg'),
  sleepHours('sleep_hours', 'hrs'),
  dailySteps('daily_steps', 'steps');

  const HealthMetric(this.value, this.unit);
  final String value;
  final String unit;
}

class HealthRecord {
  final String id;
  final String memberId;
  final HealthMetric metric;
  final double value;
  final DateTime recordedAt;
  final String? notes;
  final Map<String, dynamic> raw;

  const HealthRecord({
    required this.id,
    required this.memberId,
    required this.metric,
    required this.value,
    required this.recordedAt,
    this.notes,
    required this.raw,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> j) => HealthRecord(
    id: j['id'] ?? '',
    memberId: j['member_id'] ?? '',
    metric: HealthMetric.values.firstWhere(
      (m) => m.value == j['metric'],
      orElse: () => HealthMetric.weight,
    ),
    value: (j['value'] as num?)?.toDouble() ?? 0.0,
    recordedAt: j['recorded_at'] != null
        ? DateTime.tryParse(j['recorded_at']) ?? DateTime.now()
        : DateTime.now(),
    notes: j['notes'],
    raw: j,
  );
}

// ─── Fitness Goal Tracking ───────────────────────────────────
class FitnessGoalTarget {
  final String id;
  final String memberId;
  final FitnessGoal goalType;
  final double targetValue;
  final double currentValue;
  final DateTime targetDate;
  final String status; // active, achieved, expired
  final String? notes;
  final DateTime createdAt;
  final Map<String, dynamic> raw;

  const FitnessGoalTarget({
    required this.id,
    required this.memberId,
    required this.goalType,
    required this.targetValue,
    this.currentValue = 0.0,
    required this.targetDate,
    this.status = 'active',
    this.notes,
    required this.createdAt,
    required this.raw,
  });

  double get progress {
    if (targetValue == 0) return 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  bool get isAchieved => currentValue >= targetValue && status == 'active';

  factory FitnessGoalTarget.fromJson(Map<String, dynamic> j) =>
      FitnessGoalTarget(
        id: j['id'] ?? '',
        memberId: j['member_id'] ?? '',
        goalType: FitnessGoal.values.firstWhere(
          (g) => g.value == j['goal_type'],
          orElse: () => FitnessGoal.generalFitness,
        ),
        targetValue: (j['target_value'] as num?)?.toDouble() ?? 0.0,
        currentValue: (j['current_value'] as num?)?.toDouble() ?? 0.0,
        targetDate: j['target_date'] != null
            ? DateTime.tryParse(j['target_date']) ?? DateTime.now()
            : DateTime.now(),
        status: j['status'] ?? 'active',
        notes: j['notes'],
        createdAt: j['created_at'] != null
            ? DateTime.tryParse(j['created_at']) ?? DateTime.now()
            : DateTime.now(),
        raw: j,
      );
}

// ─── Session Attendance Tracking ────────────────────────────
enum SessionStatus {
  scheduled('scheduled', 'Scheduled'),
  attended('attended', 'Attended'),
  noShow('no_show', 'No Show'),
  excused('excused', 'Excused'),
  unexcused('unexcused', 'Unexcused'),
  cancelled('cancelled', 'Cancelled'),
  completed('completed', 'Completed');

  const SessionStatus(this.value, this.label);
  final String value;
  final String label;
}

// ─── Session Type (Booking Scenarios) ──────────────────────
enum SessionType {
  group('group', 'Group Class'),
  personal('personal', 'Personal Training'),
  selfTraining('self_training', 'Self Training'),
  requestPT('request_pt', 'Request PT');

  const SessionType(this.value, this.label);
  final String value;
  final String label;
}

class SessionAttendance {
  final String id;
  final String memberId;
  final String sessionId;
  final SessionStatus status;
  final DateTime sessionDate;
  final String? reason; // for excused/unexcused
  final DateTime? createdAt;
  final Map<String, dynamic> raw;

  const SessionAttendance({
    required this.id,
    required this.memberId,
    required this.sessionId,
    required this.status,
    required this.sessionDate,
    this.reason,
    this.createdAt,
    required this.raw,
  });

  bool get wasAttended =>
      status == SessionStatus.attended || status == SessionStatus.excused;
  bool get wasMissed =>
      status == SessionStatus.noShow || status == SessionStatus.unexcused;

  factory SessionAttendance.fromJson(Map<String, dynamic> j) =>
      SessionAttendance(
        id: j['id'] ?? '',
        memberId: j['member_id'] ?? '',
        sessionId: j['session_id'] ?? '',
        status: SessionStatus.values.firstWhere(
          (s) => s.value == j['status'],
          orElse: () => SessionStatus.scheduled,
        ),
        sessionDate: j['session_date'] != null
            ? DateTime.tryParse(j['session_date']) ?? DateTime.now()
            : DateTime.now(),
        reason: j['reason'],
        createdAt: j['created_at'] != null
            ? DateTime.tryParse(j['created_at'])
            : null,
        raw: j,
      );
}

// ─── Subscription Plan ─────────────────────────────────────
enum SubscriptionType {
  basic('basic', 'Basic'),
  premium('premium', 'Premium'),
  vip('vip', 'VIP'),
  annual('annual', 'Annual'),
  student('student', 'Student'),
  corporate('corporate', 'Corporate');

  const SubscriptionType(this.value, this.label);
  final String value;
  final String label;
}

class Subscription {
  final String id;
  final String memberId;
  final SubscriptionType type;
  final DateTime startDate;
  final DateTime? endDate;
  final double monthlyPrice;
  final int sessionsPerMonth;
  final List<String> features;
  final String status; // active, expired, cancelled, pending_upgrade
  final bool trainerIncluded;
  final int totalPTSessions;
  final int usedPTSessions;
  final String? assignedTrainerId;
  final Map<String, dynamic> raw;

  const Subscription({
    required this.id,
    required this.memberId,
    required this.type,
    required this.startDate,
    this.endDate,
    required this.monthlyPrice,
    this.sessionsPerMonth = 12,
    this.features = const [],
    this.status = 'active',
    this.trainerIncluded = false,
    this.totalPTSessions = 0,
    this.usedPTSessions = 0,
    this.assignedTrainerId,
    required this.raw,
  });

  bool get isActive =>
      status == 'active' &&
      (endDate == null || endDate!.isAfter(DateTime.now()));
  bool get isExpiringSoon {
    if (endDate == null) return false;
    return endDate!.difference(DateTime.now()).inDays <= 7;
  }

  int get remainingDays =>
      endDate != null ? endDate!.difference(DateTime.now()).inDays : 999;

  int get remainingPTSessions => totalPTSessions - usedPTSessions;

  bool get hasPTRemaining => trainerIncluded && remainingPTSessions > 0;

  factory Subscription.fromJson(Map<String, dynamic> j) => Subscription(
    id: j['id'] ?? '',
    memberId: j['member_id'] ?? '',
    type: SubscriptionType.values.firstWhere(
      (t) => t.value == j['type'],
      orElse: () => SubscriptionType.basic,
    ),
    startDate: j['start_date'] != null
        ? DateTime.tryParse(j['start_date']) ?? DateTime.now()
        : DateTime.now(),
    endDate: j['end_date'] != null ? DateTime.tryParse(j['end_date']) : null,
    monthlyPrice: (j['monthly_price'] as num?)?.toDouble() ?? 0.0,
    sessionsPerMonth: j['sessions_per_month'] ?? 12,
    features:
        (j['features'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
        [],
    status: j['status'] ?? 'active',
    trainerIncluded: j['trainer_included'] == true,
    totalPTSessions: j['total_pt_sessions'] ?? 0,
    usedPTSessions: j['used_pt_sessions'] ?? 0,
    assignedTrainerId: j['assigned_trainer_id'],
    raw: j,
  );
}

// ─── Medical History & Emergency Info ───────────────────────
class MedicalCondition {
  final String id;
  final String memberId;
  final String conditionName;
  final String? severity; // mild, moderate, severe
  final String? diagnosedDate;
  final String? treatment;
  final String? medications;
  final bool isEmergency;
  final String? notes;
  final DateTime? createdAt;
  final Map<String, dynamic> raw;

  const MedicalCondition({
    required this.id,
    required this.memberId,
    required this.conditionName,
    this.severity,
    this.diagnosedDate,
    this.treatment,
    this.medications,
    this.isEmergency = false,
    this.notes,
    this.createdAt,
    required this.raw,
  });

  factory MedicalCondition.fromJson(Map<String, dynamic> j) => MedicalCondition(
    id: j['id'] ?? '',
    memberId: j['member_id'] ?? '',
    conditionName: j['condition_name'] ?? '',
    severity: j['severity'],
    diagnosedDate: j['diagnosed_date'],
    treatment: j['treatment'],
    medications: j['medications'],
    isEmergency: j['is_emergency'] ?? false,
    notes: j['notes'],
    createdAt: j['created_at'] != null
        ? DateTime.tryParse(j['created_at'])
        : null,
    raw: j,
  );
}

class EmergencyContact {
  final String id;
  final String memberId;
  final String name;
  final String relationship;
  final String phone;
  final String? email;
  final bool isPrimary;
  final Map<String, dynamic> raw;

  const EmergencyContact({
    required this.id,
    required this.memberId,
    required this.name,
    required this.relationship,
    required this.phone,
    this.email,
    this.isPrimary = false,
    required this.raw,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> j) => EmergencyContact(
    id: j['id'] ?? '',
    memberId: j['member_id'] ?? '',
    name: j['name'] ?? '',
    relationship: j['relationship'] ?? '',
    phone: j['phone'] ?? '',
    email: j['email'],
    isPrimary: j['is_primary'] ?? false,
    raw: j,
  );
}
