import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/app_table.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/responsive_builder.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/state_widget.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  int _selectedIdx = -1;
  final AuthService _authService = authService;
  
  // New RBAC roles
  static const List<String> _rbacRoles = [
    'developer',
    'super_admin',
    'admin',
    'receptionist',
    'trainer',
    'client',
  ];

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersProvider);
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.users,
      autoStart: true,
      child: Container(
        color: bgColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Users',
                icon: Icons.manage_accounts_rounded,
                trailing: Row(children: [
                  const OnboardingHelpButton(tutorial: OnboardingTutorial.users),
                  _ActionChip(label: '+ Add User', icon: Icons.person_add_rounded, color: AppColors.accent, onTap: () => _showAddUserDialog(context, ref)),
                const SizedBox(width: 6),
                _ActionChip(label: 'Edit', icon: Icons.edit_rounded, color: AppColors.warm, onTap: () {
                  if (_selectedIdx >= 0) _showEditUserDialog(context, ref);
                }),
                const SizedBox(width: 6),
                _ActionChip(label: 'Toggle Active', icon: Icons.toggle_on_rounded, color: AppColors.blue, onTap: () {
                  if (_selectedIdx >= 0) _toggleActive(context, ref);
                }),
              ]),
            ),
            const SizedBox(height: 24),
            usersAsync.when(
              data: (List<AppUser> users) {
                final active = users.where((u) => u.isActive).length;
                final admins = users.where((u) => u.isAdmin).length;
                final operators = users.where((u) => u.role == 'operator').length;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: KpiCard(title: 'Users', value: '${users.length}', subtitle: 'registered', color: AppColors.accent, icon: Icons.people_rounded, gradient: AppColors.accentGradient)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Active', value: '$active', subtitle: 'enabled', color: AppColors.blue, icon: Icons.verified_user_rounded, gradient: AppColors.blueGradient)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Admins', value: '$admins', subtitle: 'elevated', color: AppColors.purple, icon: Icons.admin_panel_settings_rounded, gradient: AppColors.purpleGradient)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Operators', value: '$operators', subtitle: 'restricted', color: AppColors.warm, icon: Icons.support_agent_rounded, gradient: AppColors.warmGradient)),
                      ],
                    ),
                    const SizedBox(height: 28),
                    SectionHeader(title: 'User Directory', icon: Icons.badge_rounded),
                    const SizedBox(height: 16),
                    AppTable(
                      columns: const [
                        ('u', 'Username', 130), ('n', 'Name', 180), ('r', 'Role', 120),
                        ('em', 'Email', 170), ('l', 'Last Login', 130), ('a', 'Active', 55),
                      ],
                      rows: users.map((u) => <String>[
                        u.username, u.fullName, u.role.replaceAll('_', ' ').toUpperCase(),
                        u.email,
                        u.lastLogin?.substring(0, u.lastLogin!.length > 16 ? 16 : u.lastLogin!.length) ?? 'Never',
                        u.isActive ? 'Yes' : 'No',
                      ]).toList(),
                      onRowTap: (i) => setState(() => _selectedIdx = i),
                      selectedRow: _selectedIdx,
                    ),
                  ],
                );
              },
              loading: () => const ScreenSkeleton(kpiCount: 3),
              error: (e, _) => StateWidget(
                type: StateType.error,
                message: 'Failed to load users',
                onRetry: () => refreshUsers(ref),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  void _showAddUserDialog(BuildContext context, WidgetRef ref) {
    final userCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String role = 'receptionist';
    String branch = branches.first;
    bool canManagePerms = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Text('New User', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _field('Username', userCtrl), _field('Full Name', nameCtrl),
                _field('Email', emailCtrl), _field('Password', passCtrl),
                _dropdown('Role', _rbacRoles, (v) => setDialogState(() => role = v ?? role)),
                _dropdown('Branch', branches, (v) => setDialogState(() => branch = v ?? branch)),
                // Show can_manage_permissions only for admin role
                if (role == 'admin')
                  CheckboxListTile(
                    title: const Text('Can Manage Permissions'),
                    subtitle: const Text('Allow this admin to grant/revoke permissions'),
                    value: canManagePerms,
                    onChanged: (v) => setDialogState(() => canManagePerms = v ?? false),
                  ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (userCtrl.text.trim().isEmpty || passCtrl.text.isEmpty) return;
                final hashed = _hashPassword(passCtrl.text);
                final userData = {
                  'username': userCtrl.text.trim(), 
                  'full_name': nameCtrl.text.trim(),
                  'email': emailCtrl.text.trim(), 
                  'password_hash': hashed,
                  'role': role, 
                  'branch': branch,
                  'can_manage_permissions': canManagePerms,
                };
                await ref.read(supabaseServiceProvider).createUser(userData);
                refreshUsers(ref);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('CREATE USER'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditUserDialog(BuildContext context, WidgetRef ref) {
    final users = ref.read(usersProvider).valueOrNull ?? [];
    if (_selectedIdx < 0 || _selectedIdx >= users.length) return;
    final user = users[_selectedIdx];
    final nameCtrl = TextEditingController(text: user.fullName);
    final emailCtrl = TextEditingController(text: user.email);
    final passCtrl = TextEditingController();
    String role = user.role;
    String branch = user.branch;
    bool canManagePerms = user.canManagePermissions ?? false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Expanded(child: Text('Edit: ${user.username}', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16))),
          ]),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.warm.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [
                    Icon(user.isActive ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 14, color: user.isActive ? AppColors.accent : AppColors.red),
                    const SizedBox(width: 6),
                    Text(user.isActive ? 'Active' : 'Inactive', style: GoogleFonts.inter(color: user.isActive ? AppColors.accent : AppColors.red, fontSize: 11, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Switch(
                      value: user.isActive,
                      onChanged: (val) async {
                        await ref.read(supabaseServiceProvider).updateUser(user.id, {'is_active': val ? 1 : 0});
                        refreshUsers(ref);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      activeColor: AppColors.accent,
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                _field('Full Name', nameCtrl), _field('Email', emailCtrl),
                _field('New Password (blank=keep)', passCtrl),
                _dropdown('Role', _rbacRoles, (v) => setDialogState(() => role = v ?? role)),
                _dropdown('Branch', branches, (v) => setDialogState(() => branch = v ?? branch)),
                // Show can_manage_permissions only for admin role
                if (role == 'admin')
                  CheckboxListTile(
                    title: const Text('Can Manage Permissions'),
                    subtitle: const Text('Allow this admin to grant/revoke permissions'),
                    value: canManagePerms,
                    onChanged: (v) => setDialogState(() => canManagePerms = v ?? false),
                  ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final data = <String, dynamic>{
                  'full_name': nameCtrl.text.trim(), 'email': emailCtrl.text.trim(),
                  'role': role, 'branch': branch,
                  'can_manage_permissions': canManagePerms,
                };
                if (passCtrl.text.isNotEmpty) {
                  data['password_hash'] = _hashPassword(passCtrl.text);
                }
                await ref.read(supabaseServiceProvider).updateUser(user.id, data);
                refreshUsers(ref);
                Navigator.pop(ctx);
              },
              child: const Text('SAVE CHANGES'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleActive(BuildContext context, WidgetRef ref) {
    final users = ref.read(usersProvider).valueOrNull ?? [];
    if (_selectedIdx < 0 || _selectedIdx >= users.length) return;
    final user = users[_selectedIdx];
    ref.read(supabaseServiceProvider).updateUser(user.id, {'is_active': user.isActive ? 0 : 1});
    refreshUsers(ref);
  }

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  static Widget _field(String label, TextEditingController ctrl) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(controller: ctrl, decoration: InputDecoration(labelText: label.toUpperCase())),
  );

  static Widget _dropdown(String label, List<String> items, Function(String?) onChanged) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DropdownButtonFormField<String>(
      value: items.first, items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
      onChanged: onChanged, decoration: InputDecoration(labelText: label.toUpperCase()),
    ),
  );
}

class _ActionChip extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionChip({required this.label, required this.icon, required this.color, required this.onTap});
  @override
  State<_ActionChip> createState() => _ActionChipState();
}

class _ActionChipState extends State<_ActionChip> {
  bool _hovering = false;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _hovering ? widget.color.withValues(alpha: 0.15) : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _hovering ? widget.color.withValues(alpha: 0.4) : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(widget.icon, size: 13, color: _hovering ? widget.color : (isDark ? AppColors.darkText3 : AppColors.lightText3)),
            const SizedBox(width: 5),
            Text(widget.label, style: GoogleFonts.inter(color: _hovering ? widget.color : (isDark ? AppColors.darkText2 : AppColors.lightText2), fontSize: 11, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}
