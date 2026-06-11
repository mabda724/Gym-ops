// ═══════════════════════════════════════════════════════════════
// Core Models - Shared between desktop and mobile
// ═══════════════════════════════════════════════════════════════

class AppUser {
  final String id;
  final String username;
  final String fullName;
  final String email;
  final String role;
  final String? phone;
  final String? avatarUrl;
  final String? branch;
  final bool isActive;
  final Map<String, dynamic> raw;

  const AppUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    required this.role,
    this.phone,
    this.avatarUrl,
    this.branch,
    this.isActive = true,
    required this.raw,
  });

  bool get isAdmin => role == 'admin';
  bool get isStaff => role == 'staff';

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] ?? '',
        username: j['username'] ?? '',
        fullName: j['full_name'] ?? '',
        email: j['email'] ?? '',
        role: j['role'] ?? 'staff',
        phone: j['phone'],
        avatarUrl: j['avatar_url'],
        branch: j['branch'],
        isActive: j['is_active'] == true || j['is_active'] == 1,
        raw: j,
      );
}
