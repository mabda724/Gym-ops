class SubscriptionPlan {
  final String id;
  final String name;
  final String type;
  final double price;
  final int durationMonths;
  final String features;
  final bool isActive;

  SubscriptionPlan({
    required this.id,
    required this.name,
    this.type = 'monthly',
    this.price = 0,
    this.durationMonths = 1,
    this.features = '[]',
    this.isActive = true,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) => SubscriptionPlan(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    type: json['type'] ?? 'monthly',
    price: (json['price'] ?? 0).toDouble(),
    durationMonths: json['duration_months'] ?? 1,
    features: json['features'] ?? '[]',
    isActive: json['is_active'] == 1 || json['is_active'] == true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'price': price,
    'duration_months': durationMonths,
    'features': features,
    'is_active': isActive ? 1 : 0,
  };
}

class License {
  final String id;
  final String licenseKey;
  final String licenseType;
  final String organization;
  final int branchesAllowed;
  final String issuedAt;
  final String expiresAt;
  final bool isTrial;
  final String status;
  final int graceDays;
  final String createdBy;
  final String notes;

  License({
    required this.id,
    required this.licenseKey,
    this.licenseType = '',
    this.organization = '',
    this.branchesAllowed = 1,
    this.issuedAt = '',
    this.expiresAt = '',
    this.isTrial = false,
    this.status = 'active',
    this.graceDays = 14,
    this.createdBy = '',
    this.notes = '',
  });

  factory License.fromJson(Map<String, dynamic> json) => License(
    id: json['id'] ?? '',
    licenseKey: json['license_key'] ?? '',
    licenseType: json['license_type'] ?? '',
    organization: json['organization'] ?? '',
    branchesAllowed: json['branches_allowed'] ?? 1,
    issuedAt: json['issued_at'] ?? '',
    expiresAt: json['expires_at'] ?? '',
    isTrial: json['is_trial'] == 1 || json['is_trial'] == true,
    status: json['status'] ?? 'active',
    graceDays: json['grace_days'] ?? 14,
    createdBy: json['created_by'] ?? '',
    notes: json['notes'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'license_key': licenseKey,
    'license_type': licenseType,
    'organization': organization,
    'branches_allowed': branchesAllowed,
    'issued_at': issuedAt,
    'expires_at': expiresAt,
    'is_trial': isTrial ? 1 : 0,
    'status': status,
    'grace_days': graceDays,
    'created_by': createdBy,
    'notes': notes,
  };
}

class AppUser {
  final String id;
  final String username;
  final String role;
  final String fullName;
  final String email;
  final String branch;
  final String? branchId;
  final bool canManagePermissions;
  final String createdAt;
  final String? lastLogin;
  final bool isActive;

  AppUser({
    required this.id,
    required this.username,
    this.role = 'receptionist',
    this.fullName = '',
    this.email = '',
    this.branch = '',
    this.branchId,
    this.canManagePermissions = false,
    this.createdAt = '',
    this.lastLogin,
    this.isActive = true,
  });

  // RBAC helper methods
  bool get isDeveloper => role == 'developer';
  bool get isSuperAdmin => role == 'super_admin';
  bool get isAdmin => role == 'admin' || role == 'super_admin';
  bool get isReceptionist => role == 'receptionist';
  bool get isTrainer => role == 'trainer';
  bool get isClient => role == 'client';

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] ?? '',
    username: json['username'] ?? '',
    role: json['role'] ?? 'receptionist',
    fullName: json['full_name'] ?? '',
    email: json['email'] ?? '',
    branch: json['branch'] ?? '',
    branchId: json['branch_id'],
    canManagePermissions: json['can_manage_permissions'] == 1 || json['can_manage_permissions'] == true,
    createdAt: json['created_at'] ?? '',
    lastLogin: json['last_login'],
    isActive: json['is_active'] == 1 || json['is_active'] == true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'role': role,
    'full_name': fullName,
    'email': email,
    'branch': branch,
    'branch_id': branchId,
    'can_manage_permissions': canManagePermissions ? 1 : 0,
    'created_at': createdAt,
    'last_login': lastLogin,
    'is_active': isActive ? 1 : 0,
  };
}

class EmailConfig {
  final String id;
  final String smtpServer;
  final int smtpPort;
  final String username;
  final String passwordEnc;
  final String fromEmail;
  final String fromName;
  final bool useTls;

  EmailConfig({
    required this.id,
    this.smtpServer = 'smtp.gmail.com',
    this.smtpPort = 587,
    this.username = '',
    this.passwordEnc = '',
    this.fromEmail = '',
    this.fromName = 'FitnessCenter Reports',
    this.useTls = true,
  });

  factory EmailConfig.fromJson(Map<String, dynamic> json) => EmailConfig(
    id: json['id'] ?? '',
    smtpServer: json['smtp_server'] ?? 'smtp.gmail.com',
    smtpPort: json['smtp_port'] ?? 587,
    username: json['username'] ?? '',
    passwordEnc: json['password_enc'] ?? '',
    fromEmail: json['from_email'] ?? '',
    fromName: json['from_name'] ?? 'FitnessCenter Reports',
    useTls: json['use_tls'] == 1 || json['use_tls'] == true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'smtp_server': smtpServer,
    'smtp_port': smtpPort,
    'username': username,
    'password_enc': passwordEnc,
    'from_email': fromEmail,
    'from_name': fromName,
    'use_tls': useTls ? 1 : 0,
  };
}

class ScheduleSession {
  final String id;
  final String coachName;
  final String className;
  final String dayOfWeek;
  final String startTime;
  final int durationMinutes;
  final String branch;
  final int capacity;
  final int enrolled;
  final String status;

  ScheduleSession({
    required this.id,
    this.coachName = '',
    this.className = '',
    this.dayOfWeek = 'Mon',
    this.startTime = '06:00',
    this.durationMinutes = 60,
    this.branch = '',
    this.capacity = 20,
    this.enrolled = 0,
    this.status = 'active',
  });

  factory ScheduleSession.fromJson(Map<String, dynamic> json) => ScheduleSession(
    id: json['id'] ?? '',
    coachName: json['coach_name'] ?? '',
    className: json['class_name'] ?? '',
    dayOfWeek: json['day_of_week'] ?? 'Mon',
    startTime: json['start_time'] ?? '06:00',
    durationMinutes: json['duration_minutes'] ?? 60,
    branch: json['branch'] ?? '',
    capacity: json['capacity'] ?? 20,
    enrolled: json['enrolled'] ?? 0,
    status: json['status'] ?? 'active',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'coach_name': coachName,
    'class_name': className,
    'day_of_week': dayOfWeek,
    'start_time': startTime,
    'duration_minutes': durationMinutes,
    'branch': branch,
    'capacity': capacity,
    'enrolled': enrolled,
    'status': status,
  };
}

class AuditLog {
  final String id;
  final String userId;
  final String action;
  final String details;
  final String timestamp;

  AuditLog({
    required this.id,
    required this.userId,
    required this.action,
    this.details = '',
    this.timestamp = '',
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) => AuditLog(
    id: json['id'] ?? '',
    userId: json['user_id'] ?? '',
    action: json['action'] ?? '',
    details: json['details'] ?? '',
    timestamp: json['timestamp'] ?? '',
  );
}
