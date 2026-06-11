// ═══════════════════════════════════════════════════════════════
// Workout Templates - list + create
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';
import 'workout_detail_screen.dart';

class WorkoutTemplatesScreen extends ConsumerWidget {
  const WorkoutTemplatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox.shrink();
    final programsAsync = ref.watch(workoutProgramsProvider(user.id));
    return Scaffold(
      appBar: MobileAppBar(title: 'قوالب البرامج', showGradient: true, onBack: () => Navigator.pop(context)),
      body: programsAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return MobileEmptyState(
              icon: Icons.fitness_center_outlined,
              title: 'لا توجد قوالب',
              subtitle: 'أنشئ برنامج تدريبي جديد',
              action: ElevatedButton.icon(
                onPressed: () => _showCreateDialog(context, ref, user.id),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إنشاء برنامج'),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.read(workoutRefreshProvider.notifier).state++,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final p = list[i];
                return _programTile(context, ref, p, user.id);
              },
            ),
          );
        },
        loading: () => const MobileLoading(),
        error: (e, _) => MobileErrorView(message: e.toString()),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(context, ref, user.id),
        backgroundColor: MobileColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('برنامج جديد'),
      ),
    );
  }

  Widget _programTile(BuildContext context, WidgetRef ref, WorkoutProgram p, String trainerId) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? MobileColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(gradient: MobileColors.primaryGradient, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('${p.durationWeeks} أسابيع • ${p.difficulty.name}',
                    style: GoogleFonts.inter(fontSize: 12, color: isDark ? MobileColors.darkText3 : MobileColors.lightText3)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.visibility_outlined, size: 20),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => WorkoutDetailScreen(programId: p.id)),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref, String trainerId) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final weeksCtrl = TextEditingController(text: '4');
    String category = 'strength';
    String difficulty = 'beginner';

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
                Text('إنشاء برنامج جديد',
                    style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'عنوان البرنامج', hintText: 'مثل: برنامج بناء العضلات'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'الوصف', hintText: 'وصف قصير للبرنامج...'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: weeksCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'عدد الأسابيع', suffixText: 'أسبوع'),
                ),
                const SizedBox(height: 12),
                _dropDown<String>(
                  label: 'الفئة',
                  value: category,
                  items: const [
                    DropdownMenuItem(value: 'strength', child: Text('قوة')),
                    DropdownMenuItem(value: 'cardio', child: Text('كارديو')),
                    DropdownMenuItem(value: 'flexibility', child: Text('مرونة')),
                    DropdownMenuItem(value: 'mixed', child: Text('مختلط')),
                  ],
                  onChanged: (v) => setS(() => category = v ?? 'strength'),
                ),
                const SizedBox(height: 12),
                _dropDown<String>(
                  label: 'مستوى الصعوبة',
                  value: difficulty,
                  items: const [
                    DropdownMenuItem(value: 'beginner', child: Text('مبتدئ')),
                    DropdownMenuItem(value: 'intermediate', child: Text('متوسط')),
                    DropdownMenuItem(value: 'advanced', child: Text('متقدم')),
                  ],
                  onChanged: (v) => setS(() => difficulty = v ?? 'beginner'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (titleCtrl.text.trim().isEmpty) return;
                      await ref.read(mobileServiceProvider).createWorkoutProgram({
                        'trainer_id': trainerId,
                        'title': titleCtrl.text.trim(),
                        'description': descCtrl.text.trim(),
                        'duration_weeks': int.tryParse(weeksCtrl.text) ?? 4,
                        'category': category,
                        'difficulty': difficulty,
                      });
                      ref.read(workoutRefreshProvider.notifier).state++;
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('إنشاء'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dropDown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: items,
      onChanged: onChanged,
    );
  }
}
