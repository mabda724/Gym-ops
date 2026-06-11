class ServiceType {
  final String id;
  final String name;
  final String? nameAr;
  final String category; // 'pt', 'nutrition', 'massage', 'assessment', 'other'
  final String description;
  final String? descriptionAr;
  final double basePrice;
  final int durationMinutes;
  final bool isRecurring;
  final bool isActive;
  final int sortOrder;
  final DateTime createdAt;

  ServiceType({
    required this.id,
    required this.name,
    this.nameAr,
    required this.category,
    required this.description,
    this.descriptionAr,
    required this.basePrice,
    required this.durationMinutes,
    required this.isRecurring,
    required this.isActive,
    required this.sortOrder,
    required this.createdAt,
  });

  factory ServiceType.fromJson(Map<String, dynamic> json) => ServiceType(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    nameAr: json['name_ar'],
    category: json['category'] ?? 'other',
    description: json['description'] ?? '',
    descriptionAr: json['description_ar'],
    basePrice: (json['base_price'] as num?)?.toDouble() ?? 0,
    durationMinutes: json['duration_minutes'] ?? 60,
    isRecurring: json['is_recurring'] ?? false,
    isActive: json['is_active'] ?? true,
    sortOrder: json['sort_order'] ?? 0,
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'name_ar': nameAr,
    'category': category,
    'description': description,
    'description_ar': descriptionAr,
    'base_price': basePrice,
    'duration_minutes': durationMinutes,
    'is_recurring': isRecurring,
    'is_active': isActive,
    'sort_order': sortOrder,
    'created_at': createdAt.toIso8601String(),
  };
}

class CustomerService {
  final String id;
  final String customerId;
  final String serviceTypeId;
  final String? serviceTypeName;
  final String? serviceCategory;
  final String? trainerId;
  final String? trainerName;
  final String? branchId;
  final String? branchName;
  final DateTime purchaseDate;
  final DateTime startDate;
  final DateTime? endDate;
  final int? quantityRemaining;
  final String status; // 'active', 'expired', 'used', 'cancelled'
  final double pricePaid;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  CustomerService({
    required this.id,
    required this.customerId,
    required this.serviceTypeId,
    this.serviceTypeName,
    this.serviceCategory,
    this.trainerId,
    this.trainerName,
    this.branchId,
    this.branchName,
    required this.purchaseDate,
    required this.startDate,
    this.endDate,
    this.quantityRemaining,
    required this.status,
    required this.pricePaid,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == 'active' 
      && (endDate == null || endDate!.isAfter(DateTime.now()))
      && (quantityRemaining == null || quantityRemaining! > 0);
  
  bool get isPTService => serviceCategory == 'pt';
  bool get isNutritionService => serviceCategory == 'nutrition';
  bool get isUnlimited => quantityRemaining == null;

  factory CustomerService.fromJson(Map<String, dynamic> json) => CustomerService(
    id: json['id'] ?? '',
    customerId: json['customer_id'] ?? '',
    serviceTypeId: json['service_type_id'] ?? '',
    serviceTypeName: json['service_name'],
    serviceCategory: json['service_category'],
    trainerId: json['trainer_id'],
    trainerName: json['trainer_name'],
    branchId: json['branch_id'],
    branchName: json['branch_name'],
    purchaseDate: DateTime.tryParse(json['purchase_date']?.toString() ?? '') ?? DateTime.now(),
    startDate: DateTime.tryParse(json['start_date']?.toString() ?? '') ?? DateTime.now(),
    endDate: json['end_date'] != null ? DateTime.tryParse(json['end_date'].toString()) : null,
    quantityRemaining: json['quantity_remaining'],
    status: json['status'] ?? 'active',
    pricePaid: (json['price_paid'] as num?)?.toDouble() ?? 0,
    notes: json['notes'],
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer_id': customerId,
    'service_type_id': serviceTypeId,
    'service_name': serviceTypeName,
    'service_category': serviceCategory,
    'trainer_id': trainerId,
    'trainer_name': trainerName,
    'branch_id': branchId,
    'branch_name': branchName,
    'purchase_date': purchaseDate.toIso8601String(),
    'start_date': startDate.toIso8601String(),
    'end_date': endDate?.toIso8601String(),
    'quantity_remaining': quantityRemaining,
    'status': status,
    'price_paid': pricePaid,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}

class Transaction {
  final String id;
  final String customerId;
  final String? branchId;
  final String? branchName;
  final String transactionType; // 'visit', 'purchase', 'pt_session', 'service_usage', etc.
  final double amount;
  final String currency;
  final String? paymentMethod;
  final String? referenceId;
  final String? referenceTable;
  final String? description;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final String? createdBy;

  Transaction({
    required this.id,
    required this.customerId,
    this.branchId,
    this.branchName,
    required this.transactionType,
    required this.amount,
    this.currency = 'SAR',
    this.paymentMethod,
    this.referenceId,
    this.referenceTable,
    this.description,
    this.metadata,
    required this.createdAt,
    this.createdBy,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'] ?? '',
    customerId: json['customer_id'] ?? '',
    branchId: json['branch_id'],
    branchName: json['branch_name'],
    transactionType: json['transaction_type'] ?? 'other',
    amount: (json['amount'] as num?)?.toDouble() ?? 0,
    currency: json['currency'] ?? 'SAR',
    paymentMethod: json['payment_method'],
    referenceId: json['reference_id'],
    referenceTable: json['reference_table'],
    description: json['description'],
    metadata: json['metadata'] is Map ? Map<String, dynamic>.from(json['metadata']) : null,
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    createdBy: json['created_by'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer_id': customerId,
    'branch_id': branchId,
    'branch_name': branchName,
    'transaction_type': transactionType,
    'amount': amount,
    'currency': currency,
    'payment_method': paymentMethod,
    'reference_id': referenceId,
    'reference_table': referenceTable,
    'description': description,
    'metadata': metadata,
    'created_at': createdAt.toIso8601String(),
    'created_by': createdBy,
  };
}

class TrainerAvailability {
  final String id;
  final String trainerId;
  final String? trainerName;
  final String branchId;
  final String? branchName;
  final int dayOfWeek; // 1=Monday, 7=Sunday
  final String startTime;
  final String endTime;
  final bool isAvailable;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  TrainerAvailability({
    required this.id,
    required this.trainerId,
    this.trainerName,
    required this.branchId,
    this.branchName,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String get dayName {
    const days = ['', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[dayOfWeek];
  }

  factory TrainerAvailability.fromJson(Map<String, dynamic> json) => TrainerAvailability(
    id: json['id'] ?? '',
    trainerId: json['trainer_id'] ?? '',
    trainerName: json['trainer_name'],
    branchId: json['branch_id'] ?? '',
    branchName: json['branch_name'],
    dayOfWeek: json['day_of_week'] ?? 1,
    startTime: json['start_time'] ?? '09:00',
    endTime: json['end_time'] ?? '18:00',
    isAvailable: json['is_available'] ?? true,
    notes: json['notes'],
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'trainer_id': trainerId,
    'trainer_name': trainerName,
    'branch_id': branchId,
    'branch_name': branchName,
    'day_of_week': dayOfWeek,
    'start_time': startTime,
    'end_time': endTime,
    'is_available': isAvailable,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}

class BranchVisit {
  final String id;
  final String customerId;
  final String branchId;
  final String? branchName;
  final DateTime checkIn;
  final DateTime? checkOut;
  final String visitMethod; // 'qr', 'manual', 'mobile_app', 'biometric'
  final String? purpose;
  final String? notes;
  final DateTime createdAt;

  BranchVisit({
    required this.id,
    required this.customerId,
    required this.branchId,
    this.branchName,
    required this.checkIn,
    this.checkOut,
    required this.visitMethod,
    this.purpose,
    this.notes,
    required this.createdAt,
  });

  Duration? get duration {
    if (checkOut == null) return null;
    return checkOut!.difference(checkIn);
  }

  factory BranchVisit.fromJson(Map<String, dynamic> json) => BranchVisit(
    id: json['id'] ?? '',
    customerId: json['customer_id'] ?? '',
    branchId: json['branch_id'] ?? '',
    branchName: json['branch_name'],
    checkIn: DateTime.tryParse(json['check_in']?.toString() ?? '') ?? DateTime.now(),
    checkOut: json['check_out'] != null ? DateTime.tryParse(json['check_out'].toString()) : null,
    visitMethod: json['visit_method'] ?? 'qr',
    purpose: json['purpose'],
    notes: json['notes'],
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer_id': customerId,
    'branch_id': branchId,
    'branch_name': branchName,
    'check_in': checkIn.toIso8601String(),
    'check_out': checkOut?.toIso8601String(),
    'visit_method': visitMethod,
    'purpose': purpose,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
  };
}
