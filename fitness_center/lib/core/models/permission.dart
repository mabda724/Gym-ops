class Permission {
  final String id;
  final String name;
  final String description;
  final String module;
  final List<String> actions;

  Permission({
    required this.id,
    required this.name,
    required this.description,
    required this.module,
    required this.actions,
  });

  factory Permission.fromJson(Map<String, dynamic> json) {
    return Permission(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      module: json['module'] as String,
      actions: List<String>.from(json['actions'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'module': module,
      'actions': actions,
    };
  }
}

class Role {
  final String id;
  final String name;
  final String description;
  final List<String> permissionIds;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Role({
    required this.id,
    required this.name,
    required this.description,
    required this.permissionIds,
    required this.createdAt,
    this.updatedAt,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      permissionIds: List<String>.from(json['permission_ids'] as List),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'permission_ids': permissionIds,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class UserPermission {
  final String userId;
  final List<String> roleIds;
  final List<String> customPermissionIds;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserPermission({
    required this.userId,
    required this.roleIds,
    required this.customPermissionIds,
    required this.createdAt,
    this.updatedAt,
  });

  factory UserPermission.fromJson(Map<String, dynamic> json) {
    return UserPermission(
      userId: json['user_id'] as String,
      roleIds: List<String>.from(json['role_ids'] as List),
      customPermissionIds: List<String>.from(json['custom_permission_ids'] as List),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'role_ids': roleIds,
      'custom_permission_ids': customPermissionIds,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
