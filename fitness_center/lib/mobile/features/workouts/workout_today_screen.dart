// ═══════════════════════════════════════════════════════════════
// Workout Today - quick access to current day's workout
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/mobile_theme.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';
import 'workout_day_detail_screen.dart';

class WorkoutTodayScreen extends ConsumerWidget {
  const WorkoutTodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const Scaffold(body: MobileLoading());
    final tpAsync = ref.watch(myTraineeProgramProvider(user.id));
    return Scaffold(
      appBar: MobileAppBar(title: 'تمرين اليوم', showGradient: true, onBack: () => Navigator.pop(context)),
      body: tpAsync.when(
        data: (tp) {
          if (tp == null) {
            return const MobileEmptyState(icon: Icons.fitness_center_outlined, title: 'لا يوجد برنامج نشط');
          }
          final daysAsync = ref.watch(workoutDaysProvider(tp.programId));
          return daysAsync.when(
            data: (days) {
              final idx = (tp.currentDay - 1).clamp(0, days.length - 1);
              if (days.isEmpty) {
                return const MobileEmptyState(icon: Icons.event_busy_rounded, title: 'لا توجد أيام محددة');
              }
              final day = days[idx];
              return WorkoutDayDetailScreen(dayId: day.id, dayName: day.dayName ?? 'يوم ${day.dayNumber}');
            },
            loading: () => const MobileLoading(),
            error: (e, _) => MobileErrorView(message: e.toString()),
          );
        },
        loading: () => const MobileLoading(),
        error: (e, _) => MobileErrorView(message: e.toString()),
      ),
    );
  }
}
