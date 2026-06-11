// ═══════════════════════════════════════════════════════════════
// Tips / Advice - list + detail
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';

class TipsListScreen extends ConsumerWidget {
  const TipsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trainerIdFilter = user.isTrainee ? null : user.id;
    final tipsAsync = ref.watch(tipsProvider(trainerIdFilter));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: const BoxDecoration(gradient: MobileColors.headerGradient),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('نصائح وإرشادات',
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('من مدربيك وناديك',
                            style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
                      ],
                    ),
                  ),
                  if (user.isTrainer)
                    ElevatedButton.icon(
                      onPressed: () => _showCreateTipSheet(context, ref, user.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: MobileColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('نصيحة'),
                    ),
                ],
              ),
            ),
          ),
          tipsAsync.when(
            data: (list) {
              if (list.isEmpty) {
                return const SliverToBoxAdapter(
                  child: MobileEmptyState(icon: Icons.lightbulb_outline_rounded, title: 'لا توجد نصائح بعد'),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _tipCard(context, ref, list[i], isDark, user.isTrainer),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: MobileLoading()),
            error: (e, _) => SliverToBoxAdapter(child: MobileErrorView(message: e.toString())),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _tipCard(BuildContext context, WidgetRef ref, Tip tip, bool isDark, bool canDelete) {
    final color = _categoryColor(tip.category);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _TipDetailScreen(tip: tip)),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? MobileColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_categoryIcon(tip.category), color: color, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tip.title,
                          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                      if (tip.category != null)
                        Text(_categoryLabel(tip.category!),
                            style: GoogleFonts.inter(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              tip.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: isDark ? MobileColors.darkText2 : MobileColors.lightText2,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _formatDate(tip.publishedAt ?? tip.createdAt),
              style: GoogleFonts.inter(
                fontSize: 11,
                color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateTipSheet(BuildContext context, WidgetRef ref, String trainerId) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    String category = 'general';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (ctx, setS) => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('نصيحة جديدة',
                    style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'العنوان'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'المحتوى'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'الفئة'),
                  items: const [
                    DropdownMenuItem(value: 'general', child: Text('عام')),
                    DropdownMenuItem(value: 'motivation', child: Text('تحفيز')),
                    DropdownMenuItem(value: 'nutrition', child: Text('تغذية')),
                    DropdownMenuItem(value: 'technique', child: Text('تقنية')),
                    DropdownMenuItem(value: 'recovery', child: Text('استشفاء')),
                  ],
                  onChanged: (v) => setS(() => category = v ?? 'general'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) return;
                      await ref.read(mobileServiceProvider).createTip({
                        'trainer_id': trainerId,
                        'title': titleCtrl.text.trim(),
                        'body': bodyCtrl.text.trim(),
                        'category': category,
                      });
                      ref.read(tipRefreshProvider.notifier).state++;
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('نشر النصيحة'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _categoryColor(String? c) {
    switch (c) {
      case 'motivation':
        return MobileColors.danger;
      case 'nutrition':
        return MobileColors.accent;
      case 'technique':
        return MobileColors.info;
      case 'recovery':
        return MobileColors.purple;
      default:
        return MobileColors.primary;
    }
  }

  IconData _categoryIcon(String? c) {
    switch (c) {
      case 'motivation':
        return Icons.local_fire_department_rounded;
      case 'nutrition':
        return Icons.restaurant_rounded;
      case 'technique':
        return Icons.psychology_rounded;
      case 'recovery':
        return Icons.spa_rounded;
      default:
        return Icons.lightbulb_rounded;
    }
  }

  String _categoryLabel(String c) {
    switch (c) {
      case 'motivation':
        return 'تحفيز';
      case 'nutrition':
        return 'تغذية';
      case 'technique':
        return 'تقنية';
      case 'recovery':
        return 'استشفاء';
      default:
        return 'عام';
    }
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _TipDetailScreen extends StatelessWidget {
  final Tip tip;
  const _TipDetailScreen({required this.tip});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: MobileAppBar(title: 'نصيحة', showGradient: true, onBack: () => Navigator.pop(context)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tip.title, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? MobileColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
              ),
              child: Text(
                tip.body,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  height: 1.8,
                  color: isDark ? MobileColors.darkText : MobileColors.lightText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
