import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/models/models.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/section_header.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  String _selectedBranch = 'All Branches';

  @override
  Widget build(BuildContext context) {
    final plansAsync = ref.watch(subscriptionsProvider);
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;
    final gradients = [AppColors.accentGradient, AppColors.blueGradient, AppColors.purpleGradient, AppColors.warmGradient, AppColors.accentGradient, AppColors.blueGradient];
    final borderColors = [AppColors.accent, AppColors.blue, AppColors.purple, AppColors.warm, AppColors.accent2, AppColors.red];

    return Container(
      color: bgColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Subscriptions',
              icon: Icons.card_membership_rounded,
              trailing: Row(children: [
                _ActionChip(label: '+ Add Plan', icon: Icons.add_rounded, color: AppColors.accent, onTap: () => _showAddPlanDialog(context, ref)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: Text(currencyCode, style: GoogleFonts.inter(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
            const SizedBox(height: 24),
            plansAsync.when(
              data: (List<SubscriptionPlan> plans) {
                final monthly = plans.where((p) => p.type == 'monthly').length;
                final annual = plans.where((p) => p.type == 'annual').length;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: KpiCard(title: 'Plans', value: '${plans.length}', subtitle: 'all tiers', color: AppColors.accent, icon: Icons.diamond_rounded, gradient: AppColors.accentGradient)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Monthly', value: '$monthly', subtitle: 'recurring', color: AppColors.blue, icon: Icons.calendar_month_rounded, gradient: AppColors.blueGradient)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Annual', value: '$annual', subtitle: 'yearly', color: AppColors.purple, icon: Icons.celebration_rounded, gradient: AppColors.purpleGradient)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Pricing', value: currencyCode, subtitle: '$currencySymbol all amounts', color: AppColors.warm, icon: Icons.payments_rounded, gradient: AppColors.warmGradient)),
                      ],
                    ),
                    const SizedBox(height: 28),
                    SectionHeader(title: 'Subscription Plans', icon: Icons.layers_rounded),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 14, runSpacing: 14,
                      children: List.generate(plans.length, (i) {
                        final plan = plans[i];
                        final grad = gradients[i % gradients.length];
                        final bdrClr = borderColors[i % borderColors.length];
                        List<String> features = [];
                        try {
                          final parsed = jsonDecode(plan.features);
                          if (parsed is List) features = parsed.map((e) => e.toString()).toList();
                        } catch (_) {}
                        return GestureDetector(
                          onTap: () => _showEditPlanDialog(context, ref, plan),
                          child: Container(
                            width: 260,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: bdrClr.withValues(alpha: 0.4), width: 1.5),
                              boxShadow: [BoxShadow(color: bdrClr.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4))],
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(6)),
                                  child: Text(plan.type.toUpperCase(), style: GoogleFonts.inter(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                                ),
                                const Spacer(),
                                Icon(Icons.edit_rounded, size: 14, color: textColor3),
                              ]),
                              const SizedBox(height: 14),
                              Text(plan.name, style: GoogleFonts.inter(color: textColor, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                              const SizedBox(height: 10),
                              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Text('G\$${plan.price.toStringAsFixed(0)}', style: GoogleFonts.inter(color: textColor, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(plan.type == 'monthly' ? '/mo' : '/yr', style: GoogleFonts.inter(color: textColor3, fontSize: 12, fontWeight: FontWeight.w500)),
                                ),
                              ]),
                              if (features.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                ...features.map((f) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(children: [
                                    Icon(Icons.check_circle_rounded, size: 14, color: bdrClr),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(f, style: GoogleFonts.inter(color: textColor3, fontSize: 11))),
                                  ]),
                                )),
                              ],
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

  void _showAddPlanDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final durationCtrl = TextEditingController(text: '1');
    final featureCtrl = TextEditingController();
    String type = 'monthly';
    final features = <String>[];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.add_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Text('New Plan', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _field('Plan Name', nameCtrl),
                _dropdown('Type', const ['monthly', 'annual', 'quarterly'], (v) => setDialogState(() => type = v ?? type)),
                _field('Price (G\$)', priceCtrl),
                _field('Duration (months)', durationCtrl),
                const SizedBox(height: 10),
                if (features.isNotEmpty)
                  ...features.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(children: [
                      Icon(Icons.check_circle_rounded, size: 14, color: AppColors.accent),
                      const SizedBox(width: 6),
                      Expanded(child: Text(e.value, style: GoogleFonts.inter(fontSize: 12))),
                      GestureDetector(onTap: () => setDialogState(() => features.removeAt(e.key)), child: Icon(Icons.close_rounded, size: 14, color: AppColors.red)),
                    ]),
                  )),
                Row(children: [
                  Expanded(child: TextField(controller: featureCtrl, decoration: const InputDecoration(hintText: 'ADD FEATURE'), style: GoogleFonts.inter(fontSize: 12))),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      if (featureCtrl.text.trim().isNotEmpty) {
                        setDialogState(() { features.add(featureCtrl.text.trim()); featureCtrl.clear(); });
                      }
                    },
                    child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.add_rounded, color: Colors.white, size: 16)),
                  ),
                ]),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || priceCtrl.text.isEmpty) return;
                await ref.read(supabaseServiceProvider).add('subscriptions', {
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                  'name': nameCtrl.text.trim(), 'type': type,
                  'price': double.tryParse(priceCtrl.text) ?? 0,
                  'duration_months': int.tryParse(durationCtrl.text) ?? 1,
                  'features': jsonEncode(features),
                  'is_active': 1,
                  'created_at': DateTime.now().toIso8601String(),
                });
                refreshSubscriptions(ref);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('ADD PLAN'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditPlanDialog(BuildContext context, WidgetRef ref, SubscriptionPlan plan) {
    final nameCtrl = TextEditingController(text: plan.name);
    final priceCtrl = TextEditingController(text: plan.price.toStringAsFixed(0));
    final durationCtrl = TextEditingController(text: '${plan.durationMonths}');
    String type = plan.type;
    final features = <String>[];
    try {
      final parsed = jsonDecode(plan.features);
      if (parsed is List) features.addAll(parsed.map((e) => e.toString()));
    } catch (_) {}
    final featureCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Expanded(child: Text('Edit: ${plan.name}', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16))),
          ]),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _field('Plan Name', nameCtrl),
                _dropdown('Type', const ['monthly', 'annual', 'quarterly'], (v) => setDialogState(() => type = v ?? type)),
                _field('Price (G\$)', priceCtrl),
                _field('Duration (months)', durationCtrl),
                const SizedBox(height: 10),
                if (features.isNotEmpty)
                  ...features.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(children: [
                      Icon(Icons.check_circle_rounded, size: 14, color: AppColors.accent),
                      const SizedBox(width: 6),
                      Expanded(child: Text(e.value, style: GoogleFonts.inter(fontSize: 12))),
                      GestureDetector(onTap: () => setDialogState(() => features.removeAt(e.key)), child: Icon(Icons.close_rounded, size: 14, color: AppColors.red)),
                    ]),
                  )),
                Row(children: [
                  Expanded(child: TextField(controller: featureCtrl, decoration: const InputDecoration(hintText: 'ADD FEATURE'), style: GoogleFonts.inter(fontSize: 12))),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      if (featureCtrl.text.trim().isNotEmpty) {
                        setDialogState(() { features.add(featureCtrl.text.trim()); featureCtrl.clear(); });
                      }
                    },
                    child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.add_rounded, color: Colors.white, size: 16)),
                  ),
                ]),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                ref.read(supabaseServiceProvider).upd('subscriptions', {
                  'name': nameCtrl.text.trim(), 'type': type,
                  'price': double.tryParse(priceCtrl.text) ?? 0,
                  'duration_months': int.tryParse(durationCtrl.text) ?? 1,
                  'features': jsonEncode(features),
                }, plan.id);
                refreshSubscriptions(ref);
                Navigator.pop(ctx);
              },
              child: const Text('SAVE CHANGES'),
            ),
          ],
        ),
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
