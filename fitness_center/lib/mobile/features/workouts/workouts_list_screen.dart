// ═══════════════════════════════════════════════════════════════
// Workouts List Screen (trainee + trainer)
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';
import 'workout_detail_screen.dart';
import 'workout_templates_screen.dart';
import '../subscription/subscription_screen.dart';

class WorkoutsListScreen extends ConsumerWidget {
  const WorkoutsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (user == null) {
      return const Scaffold(body: MobileLoading());
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                decoration: const BoxDecoration(gradient: MobileColors.headerGradient),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('برامج التمارين',
                                  style: GoogleFonts.inter(
                                      color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text('اختر برنامجك اليومي وتابع تقدمك',
                                  style: GoogleFonts.inter(
                                      color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
                            ],
                          ),
                        ),
                        if (user.isTrainer)
                          GestureDetector(
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const WorkoutTemplatesScreen())),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.list_alt_rounded, color: MobileColors.primary, size: 16),
                                  const SizedBox(width: 4),
                                  Text('قوالب', style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Active assigned program
            if (user.isTrainee) _traineeActiveProgram(ref, user.id),

            // Program list
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Row(
                  children: [
                    Text('البرامج المتاحة',
                        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),

            // For trainees: programs from their trainer
            if (user.isTrainee)
              _traineePrograms(context, ref, user.id)
            else
              _trainerPrograms(context, ref, user.id),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      floatingActionButton: user.isTrainer
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WorkoutTemplatesScreen(),
                  ),
                ).then((_) => ref.read(workoutRefreshProvider.notifier).state++);
              },
              backgroundColor: MobileColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('برنامج جديد'),
            )
          : null,
    );
  }

  Widget _traineeActiveProgram(WidgetRef ref, String userId) {
    final tpAsync = ref.watch(myTraineeProgramProvider(userId));
    return tpAsync.when(
      data: (tp) {
        if (tp == null) {
          return SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MobileColors.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: MobileColors.info.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: MobileColors.info,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('لا يوجد برنامج نشط',
                            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('اطلب من مدربك برنامج تدريبي',
                            style: GoogleFonts.inter(fontSize: 12, color: MobileColors.info)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final programAsync = ref.watch(workoutProgramProvider(tp.programId));
        return programAsync.when(
          data: (prog) {
            if (prog == null) return const SliverToBoxAdapter(child: SizedBox.shrink());
            return SliverToBoxAdapter(
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context0(ref),
                  MaterialPageRoute(builder: (_) => WorkoutDetailScreen(programId: prog.id)),
                ),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.white, size: 18),
                          const SizedBox(width: 6),
                          Text('برنامجك الحالي',
                              style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.9), fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(prog.title,
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('اليوم ${tp.currentDay} • ${prog.durationWeeks} أسابيع',
                          style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.9), fontSize: 13)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.play_arrow_rounded, color: MobileColors.primary, size: 16),
                            const SizedBox(width: 4),
                            Text('ابدأ تمرين اليوم',
                                style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          loading: () => const SliverToBoxAdapter(child: MobileLoading()),
          error: (e, _) => SliverToBoxAdapter(child: MobileErrorView(message: e.toString())),
        );
      },
      loading: () => const SliverToBoxAdapter(child: MobileLoading()),
      error: (e, _) => SliverToBoxAdapter(child: MobileErrorView(message: e.toString())),
    );
  }

  BuildContext context0(WidgetRef ref) {
    // Hack: get the first context from the provider scope
    return ref.context;
  }

  Widget _traineePrograms(BuildContext context, WidgetRef ref, String userId) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subAsync = ref.watch(myActiveSubscriptionProvider(userId));
    return subAsync.when(
      data: (sub) {
        if (sub == null) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: MobileEmptyState(
                icon: Icons.lock_outline_rounded,
                title: 'اشترك مع مدرب أولاً',
                subtitle: 'تحتاج اشتراك نشط للوصول إلى البرامج التدريبية',
                action: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SubscriptionScreen(userId: userId)),
                  ),
                  child: const Text('تصفح المدربين'),
                ),
              ),
            ),
          );
        }
        final programsAsync = ref.watch(workoutProgramsProvider(sub.trainerId));
        return programsAsync.when(
          data: (list) {
            if (list.isEmpty) {
              return const SliverToBoxAdapter(
                child: MobileEmptyState(icon: Icons.fitness_center_outlined, title: 'لا توجد برامج بعد'),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _programCard(context, list[i], isDark),
              ),
            );
          },
          loading: () => const SliverToBoxAdapter(child: MobileLoading()),
          error: (e, _) => SliverToBoxAdapter(child: MobileErrorView(message: e.toString())),
        );
      },
      loading: () => const SliverToBoxAdapter(child: MobileLoading()),
      error: (e, _) => SliverToBoxAdapter(child: MobileErrorView(message: e.toString())),
    );
  }

  Widget _trainerPrograms(BuildContext context, WidgetRef ref, String userId) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final programsAsync = ref.watch(workoutProgramsProvider(userId));
    return programsAsync.when(
      data: (list) {
        if (list.isEmpty) {
          return SliverToBoxAdapter(
            child: MobileEmptyState(
              icon: Icons.fitness_center_outlined,
              title: 'لا توجد برامج بعد',
              subtitle: 'أنشئ برنامج تدريبي لمتدربيك',
              action: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WorkoutTemplatesScreen()),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('إنشاء برنامج'),
              ),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _programCard(context, list[i], isDark),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: MobileLoading()),
      error: (e, _) => SliverToBoxAdapter(child: MobileErrorView(message: e.toString())),
    );
  }

  Widget _programCard(BuildContext context, WorkoutProgram p, bool isDark) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => WorkoutDetailScreen(programId: p.id)),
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
              width: 56, height: 56,
              decoration: BoxDecoration(
                gradient: MobileColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _miniTag(p.difficulty.name, _diffColor(p.difficulty)),
                      const SizedBox(width: 6),
                      _miniTag('${p.durationWeeks} أسابيع', MobileColors.info),
                      const SizedBox(width: 6),
                      if (p.category != null) _miniTag(p.category!, MobileColors.purple),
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

  Widget _miniTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: GoogleFonts.inter(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }

  Color _diffColor(WorkoutDifficulty d) {
    switch (d) {
      case WorkoutDifficulty.beginner:
        return MobileColors.success;
      case WorkoutDifficulty.intermediate:
        return MobileColors.accent;
      case WorkoutDifficulty.advanced:
        return MobileColors.danger;
    }
  }
}
