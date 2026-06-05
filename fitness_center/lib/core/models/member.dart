class Member {
  final String id;
  final String systemId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String branch;
  final String coachId;
  final String subscriptionPlan;
  final String status;
  final String joinDate;
  final String lastVisit;
  final String notes;
  final String createdAt;
  final String trainingCategory;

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
  };
}
