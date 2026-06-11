// ═══════════════════════════════════════════════════════════════
// Workout Detail Screen
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';
import 'workout_day_detail_screen.dart';

class WorkoutDetailScreen extends ConsumerWidget {
  final String programId;
  const WorkoutDetailScreen({super.key, required this.programId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programAsync = ref.watch(workoutProgramProvider(programId));
    final daysAsync = ref.watch(workoutDaysProvider(programId));

    return Scaffold(
      body: programAsync.when(
        data: (program) {
          if (program == null) {
            return const MobileErrorView(message: 'البرنامج غير موجود');
          }
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 200,
                backgroundColor: MobileColors.primary,
                iconTheme: const IconThemeData(color: Colors.white),
                title: Text(program.title,
                    style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(gradient: MobileColors.headerGradient),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 70, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(program.title,
                              style: GoogleFonts.inter(
                                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _headerTag(program.difficulty.name, Colors.white.withValues(alpha: 0.25)),
                              const SizedBox(width: 6),
                              _headerTag('${program.durationWeeks} أسابيع', Colors.white.withValues(alpha: 0.25)),
                              if (program.category != null) ...[
                                const SizedBox(width: 6),
                                _headerTag(program.category!, Colors.white.withValues(alpha: 0.25)),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (program.description != null && program.description!.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? MobileColors.darkSurface
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? MobileColors.darkBorder
                                : MobileColors.lightBorder),
                      ),
                      child: Text(
                        program.description!,
                        style: GoogleFonts.inter(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? MobileColors.darkText2
                              : MobileColors.lightText2,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text('أيام التمرين', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
              daysAsync.when(
                data: (days) {
                  if (days.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: MobileEmptyState(icon: Icons.event_busy_rounded, title: 'لا توجد أيام محددة'),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList.separated(
                      itemCount: days.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => _dayCard(context, days[i]),
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(child: MobileLoading()),
                error: (e, _) => SliverToBoxAdapter(child: MobileErrorView(message: e.toString())),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
        loading: () => const MobileLoading(),
        error: (e, _) => MobileErrorView(message: e.toString()),
      ),
    );
  }

  Widget _dayCard(BuildContext context, WorkoutDay day) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => WorkoutDayDetailScreen(dayId: day.id, dayName: day.dayName ?? 'يوم ${day.dayNumber}')),
      ),
      child: Container(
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
              decoration: BoxDecoration(
                color: MobileColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  '${day.dayNumber}',
                  style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day.dayName ?? 'يوم ${day.dayNumber}',
                      style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (day.muscleGroup != null) ...[
                        Icon(Icons.fitness_center_rounded, size: 12, color: MobileColors.primary),
                        const SizedBox(width: 4),
                        Text(day.muscleGroup!, style: GoogleFonts.inter(fontSize: 12, color: MobileColors.primary)),
                        const SizedBox(width: 12),
                      ],
                      Icon(Icons.timer_outlined, size: 12, color: isDark ? MobileColors.darkText3 : MobileColors.lightText3),
                      const SizedBox(width: 4),
                      Text('${day.estimatedMinutes} د',
                          style: GoogleFonts.inter(fontSize: 12, color: isDark ? MobileColors.darkText3 : MobileColors.lightText3)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _headerTag(String label, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}
