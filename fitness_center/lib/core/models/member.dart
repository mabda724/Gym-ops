class Member {
  final String id;
  final String systemId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String branch; // Home branch (preferred, not restricted)
  final String coachId;
  final String subscriptionPlan;
  final String status; // 'active', 'inactive', 'blocked', 'pending'
  final String joinDate;
  final String lastVisit;
  final String notes;
  final String createdAt;
  final String trainingCategory;
  final String photoUrl;
  final bool isBlocked;
  final String? blockedReason;
  final DateTime? blockedAt;
  final DateTime? unblockedAt;
  final bool canTrainInAnyBranch; // New field to allow training in any branch

  Member({
    required this.id,
    required this.systemId,
    required this.firstName,
    required this.lastName,
    this.email = '',
    this.phone = '',
    this.branch = '',
    this.coachId = '',
    this.subscriptionPlan = '',
    this.status = 'active',
    this.joinDate = '',
    this.lastVisit = '',
    this.notes = '',
    this.createdAt = '',
    this.trainingCategory = '',
    this.photoUrl = '',
    this.isBlocked = false,
    this.blockedReason,
    this.blockedAt,
    this.unblockedAt,
    this.canTrainInAnyBranch = true, // Default to true for flexibility
  });

  String get fullName => '$firstName $lastName';
  String get initials => '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'.toUpperCase();

  factory Member.fromJson(Map<String, dynamic> json) => Member(
    id: json['id'] ?? '',
    systemId: json['system_id'] ?? '',
    firstName: json['first_name'] ?? '',
    lastName: json['last_name'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
    branch: json['branch'] ?? '',
    coachId: json['coach_id'] ?? '',
    subscriptionPlan: json['subscription_plan'] ?? '',
    status: json['status'] ?? 'active',
    joinDate: json['join_date'] ?? '',
    lastVisit: json['last_visit'] ?? '',
    notes: json['notes'] ?? '',
    createdAt: json['created_at'] ?? '',
    trainingCategory: json['training_category'] ?? '',
    photoUrl: json['photo_url'] ?? '',
    isBlocked: json['is_blocked'] ?? false,
    blockedReason: json['blocked_reason'],
    blockedAt: json['blocked_at'] != null ? DateTime.tryParse(json['blocked_at'].toString()) : null,
    unblockedAt: json['unblocked_at'] != null ? DateTime.tryParse(json['unblocked_at'].toString()) : null,
    canTrainInAnyBranch: json['can_train_in_any_branch'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'system_id': systemId,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'phone': phone,
    'branch': branch,
    'coach_id': coachId,
    'subscription_plan': subscriptionPlan,
    'status': status,
    'join_date': joinDate,
    'last_visit': lastVisit,
    'notes': notes,
    'created_at': createdAt,
    'training_category': trainingCategory,
    'photo_url': photoUrl,
    'is_blocked': isBlocked,
    'blocked_reason': blockedReason,
    'blocked_at': blockedAt?.toIso8601String(),
    'unblocked_at': unblockedAt?.toIso8601String(),
    'can_train_in_any_branch': canTrainInAnyBranch,
  };
}
