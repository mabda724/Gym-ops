import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/models/member.dart';
import '../../core/services/export_service.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/app_table.dart';
import '../../core/widgets/export_bar.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/app_action_chip.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  int _selectedIdx = -1;
  String _selectedBranch = 'All Branches';

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(membersProvider);
    final isDark = ref.watch(isDarkProvider);

    return Container(
      color: isDark ? AppColors.darkBg : AppColors.lightBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Members',
              icon: Icons.people_rounded,
              trailing: Row(
                children: [
                  _buildBranchFilter(isDark),
                  const SizedBox(width: 8),
                  AppActionChip(label: '+ Add', icon: Icons.add_rounded, color: AppColors.accent, onTap: () => _showAddMemberDialog(context, ref)),
                  const SizedBox(width: 6),
                  AppActionChip(label: 'Edit', icon: Icons.edit_rounded, color: AppColors.warm, onTap: () {
                    if (_selectedIdx >= 0) _showEditMemberDialog(context, ref);
                  }),
                  const SizedBox(width: 6),
                  AppActionChip(label: 'ID Card', icon: Icons.badge_rounded, color: AppColors.blue, onTap: () {
                    if (_selectedIdx >= 0) _showIdCard(context, ref);
                  }),
                  const SizedBox(width: 6),
                  AppActionChip(label: 'QR', icon: Icons.qr_code_rounded, color: AppColors.purple, onTap: () {
                    if (_selectedIdx >= 0) _showQrCode(context, ref);
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),
            membersAsync.when(
              data: (List<Member> members) {
                var filtered = members;
                if (_selectedBranch != 'All Branches') {
                  filtered = members.where((m) => m.branch == _selectedBranch).toList();
                }
                final active = filtered.where((m) => m.status == 'active').length;
                return Column(
                  children: [
                    Row(children: [
                      Expanded(child: KpiCard(title: 'Total', value: '${filtered.length}', subtitle: 'all members', color: AppColors.accent, icon: Icons.people_rounded)),
                      const SizedBox(width: 12),
                      Expanded(child: KpiCard(title: 'Active', value: '$active', subtitle: '${filtered.isEmpty ? 0 : active * 100 ~/ filtered.length}% active rate', color: AppColors.blue, icon: Icons.check_circle_rounded)),
                      const SizedBox(width: 12),
                      Expanded(child: KpiCard(title: 'Inactive', value: '${filtered.length - active}', subtitle: 'need follow-up', color: AppColors.warm, icon: Icons.pause_circle_rounded)),
                      const SizedBox(width: 12),
                      Expanded(child: KpiCard(title: 'QR Codes', value: '${filtered.length}', subtitle: 'unique IDs', color: AppColors.purple, icon: Icons.qr_code_rounded)),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      ExportBar(
                        title: 'Members',
                        onExcel: () {
                          final headers = ['ID', 'Name', 'Email', 'Branch', 'Category', 'Plan', 'Status'];
                          final rows = filtered.map((m) => [m.systemId, m.fullName, m.email, m.branch, m.trainingCategory, m.subscriptionPlan, m.status]).toList();
                          ExportService().exportHtml('Members Report', headers, rows, subtitle: '${_selectedBranch == "All Branches" ? "All branches" : _selectedBranch}');
                        },
                        onPdf: () {
                          final headers = ['ID', 'Name', 'Email', 'Branch', 'Category', 'Plan', 'Status'];
                          final rows = filtered.map((m) => [m.systemId, m.fullName, m.email, m.branch, m.trainingCategory, m.subscriptionPlan, m.status]).toList();
                          ExportService().exportCsv('Members Report', headers, rows);
                        },
                        onHtml: () {
                          final headers = ['ID', 'Name', 'Email', 'Branch', 'Category', 'Plan', 'Status'];
                          final rows = filtered.map((m) => [m.systemId, m.fullName, m.email, m.branch, m.trainingCategory, m.subscriptionPlan, m.status]).toList();
                          ExportService().exportCsv('Members Export', headers, rows);
                        },
                      ),
                      const Spacer(),
                      _StatusFilter(label: 'All', count: filtered.length, isActive: true, color: AppColors.accent),
                    ]),
                    const SizedBox(height: 12),
                    AppTable(
                      columns: const [
                        ('sid', 'ID', 100), ('nm', 'Name', 160), ('em', 'Email', 160),
                        ('br', 'Branch', 120), ('tc', 'Category', 110), ('pl', 'Plan', 90), ('st', 'Status', 70),
                      ],
                      rows: filtered.map((m) => <String>[
                        m.systemId, '${m.firstName} ${m.lastName}', m.email, m.branch,
                        m.trainingCategory.isEmpty ? '---' : m.trainingCategory,
                        m.subscriptionPlan.isEmpty ? '---' : m.subscriptionPlan, m.status,
                      ]).toList(),
                      onRowTap: (i) => setState(() => _selectedIdx = i),
                      selectedRow: _selectedIdx,
                    ),
                  ],
                );
              },
              loading: () => const Center(child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              )),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchFilter(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: DropdownButton<String>(
        value: _selectedBranch,
        underline: const SizedBox(),
        isDense: true,
        style: GoogleFonts.inter(color: isDark ? AppColors.darkText : AppColors.lightText, fontSize: 11),
        items: ['All Branches', ...branches].map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
        onChanged: (v) => setState(() => _selectedBranch = v ?? 'All Branches'),
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context, WidgetRef ref) {
    final fnCtrl = TextEditingController();
    final lnCtrl = TextEditingController();
    final emCtrl = TextEditingController();
    final phCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String branch = branches.first;
    String plan = 'Standard';
    final selectedCats = <String>{};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 16)),
              const SizedBox(width: 10),
              Text('New Member', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
            ],
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _field('First Name', fnCtrl), _field('Last Name', lnCtrl),
                _field('Email', emCtrl), _field('Phone', phCtrl),
                _dropdown('Branch', branches, (v) => setDialogState(() => branch = v ?? branch)),
                _dropdown('Plan', const ['Standard', 'Premium', 'Casual'], (v) => setDialogState(() => plan = v ?? plan)),
                const SizedBox(height: 10),
                _buildCategorySelector(ref, selectedCats, setDialogState),
                const SizedBox(height: 10),
                _field('Notes', notesCtrl),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (fnCtrl.text.trim().isEmpty || lnCtrl.text.trim().isEmpty) return;
                final sid = await ref.read(supabaseServiceProvider).nextMemberId();
                await ref.read(supabaseServiceProvider).add('members', {
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                  'system_id': sid, 'first_name': fnCtrl.text.trim(), 'last_name': lnCtrl.text.trim(),
                  'email': emCtrl.text.trim(), 'phone': phCtrl.text.trim(), 'branch': branch,
                  'subscription_plan': plan, 'status': 'active',
                  'join_date': DateTime.now().toIso8601String().substring(0, 10),
                  'last_visit': DateTime.now().toIso8601String(), 'notes': notesCtrl.text.trim(),
                  'created_at': DateTime.now().toIso8601String(), 'training_category': selectedCats.join(', '),
                });
                refreshMembers(ref);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('ADD MEMBER'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditMemberDialog(BuildContext context, WidgetRef ref) {
    final members = ref.read(membersProvider).valueOrNull ?? [];
    if (_selectedIdx < 0 || _selectedIdx >= members.length) return;
    final member = members[_selectedIdx];
    final fnCtrl = TextEditingController(text: member.firstName);
    final lnCtrl = TextEditingController(text: member.lastName);
    final emCtrl = TextEditingController(text: member.email);
    final phCtrl = TextEditingController(text: member.phone);
    final notesCtrl = TextEditingController(text: member.notes);
    String branch = member.branch;
    String plan = member.subscriptionPlan;
    String status = member.status;
    final selectedCats = Set<String>.from(member.trainingCategory.split(', ').where((s) => s.isNotEmpty));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16)),
              const SizedBox(width: 10),
              Expanded(child: Text('Edit: ${member.fullName}', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16))),
            ],
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [
                    const Icon(Icons.badge_rounded, size: 14, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text('ID: ${member.systemId}', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w600)),
                  ]),
                ),
                const SizedBox(height: 12),
                _field('First Name', fnCtrl), _field('Last Name', lnCtrl),
                _field('Email', emCtrl), _field('Phone', phCtrl),
                _dropdown('Branch', branches, (v) => setDialogState(() => branch = v ?? branch)),
                _dropdown('Plan', const ['Standard', 'Premium', 'Casual'], (v) => setDialogState(() => plan = v ?? plan)),
                _dropdown('Status', const ['active', 'inactive', 'frozen', 'expired'], (v) => setDialogState(() => status = v ?? status)),
                const SizedBox(height: 10),
                _buildCategorySelector(ref, selectedCats, setDialogState),
                const SizedBox(height: 10),
                _field('Notes', notesCtrl),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: member.status == 'active' ? () {
                          ref.read(supabaseServiceProvider).updateMember(member.id, {'status': 'inactive'});
                          refreshMembers(ref);
                          Navigator.pop(ctx);
                        } : null,
                        icon: const Icon(Icons.pause_circle_outline, size: 16),
                        label: const Text('Deactivate'),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.warm, side: const BorderSide(color: AppColors.warm)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: member.status != 'active' ? () {
                          ref.read(supabaseServiceProvider).updateMember(member.id, {'status': 'active'});
                          refreshMembers(ref);
                          Navigator.pop(ctx);
                        } : null,
                        icon: const Icon(Icons.play_circle_outline, size: 16),
                        label: const Text('Activate'),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.accent, side: const BorderSide(color: AppColors.accent)),
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                ref.read(supabaseServiceProvider).updateMember(member.id, {
                  'first_name': fnCtrl.text.trim(), 'last_name': lnCtrl.text.trim(),
                  'email': emCtrl.text.trim(), 'phone': phCtrl.text.trim(),
                  'branch': branch, 'subscription_plan': plan, 'status': status,
                  'training_category': selectedCats.join(', '),
                  'notes': notesCtrl.text.trim(),
                });
                refreshMembers(ref);
                Navigator.pop(ctx);
              },
              child: const Text('SAVE CHANGES'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector(WidgetRef ref, Set<String> selectedCats, StateSetter setDialogState) {
    final catsAsync = ref.watch(trainingCategoriesProvider);
    return catsAsync.when(
      data: (cats) {
        if (cats.isEmpty) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkSurface2 : AppColors.lightSurface2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TRAINING CATEGORIES', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5,
                color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkText3 : AppColors.lightText3)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6, runSpacing: 6,
                children: cats.map((cat) {
                  final name = cat['name'] ?? '';
                  final isSelected = selectedCats.contains(name);
                  return FilterChip(
                    label: Text(name, style: GoogleFonts.inter(fontSize: 11)),
                    selected: isSelected,
                    onSelected: (val) {
                      setDialogState(() {
                        if (val) { selectedCats.add(name); } else { selectedCats.remove(name); }
                      });
                    },
                    selectedColor: AppColors.accent.withValues(alpha: 0.15),
                    checkmarkColor: AppColors.accent,
                    side: BorderSide(color: isSelected ? AppColors.accent.withValues(alpha: 0.4) : (Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder)),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  void _showIdCard(BuildContext context, WidgetRef ref) {
    final members = ref.read(membersProvider).valueOrNull ?? [];
    if (_selectedIdx < 0 || _selectedIdx >= members.length) return;
    final member = members[_selectedIdx];

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.badge_rounded, color: Colors.white, size: 22)),
            const SizedBox(height: 16),
            Text('MEMBER ID CARD', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1)),
            const SizedBox(height: 20),
            CircleAvatar(radius: 32, backgroundColor: AppColors.accent.withValues(alpha: 0.15), child: Text(member.initials, style: GoogleFonts.inter(color: AppColors.accent, fontSize: 22, fontWeight: FontWeight.w800))),
            const SizedBox(height: 16),
            _idRow('Name', member.fullName), _idRow('ID', member.systemId),
            _idRow('Branch', member.branch), _idRow('Category', member.trainingCategory),
            _idRow('Plan', member.subscriptionPlan), _idRow('Status', member.status),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))),
          ]),
        ),
      ),
    );
  }

  void _showQrCode(BuildContext context, WidgetRef ref) {
    final members = ref.read(membersProvider).valueOrNull ?? [];
    if (_selectedIdx < 0 || _selectedIdx >= members.length) return;
    final member = members[_selectedIdx];

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('MEMBER QR CODE', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1)),
            const SizedBox(height: 12),
            Text(member.fullName, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
            Text('ID: ${member.systemId}', style: GoogleFonts.inter(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.accent, width: 2), boxShadow: AppColors.glowShadow(AppColors.accent)),
              child: QrImageView(data: 'FCM:${member.systemId}', version: QrVersions.auto, size: 200, backgroundColor: Colors.white, foregroundColor: Colors.black),
            ),
            const SizedBox(height: 8),
            Text('FCM:${member.systemId}', style: GoogleFonts.inter(fontSize: 10, color: AppColors.darkText3)),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))),
          ]),
        ),
      ),
    );
  }

  Widget _idRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        SizedBox(width: 80, child: Text(label, style: GoogleFonts.inter(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 11))),
        Expanded(child: Text(value, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600))),
      ]),
    );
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

class _StatusFilter extends StatelessWidget {
  final String label;
  final int count;
  final bool isActive;
  final Color color;

  const _StatusFilter({required this.label, required this.count, required this.isActive, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isActive ? color.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isActive ? color.withValues(alpha: 0.3) : Colors.transparent),
      ),
      child: Text('$label ($count)', style: GoogleFonts.inter(color: isActive ? color : AppColors.darkText3, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}
