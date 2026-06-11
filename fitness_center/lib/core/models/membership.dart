class MembershipType {
  final String id;
  final String name;
  final String? nameAr;
  final String description;
  final String? descriptionAr;
  final double priceMonthly;
  final double priceYearly;
  final List<String> features;
  final int maxBranches;
  final bool allowsGuestPass;
  final bool isActive;
  final int sortOrder;
  final DateTime createdAt;

  MembershipType({
    required this.id,
    required this.name,
    this.nameAr,
    required this.description,
    this.descriptionAr,
    required this.priceMonthly,
    required this.priceYearly,
    required this.features,
    required this.maxBranches,
    required this.allowsGuestPass,
    required this.isActive,
    required this.sortOrder,
    required this.createdAt,
  });

  factory MembershipType.fromJson(Map<String, dynamic> json) => MembershipType(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    nameAr: json['name_ar'],
    description: json['description'] ?? '',
    descriptionAr: json['description_ar'],
    priceMonthly: (json['price_monthly'] as num?)?.toDouble() ?? 0,
    priceYearly: (json['price_yearly'] as num?)?.toDouble() ?? 0,
    features: json['features'] is List 
        ? List<String>.from(json['features']) 
        : [],
    maxBranches: json['max_branches'] ?? 8,
    allowsGuestPass: json['allows_guest_pass'] ?? false,
    isActive: json['is_active'] ?? true,
    sortOrder: json['sort_order'] ?? 0,
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'name_ar': nameAr,
    'description': description,
    'description_ar': descriptionAr,
    'price_monthly': priceMonthly,
    'price_yearly': priceYearly,
    'features': features,
    'max_branches': maxBranches,
    'allows_guest_pass': allowsGuestPass,
    'is_active': isActive,
    'sort_order': sortOrder,
    'created_at': createdAt.toIso8601String(),
  };
}

class CustomerMembership {
  final String id;
  final String customerId;
  final String membershipTypeId;
  final String? membershipTypeName;
  final String? branchId;
  final String? branchName;
  final DateTime startDate;
  final DateTime endDate;
  final bool autoRenew;
  final String status; // 'active', 'expired', 'cancelled', 'paused', 'pending'
  final String? paymentMethod;
  final String paymentFrequency; // 'monthly', 'yearly'
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  CustomerMembership({
    required this.id,
    required this.customerId,
    required this.membershipTypeId,
    this.membershipTypeName,
    this.branchId,
    this.branchName,
    required this.startDate,
    required this.endDate,
    required this.autoRenew,
    required this.status,
    this.paymentMethod,
    required this.paymentFrequency,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == 'active' && endDate.isAfter(DateTime.now());
  int get daysRemaining => endDate.difference(DateTime.now()).inDays;

  factory CustomerMembership.fromJson(Map<String, dynamic> json) => CustomerMembership(
    id: json['id'] ?? '',
    customerId: json['customer_id'] ?? '',
    membershipTypeId: json['membership_type_id'] ?? '',
    membershipTypeName: json['membership_type_name'],
    branchId: json['branch_id'],
    branchName: json['branch_name'],
    startDate: DateTime.tryParse(json['start_date']?.toString() ?? '') ?? DateTime.now(),
    endDate: DateTime.tryParse(json['end_date']?.toString() ?? '') ?? DateTime.now(),
    autoRenew: json['auto_renew'] ?? false,
    status: json['status'] ?? 'active',
    paymentMethod: json['payment_method'],
    paymentFrequency: json['payment_frequency'] ?? 'monthly',
    notes: json['notes'],
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer_id': customerId,
    'membership_type_id': membershipTypeId,
    'membership_type_name': membershipTypeName,
    'branch_id': branchId,
    'branch_name': branchName,
    'start_date': startDate.toIso8601String(),
    'end_date': endDate.toIso8601String(),
    'auto_renew': autoRenew,
    'status': status,
    'payment_method': paymentMethod,
    'payment_frequency': paymentFrequency,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}
