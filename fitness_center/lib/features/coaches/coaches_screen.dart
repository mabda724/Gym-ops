import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/models/coach.dart';
import '../../core/services/export_service.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/export_bar.dart';
import '../../core/widgets/section_header.dart';

class CoachesScreen extends ConsumerStatefulWidget {
  const CoachesScreen({super.key});

  @override
  ConsumerState<CoachesScreen> createState() => _CoachesScreenState();
}

class _CoachesScreenState extends ConsumerState<CoachesScreen> {
  String _selectedBranch = 'All Branches';

  @override
  Widget build(BuildContext context) {
    final coachesAsync = ref.watch(coachesProvider);
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;
    final colors = [AppColors.accent, AppColors.blue, AppColors.purple, AppColors.warm, AppColors.accent2, AppColors.red];

    return Container(
      color: bgColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Coaches',
              icon: Icons.fitness_center_rounded,
              trailing: Row(children: [
                _buildBranchFilter(isDark),
                const SizedBox(width: 8),
                _ActionChip(label: '+ Add Coach', icon: Icons.add_rounded, color: AppColors.accent, onTap: () => _showAddCoachDialog(context, ref)),
              ]),
            ),
            const SizedBox(height: 24),
            coachesAsync.when(
              data: (List<Coach> coaches) {
                var filtered = coaches;
                if (_selectedBranch != 'All Branches') {
                  filtered = coaches.where((c) => c.branch == _selectedBranch).toList();
                }
                final avgRating = filtered.isEmpty ? 0.0 : filtered.fold<double>(0, (s, c) => s + c.rating) / filtered.length;
                final totalClients = filtered.fold<int>(0, (s, c) => s + c.clientCount);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: KpiCard(title: 'Coaches', value: '${filtered.length}', subtitle: 'all branches', color: AppColors.accent, icon: Icons.groups_rounded, gradient: AppColors.accentGradient)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Avg Rating', value: '${avgRating.toStringAsFixed(1)}/5', subtitle: 'performance', color: AppColors.blue, icon: Icons.star_rounded, gradient: AppColors.blueGradient)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Clients', value: '$totalClients', subtitle: 'total', color: AppColors.purple, icon: Icons.people_rounded, gradient: AppColors.purpleGradient)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Avg Certs', value: '${filtered.isEmpty ? 0 : filtered.fold<int>(0, (s, c) { try { final p = jsonDecode(c.certifications); return s + (p is List ? p.length : 0); } catch (_) { return s; } })}', subtitle: 'per coach', color: AppColors.warm, icon: Icons.verified_rounded, gradient: AppColors.warmGradient)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(children: [
                      ExportBar(
                        title: 'Coaches',
                        onExcel: () {
                          final headers = ['Name', 'Specialization', 'Branch', 'Rating', 'Clients', 'Email'];
                          final rows = filtered.map((c) => [c.fullName, c.specialization, c.branch, c.rating.toStringAsFixed(1), '${c.clientCount}', c.email]).toList();
                          ExportService().exportHtml('Coaches Report', headers, rows);
                        },
                        onPdf: () {
                          final headers = ['Name', 'Specialization', 'Branch', 'Rating', 'Clients', 'Email'];
                          final rows = filtered.map((c) => [c.fullName, c.specialization, c.branch, c.rating.toStringAsFixed(1), '${c.clientCount}', c.email]).toList();
                          ExportService().exportCsv('Coaches Report', headers, rows);
                        },
                        onHtml: () {
                          final headers = ['Name', 'Specialization', 'Branch', 'Rating', 'Clients', 'Email'];
                          final rows = filtered.map((c) => [c.fullName, c.specialization, c.branch, c.rating.toStringAsFixed(1), '${c.clientCount}', c.email]).toList();
                          ExportService().exportCsv('Coaches Export', headers, rows);
                        },
                      ),
                      const Spacer(),
                      Text('${filtered.length} coaches', style: GoogleFonts.inter(color: textColor3, fontSize: 11)),
                    ]),
                    const SizedBox(height: 16),
                    SectionHeader(title: 'Coach Directory', icon: Icons.badge_rounded),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 14, runSpacing: 14,
                      children: List.generate(filtered.length, (i) {
                        final coach = filtered[i];
                        final clr = colors[i % colors.length];
                        return GestureDetector(
                          onTap: () => _showEditCoachDialog(context, ref, coach),
                          child: Container(
                            width: 240,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: clr.withValues(alpha: 0.3), width: 1),
                              boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
                            ),
                            child: Column(children: [
                              Container(
                                width: 52, height: 52,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [clr, clr.withValues(alpha: 0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [BoxShadow(color: clr.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4))],
                                ),
                                child: Center(child: Text(coach.initials, style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800))),
                              ),
                              const SizedBox(height: 14),
                              Text('${coach.firstName} ${coach.lastName}', style: GoogleFonts.inter(color: textColor, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: -0.2), textAlign: TextAlign.center),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: clr.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                                child: Text(coach.specialization, style: GoogleFonts.inter(color: clr, fontSize: 10, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(height: 4),
                              Text(coach.branch, style: GoogleFonts.inter(color: textColor3, fontSize: 9, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 12),
                              _buildCerts(coach, isDark, textColor3),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _stat('${coach.rating.toStringAsFixed(1)}', 'Rating', AppColors.accent, textColor3),
                                    Container(width: 1, height: 28, color: borderColor),
                                    _stat('${coach.clientCount}', 'Clients', AppColors.blue, textColor3),
                                  ],
                                ),
                              ),
                            ]),
                          ),
                        );
                      }),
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

  Widget _buildCerts(Coach coach, bool isDark, Color textColor3) {
    List<String> certs = [];
    try {
      final parsed = jsonDecode(coach.certifications);
      if (parsed is List) certs = parsed.map((e) => e.toString()).toList();
    } catch (_) {}
    if (certs.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 4, runSpacing: 4,
      children: certs.take(3).map((c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: isDark ? AppColors.darkSurface3 : AppColors.lightSurface3, borderRadius: BorderRadius.circular(4)),
        child: Text(c, style: GoogleFonts.inter(color: textColor3, fontSize: 9, fontWeight: FontWeight.w500)),
      )).toList(),
    );
  }

  Widget _stat(String value, String label, Color color, Color textColor3) {
    return Column(children: [
      Text(value, style: GoogleFonts.inter(color: color, fontSize: 15, fontWeight: FontWeight.w800)),
      const SizedBox(height: 2),
      Text(label, style: GoogleFonts.inter(color: textColor3, fontSize: 9, fontWeight: FontWeight.w500)),
    ]);
  }

  void _showAddCoachDialog(BuildContext context, WidgetRef ref) {
    final fnCtrl = TextEditingController();
    final lnCtrl = TextEditingController();
    final specCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    String branch = branches.first;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 16)),
          const SizedBox(width: 10),
          Text('New Coach', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
        ]),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _field('First Name', fnCtrl), _field('Last Name', lnCtrl),
              _field('Specialization', specCtrl), _field('Email', emailCtrl),
              _dropdown('Branch', branches, (v) => branch = v ?? branch),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (fnCtrl.text.trim().isEmpty || lnCtrl.text.trim().isEmpty) return;
              await ref.read(supabaseServiceProvider).addCoach({
                'first_name': fnCtrl.text.trim(), 'last_name': lnCtrl.text.trim(),
                'specialization': specCtrl.text.trim(), 'email': emailCtrl.text.trim(),
                'branch': branch, 'certifications': '[]',
              });
              refreshCoaches(ref);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('ADD COACH'),
          ),
        ],
      ),
    );
  }

  void _showEditCoachDialog(BuildContext context, WidgetRef ref, Coach coach) {
    final fnCtrl = TextEditingController(text: coach.firstName);
    final lnCtrl = TextEditingController(text: coach.lastName);
    final specCtrl = TextEditingController(text: coach.specialization);
    final emailCtrl = TextEditingController(text: coach.email);
    String branch = coach.branch;
    double rating = coach.rating;

    List<String> certs = [];
    try {
      final parsed = jsonDecode(coach.certifications);
      if (parsed is List) certs = parsed.map((e) => e.toString()).toList();
    } catch (_) {}

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Expanded(child: Text('Edit: ${coach.firstName} ${coach.lastName}', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16))),
          ]),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _field('First Name', fnCtrl), _field('Last Name', lnCtrl),
                _field('Specialization', specCtrl), _field('Email', emailCtrl),
                _dropdown('Branch', branches, (v) => setDialogState(() => branch = v ?? branch)),
                const SizedBox(height: 10),
                Row(children: [
                  Text('Rating:', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Expanded(child: Slider(value: rating, min: 0, max: 5, divisions: 10, onChanged: (v) => setDialogState(() => rating = v), activeColor: AppColors.accent)),
                  Text('${rating.toStringAsFixed(1)}', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accent)),
                ]),
                const SizedBox(height: 10),
                _buildCertManager(certs, setDialogState),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                ref.read(supabaseServiceProvider).updateCoach(coach.id, {
                  'first_name': fnCtrl.text.trim(), 'last_name': lnCtrl.text.trim(),
                  'specialization': specCtrl.text.trim(), 'email': emailCtrl.text.trim(),
                  'branch': branch, 'rating': rating, 'certifications': jsonEncode(certs),
                });
                refreshCoaches(ref);
                Navigator.pop(ctx);
              },
              child: const Text('SAVE CHANGES'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCertManager(List<String> certs, StateSetter setDialogState) {
    final newCertCtrl = TextEditingController();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkSurface2 : AppColors.lightSurface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('CERTIFICATIONS', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5,
          color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkText3 : AppColors.lightText3)),
        const SizedBox(height: 8),
        if (certs.isNotEmpty)
          ...certs.asMap().entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              Icon(Icons.verified_rounded, size: 14, color: AppColors.accent),
              const SizedBox(width: 6),
              Expanded(child: Text(e.value, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500))),
              GestureDetector(onTap: () => setDialogState(() => certs.removeAt(e.key)), child: Icon(Icons.close_rounded, size: 14, color: AppColors.red)),
            ]),
          )),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: TextField(controller: newCertCtrl, decoration: InputDecoration(hintText: 'e.g. NSCA-CSCS', hintStyle: GoogleFonts.inter(fontSize: 11), contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)), style: GoogleFonts.inter(fontSize: 12))),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () {
              if (newCertCtrl.text.trim().isNotEmpty) { setDialogState(() => certs.add(newCertCtrl.text.trim())); newCertCtrl.clear(); }
            },
            child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.add_rounded, color: Colors.white, size: 16)),
          ),
        ]),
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
