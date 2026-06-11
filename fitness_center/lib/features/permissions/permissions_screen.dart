import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/cinematic_theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/cinematic_lighting.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';
import '../../core/widgets/responsive_builder.dart';
import '../../core/config/theme.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/state_widget.dart';

class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  final AuthService _authService = authService;
  
  // Data
  List<Map<String, dynamic>> _permissions = [];
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _userPermissions = [];
  
  // UI State
  bool _loading = true;
  String _selectedTab = 'users'; // 'users' | 'roles' | 'permissions'
  String? _selectedUserId;
  Map<String, dynamic>? _selectedUser;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      // Check if user can manage permissions
      final canManage = await _authService.canManagePermissions();
      if (!canManage) {
        setState(() => _loading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You do not have permission to manage permissions')),
          );
        }
        return;
      }

      // Load all data in parallel
      final results = await Future.wait([
        _authService.getAllPermissions(),
        _loadUsers(),
      ]);

      setState(() {
        _permissions = results[0] as List<Map<String, dynamic>>;
        _users = results[1] as List<Map<String, dynamic>>;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error loading data. Please try again.')),
        );
      }
    }
  }

  Future<List<Map<String, dynamic>>> _loadUsers() async {
    try {
      final client = Supabase.instance.client;
      final response = await client
          .from('admin_users')
          .select('id, username, full_name, email, role, branch, is_active')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  Future<void> _loadUserPermissions(String userId) async {
    try {
      _userPermissions = await _authService.getUserPermissions(userId);
      setState(() {});
    } catch (e) {
      _userPermissions = [];
    }
  }

  Future<void> _togglePermission(String userId, String permissionKey, bool isAllowed) async {
    try {
      final success = await _authService.grantPermission(userId, permissionKey, isAllowed: isAllowed);
      if (success) {
        await _loadUserPermissions(userId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Permission ${isAllowed ? "granted" : "revoked"}')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update permission')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error updating permission.')),
        );
      }
    }
  }

  Future<void> _showUserPermissionDialog(Map<String, dynamic> user) async {
    setState(() {
      _selectedUser = user;
      _selectedUserId = user['id'];
    });
    await _loadUserPermissions(user['id']);

    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text('Manage Permissions: ${user['username']}'),
            content: SizedBox(
              width: 600,
              height: 500,
              child: Column(
                children: [
                  // User info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          child: Text(user['username'][0].toUpperCase()),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user['full_name'] ?? user['username']),
                            Text(
                              'Role: ${user['role']} | Branch: ${user['branch'] ?? "N/A"}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Permissions list grouped by category
                  Expanded(
                    child: _buildPermissionsList(setDialogState),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPermissionsList(StateSetter setDialogState) {
    // Group permissions by category
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (var perm in _permissions) {
      final category = perm['category'] ?? 'Other';
      grouped.putIfAbsent(category, () => []);
      grouped[category]!.add(perm);
    }

    // Create a map of user permissions for quick lookup
    final userPermsMap = <String, bool>{};
    for (var up in _userPermissions) {
      userPermsMap[up['permission_key']] = up['is_allowed'];
    }

    return ListView(
      children: grouped.entries.map((entry) {
        return ExpansionTile(
          title: Text(_formatCategory(entry.key)),
          children: entry.value.map((perm) {
            final permKey = perm['permission_key'];
            final isAllowed = userPermsMap[permKey] ?? false;
            return CheckboxListTile(
              title: Text(perm['permission_name']),
              subtitle: Text(perm['description'] ?? ''),
              value: isAllowed,
              onChanged: (value) {
                if (value != null) {
                  _togglePermission(_selectedUserId!, permKey, value);
                }
              },
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  String _formatCategory(String category) {
    return category.split('_').map((e) => e[0].toUpperCase() + e.substring(1)).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.permissions,
      autoStart: true,
      child: CinematicLighting(
      primaryColor: CinematicColors.neonCyan,
      secondaryColor: CinematicColors.neonPurple,
      enableParticles: false,
      enableOrbLighting: false,
      child: Scaffold(
        backgroundColor: isDark ? CinematicColors.cinematicBg : CinematicColors.cinematicLightBg,
        appBar: AppBar(
          title: Text(
            'Permission Management',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: _loading
            ? const Center(child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ))
            : SingleChildScrollView(
                padding: EdgeInsets.all(ResponsiveBuilder.isMobile(context) ? 16 : 32),
                child: _buildUsersPanel(isDark),
              ),
      ),
    );
  }

  Widget _buildUsersPanel(bool isDark) {
    return GlassmorphismContainer(
      opacity: 0.1,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Users & Permissions',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: CinematicColors.neonCyan,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _users.isEmpty
              ? Center(
                  child: Text(
                    'No users found',
                    style: GoogleFonts.outfit(
                      color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return _buildUserCard(user, isDark);
                  },
                ),
        ],
      ),
      ),
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user, bool isDark) {
    final role = user['role'] ?? 'unknown';
    final roleColor = _getRoleColor(role);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? CinematicColors.cinematicSurface : CinematicColors.cinematicLightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? CinematicColors.cinematicBorder : CinematicColors.cinematicLightBorder,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: roleColor.withValues(alpha: 0.2),
            child: Text(
              (user['username'] ?? 'U')[0].toUpperCase(),
              style: TextStyle(color: roleColor, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['full_name'] ?? user['username'],
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: roleColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: roleColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        role.toUpperCase(),
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: roleColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      user['branch'] ?? 'No Branch',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showUserPermissionDialog(user),
            tooltip: 'Manage Permissions',
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'developer':
        return Colors.purple;
      case 'super_admin':
        return Colors.red;
      case 'admin':
        return Colors.orange;
      case 'receptionist':
        return Colors.blue;
      case 'trainer':
        return Colors.green;
      case 'client':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}
