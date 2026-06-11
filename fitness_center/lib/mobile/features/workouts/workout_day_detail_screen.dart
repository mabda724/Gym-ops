// ═══════════════════════════════════════════════════════════════
// Workout Day Detail - exercises + tracking
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';

class WorkoutDayDetailScreen extends ConsumerStatefulWidget {
  final String dayId;
  final String dayName;
  const WorkoutDayDetailScreen({super.key, required this.dayId, required this.dayName});

  @override
  ConsumerState<WorkoutDayDetailScreen> createState() => _WorkoutDayDetailScreenState();
}

class _WorkoutDayDetailScreenState extends ConsumerState<WorkoutDayDetailScreen> {
  final Set<String> _completed = {};

  @override
  Widget build(BuildContext context) {
    final exercisesAsync = ref.watch(workoutExercisesProvider(widget.dayId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: MobileAppBar(title: widget.dayName, showGradient: true),
      body: exercisesAsync.when(
        data: (exercises) {
          if (exercises.isEmpty) {
            return const MobileEmptyState(icon: Icons.fitness_center_outlined, title: 'لا توجد تمارين');
          }
          return Column(
            children: [
              // Progress bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                color: isDark ? MobileColors.darkSurface : Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: exercises.isEmpty ? 0 : _completed.length / exercises.length,
                          backgroundColor: isDark ? MobileColors.darkSurface2 : MobileColors.lightSurface2,
                          color: MobileColors.primary,
                          minHeight: 8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_completed.length}/${exercises.length}',
                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: exercises.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _exerciseCard(context, exercises[i], isDark),
                ),
              ),
              if (_completed.isNotEmpty)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _logWorkout,
                        icon: const Icon(Icons.check_rounded, size: 20),
                        label: const Text('إنهاء التمرين وحفظ'),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const MobileLoading(),
        error: (e, _) => MobileErrorView(message: e.toString()),
      ),
    );
  }

  Widget _exerciseCard(BuildContext context, WorkoutExercise ex, bool isDark) {
    final done = _completed.contains(ex.id);
    return GestureDetector(
      onTap: () => setState(() {
        if (done) {
          _completed.remove(ex.id);
        } else {
          _completed.add(ex.id);
        }
      }),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? MobileColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: done ? MobileColors.primary : (isDark ? MobileColors.darkBorder : MobileColors.lightBorder),
            width: done ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: done ? MobileColors.primary : Colors.transparent,
                border: Border.all(color: done ? MobileColors.primary : (isDark ? MobileColors.darkBorder : MobileColors.lightBorder), width: 2),
                shape: BoxShape.circle,
              ),
              child: done
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ex.name,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _infoChip('${ex.sets} مجموعات', MobileColors.primary),
                      const SizedBox(width: 6),
                      if (ex.reps != null) _infoChip(ex.reps!, MobileColors.info),
                      if (ex.weightKg != null) ...[
                        const SizedBox(width: 6),
                        _infoChip('${ex.weightKg!.toStringAsFixed(1)} كجم', MobileColors.purple),
                      ],
                    ],
                  ),
                  if (ex.description != null && ex.description!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(ex.description!,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
                          height: 1.5,
                        )),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: GoogleFonts.inter(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Future<void> _logWorkout() async {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return;
    final exercises = await ref.read(mobileServiceProvider).listExercises(widget.dayId);
    int totalSets = 0;
    for (final ex in exercises) {
      if (_completed.contains(ex.id)) totalSets += ex.sets;
    }
    final totalMinutes = int.tryParse(await _askDuration() ?? '');
    final calories = totalMinutes != null ? (totalMinutes * 8) : null;

    await ref.read(mobileServiceProvider).logWorkout({
      'trainee_id': user.id,
      'day_id': widget.dayId,
      'sets_completed': totalSets,
      'duration_minutes': totalMinutes,
      'calories_burned': calories,
      'difficulty_rating': 3,
    });
    ref.read(workoutRefreshProvider.notifier).state++;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ التمرين ✓')),
      );
      Navigator.of(context).pop();
    }
  }

  Future<String?> _askDuration() async {
    final ctrl = TextEditingController(text: '45');
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مدة التمرين'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'بالدقائق', suffixText: 'د'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('حفظ')),
        ],
      ),
    );
  }
}
