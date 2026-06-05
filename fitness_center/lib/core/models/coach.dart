class Coach {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String specialization;
  final String certifications;
  final String branch;
  final double rating;
  final int sessionsPerWeek;
  final int clientCount;
  final String status;
  final String createdAt;

  Coach({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.email = '',
    this.phone = '',
    this.specialization = '',
    this.certifications = '[]',
    this.branch = '',
    this.rating = 0,
    this.sessionsPerWeek = 0,
    this.clientCount = 0,
    this.status = 'active',
    this.createdAt = '',
  });

  String get fullName => '$firstName $lastName';
  String get initials => '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'.toUpperCase();

  factory Coach.fromJson(Map<String, dynamic> json) => Coach(
    id: json['id'] ?? '',
    firstName: json['first_name'] ?? '',
    lastName: json['last_name'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
    specialization: json['specialization'] ?? '',
    certifications: json['certifications'] ?? '[]',
    branch: json['branch'] ?? '',
    rating: (json['rating'] ?? 0).toDouble(),
    sessionsPerWeek: json['sessions_per_week'] ?? 0,
    clientCount: json['client_count'] ?? 0,
    status: json['status'] ?? 'active',
    createdAt: json['created_at'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'phone': phone,
    'specialization': specialization,
    'certifications': certifications,
    'branch': branch,
    'rating': rating,
    'sessions_per_week': sessionsPerWeek,
    'client_count': clientCount,
    'status': status,
    'created_at': createdAt,
  };
}
