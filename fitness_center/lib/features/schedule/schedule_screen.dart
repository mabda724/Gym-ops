import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/models/models.dart';
import '../../core/widgets/app_table.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/export_bar.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  String _selectedBranch = 'All Branches';
  int _selectedIdx = -1;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final scheduleAsync = ref.watch(scheduleProvider);
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    return Container(
      color: bgColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Schedule',
              icon: Icons.calendar_view_week_rounded,
              trailing: Row(
                children: [
                  _buildBranchFilter(isDark),
                  const SizedBox(width: 8),
                  _ActionChip(label: '+ Add Session', icon: Icons.add_rounded, color: AppColors.accent, onTap: () => _showAddSessionDialog(context, ref)),
                  const SizedBox(width: 6),
                  _ActionChip(label: 'Edit', icon: Icons.edit_rounded, color: AppColors.warm, onTap: () {
                    if (_selectedIdx >= 0) _showEditSessionDialog(context, ref);
                  }),
                  const SizedBox(width: 6),
                  _ActionChip(label: 'Delete', icon: Icons.delete_outline_rounded, color: AppColors.red, onTap: () {
                    if (_selectedIdx >= 0) _deleteSession(context, ref);
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),
            scheduleAsync.when(
              data: (List<ScheduleSession> sessions) {
                var filtered = sessions;
                if (_selectedBranch != 'All Branches') {
                  filtered = sessions.where((s) => s.branch == _selectedBranch).toList();
                }
                final totalSessions = filtered.length;
                final uniqueCoaches = filtered.map((s) => s.coachName).toSet().length;
                final activeDays = filtered.map((s) => s.dayOfWeek).toSet().length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      _buildStatChip('Total Sessions', '$totalSessions', AppColors.accent, isDark),
                      const SizedBox(width: 10),
                      _buildStatChip('Coaches', '$uniqueCoaches', AppColors.blue, isDark),
                      const SizedBox(width: 10),
                      _buildStatChip('Active Days', '$activeDays', AppColors.purple, isDark),
                      const Spacer(),
                      Text('${filtered.length} sessions', style: GoogleFonts.inter(color: isDark ? AppColors.darkText3 : AppColors.lightText3, fontSize: 11)),
                    ]),
                    const SizedBox(height: 20),
                    const ExportBar(title: 'Schedule'),
                    const SizedBox(height: 12),
                    AppTable(
                      columns: [
                        const ('cn', 'Class', 140.0),
                        const ('ch', 'Coach', 120.0),
                        const ('br', 'Branch', 120.0),
                        const ('dy', 'Day', 60.0),
                        const ('tm', 'Time', 70.0),
                        const ('dr', 'Duration', 80.0),
                        const ('cp', 'Capacity', 80.0),
                        const ('en', 'Enrolled', 80.0),
                        const ('st', 'Status', 70.0),
                      ],
                      rows: filtered.map((s) => <String>[
                        s.className, s.coachName, s.branch, s.dayOfWeek,
                        s.startTime, '${s.durationMinutes}min',
                        '${s.capacity}', '${s.enrolled}', s.status,
                      ]).toList(),
                      onRowTap: (i) => setState(() => _selectedIdx = i),
                      selectedRow: _selectedIdx,
                    ),
                  ],
                );
              },
              loading: () => const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())),
              error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(40), child: Text('Error: $e'))),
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

  Widget _buildStatChip(String label, String value, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 0.5),
        boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
      ),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.inter(color: isDark ? AppColors.darkText3 : AppColors.lightText3, fontSize: 10, fontWeight: FontWeight.w600)),
        const SizedBox(width: 6),
        Text(value, style: GoogleFonts.inter(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  void _showAddSessionDialog(BuildContext context, WidgetRef ref) {
    final classCtrl = TextEditingController();
    final coachCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '06:00');
    final durationCtrl = TextEditingController(text: '60');
    final capacityCtrl = TextEditingController(text: '20');
    final enrolledCtrl = TextEditingController(text: '0');
    String day = 'Mon';
    String branch = branches.first;
    String status = 'active';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.add_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Text('New Session', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _field('Class Name', classCtrl),
                _field('Coach Name', coachCtrl),
                _dropdown('Day', _days, (v) => setDialogState(() => day = v ?? day)),
                _field('Start Time', timeCtrl),
                _field('Duration (min)', durationCtrl),
                _field('Capacity', capacityCtrl),
                _field('Enrolled', enrolledCtrl),
                _dropdown('Branch', branches, (v) => setDialogState(() => branch = v ?? branch)),
                _dropdown('Status', const ['active', 'cancelled', 'completed'], (v) => setDialogState(() => status = v ?? status)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (classCtrl.text.trim().isEmpty || coachCtrl.text.trim().isEmpty) return;
                await ref.read(supabaseServiceProvider).addScheduleSession({
                  'class_name': classCtrl.text.trim(),
                  'coach_name': coachCtrl.text.trim(),
                  'day_of_week': day,
                  'start_time': timeCtrl.text.trim(),
                  'duration_minutes': int.tryParse(durationCtrl.text) ?? 60,
                  'branch': branch,
                  'capacity': int.tryParse(capacityCtrl.text) ?? 20,
                  'enrolled': int.tryParse(enrolledCtrl.text) ?? 0,
                  'status': status,
                });
                refreshSchedule(ref);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('ADD SESSION'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditSessionDialog(BuildContext context, WidgetRef ref) {
    final sessions = ref.read(scheduleProvider).valueOrNull ?? [];
    if (_selectedIdx < 0 || _selectedIdx >= sessions.length) return;
    final session = sessions[_selectedIdx];
    final db = ref.read(supabaseServiceProvider);

    final classCtrl = TextEditingController(text: session.className);
    final coachCtrl = TextEditingController(text: session.coachName);
    final timeCtrl = TextEditingController(text: session.startTime);
    final durationCtrl = TextEditingController(text: '${session.durationMinutes}');
    final capacityCtrl = TextEditingController(text: '${session.capacity}');
    final enrolledCtrl = TextEditingController(text: '${session.enrolled}');
    String day = session.dayOfWeek;
    String branch = session.branch;
    String status = session.status;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Expanded(child: Text('Edit: ${session.className}', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16))),
          ]),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _field('Class Name', classCtrl),
                _field('Coach Name', coachCtrl),
                _dropdown('Day', _days, (v) => setDialogState(() => day = v ?? day)),
                _field('Start Time', timeCtrl),
                _field('Duration (min)', durationCtrl),
                _field('Capacity', capacityCtrl),
                _field('Enrolled', enrolledCtrl),
                _dropdown('Branch', branches, (v) => setDialogState(() => branch = v ?? branch)),
                _dropdown('Status', const ['active', 'cancelled', 'completed'], (v) => setDialogState(() => status = v ?? status)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                db.updateScheduleSession(session.id, {
                  'class_name': classCtrl.text.trim(),
                  'coach_name': coachCtrl.text.trim(),
                  'day_of_week': day,
                  'start_time': timeCtrl.text.trim(),
                  'duration_minutes': int.tryParse(durationCtrl.text) ?? 60,
                  'branch': branch,
                  'capacity': int.tryParse(capacityCtrl.text) ?? 20,
                  'enrolled': int.tryParse(enrolledCtrl.text) ?? 0,
                  'status': status,
                });
                refreshSchedule(ref);
                Navigator.pop(ctx);
              },
              child: const Text('SAVE CHANGES'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteSession(BuildContext context, WidgetRef ref) {
    final sessions = ref.read(scheduleProvider).valueOrNull ?? [];
    if (_selectedIdx < 0 || _selectedIdx >= sessions.length) return;
    final session = sessions[_selectedIdx];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Session?'),
        content: Text('Delete "${session.className}" on ${session.dayOfWeek} at ${session.startTime}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              ref.read(supabaseServiceProvider).deleteScheduleSession(session.id);
              refreshSchedule(ref);
              setState(() => _selectedIdx = -1);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('DELETE'),
          ),
        ],
      ),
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
