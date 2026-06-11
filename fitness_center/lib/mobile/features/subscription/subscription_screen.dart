// ═══════════════════════════════════════════════════════════════
// Subscription Screen (Trainee)
// - Browse trainers
// - See plans
// - Manage current subscription
// - One-time coach help request entry
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';
import 'request_coach_screen.dart';
import 'trainer_subscribers_screen.dart';
import 'help_requests_screen.dart';

class SubscriptionScreen extends ConsumerWidget {
  final String userId;
  const SubscriptionScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: const BoxDecoration(gradient: MobileColors.headerGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('اشتراكاتي',
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(user.isTrainee ? 'إدارة اشتراكك مع المدرب وطلب المساعدة' : 'إدارة اشتراكات المتدربين',
                      style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
                ],
              ),
            ),
          ),

          // My active subscription
          SliverToBoxAdapter(child: _myActiveSubscription(context, ref, user)),

          // Tabs
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? MobileColors.darkSurface2 : MobileColors.lightSurface2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _tabChip(
                      context, ref, 'المدربون',
                      Icons.school_rounded,
                      !user.isTrainer,
                      onTapTrainers(),
                    ),
                  ),
                  Expanded(
                    child: _tabChip(
                      context, ref,
                      user.isTrainer ? 'المشتركون' : 'طلباتي',
                      user.isTrainer ? Icons.people_rounded : Icons.support_agent_rounded,
                      true,
                      user.isTrainer
                          ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => TrainerSubscribersScreen(trainerId: userId)))
                          : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpRequestsScreen())),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          if (user.isTrainee) _trainerDirectory(context, ref, isDark),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _myActiveSubscription(BuildContext context, WidgetRef ref, user) {
    if (user.isTrainer) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MobileColors.purple.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: MobileColors.purple.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: MobileColors.purple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.school_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('أنت مدرب',
                          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('استقبل طلبات الاشتراك من المتدربين',
                          style: GoogleFonts.inter(fontSize: 12, color: MobileColors.purple)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final subAsync = ref.watch(myActiveSubscriptionProvider(user.id));
    return subAsync.when(
      data: (sub) {
        if (sub == null) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MobileColors.info.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MobileColors.info.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: MobileColors.info,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.card_membership_rounded, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('لا يوجد اشتراك نشط',
                                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text('اشترك مع مدرب لمتابعة تمارينك',
                                  style: GoogleFonts.inter(fontSize: 12, color: MobileColors.info)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showRequestCoachHelp(context),
                        icon: const Icon(Icons.support_agent_rounded, size: 18),
                        label: const Text('طلب مدرب ليوم واحد'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Container(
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
                      const Icon(Icons.verified_rounded, color: Colors.white, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(sub.planName ?? 'اشتراك نشط',
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _info('سعر', '${sub.price.toStringAsFixed(0)} GYD', Colors.white),
                      _info('متبقي', '${sub.daysRemaining} يوم', Colors.white),
                      _info('حالة', sub.status.name, Colors.white),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _showRequestCoachHelp(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    icon: const Icon(Icons.support_agent_rounded, size: 18),
                    label: const Text('طلب مساعدة إضافية ليوم واحد'),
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
  }

  Widget _info(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: GoogleFonts.inter(color: color, fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.inter(color: color.withValues(alpha: 0.85), fontSize: 10)),
        ],
      ),
    );
  }

  Widget _tabChip(BuildContext context, WidgetRef ref, String label, IconData icon, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? MobileColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: active ? Colors.white : MobileColors.primary),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.inter(
                  color: active ? Colors.white : MobileColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
      ),
    );
  }

  VoidCallback onTapTrainers() => () {};

  Widget _trainerDirectory(BuildContext context, WidgetRef ref, bool isDark) {
    final trainersAsync = ref.watch(trainerDirectoryProvider);
    return trainersAsync.when(
      data: (trainers) {
        if (trainers.isEmpty) {
          return const SliverToBoxAdapter(
            child: MobileEmptyState(icon: Icons.school_outlined, title: 'لا يوجد مدربون متاحون حالياً'),
          );
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('المدربون المتاحون',
                    style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ...trainers.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _trainerCard(context, ref, t, isDark),
                    )),
              ],
            ),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: MobileLoading()),
      error: (e, _) => SliverToBoxAdapter(child: MobileErrorView(message: e.toString())),
    );
  }

  Widget _trainerCard(BuildContext context, WidgetRef ref, TrainerProfile t, bool isDark) {
    return GestureDetector(
      onTap: () => _showTrainerPlans(context, ref, t),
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
              decoration: BoxDecoration(gradient: MobileColors.primaryGradient, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.school_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.specialization ?? 'مدرب',
                      style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 14, color: MobileColors.accent),
                      const SizedBox(width: 2),
                      Text('${t.rating}',
                          style: GoogleFonts.inter(fontSize: 12, color: isDark ? MobileColors.darkText2 : MobileColors.lightText2)),
                      const SizedBox(width: 12),
                      Icon(Icons.people_rounded, size: 14, color: isDark ? MobileColors.darkText3 : MobileColors.lightText3),
                      const SizedBox(width: 2),
                      Text('${t.activeClients} عميل',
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

  void _showTrainerPlans(BuildContext context, WidgetRef ref, TrainerProfile t) {
    final plansAsync = ref.read(trainerPlansProvider(t.userId).future);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('خطط ${t.specialization ?? "المدرب"}',
                  style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('اختر خطة الاشتراك المناسبة',
                  style: GoogleFonts.inter(fontSize: 13, color: MobileColors.primary)),
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<TrainerPlan>>(
                  future: plansAsync,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const MobileLoading();
                    }
                    final plans = snap.data ?? [];
                    if (plans.isEmpty) {
                      return const MobileEmptyState(icon: Icons.card_membership_outlined, title: 'لا توجد خطط');
                    }
                    return ListView.separated(
                      controller: controller,
                      itemCount: plans.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => _planCard(context, ref, plans[i], t),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _planCard(BuildContext context, WidgetRef ref, TrainerPlan p, TrainerProfile t) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? MobileColors.darkSurface2 : MobileColors.lightSurface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(p.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              Text('${p.price.toStringAsFixed(0)} GYD',
                  style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 16, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 4),
          Text('${p.durationDays} يوم • ${p.sessionsPerWeek} جلسات/أسبوع',
              style: GoogleFonts.inter(fontSize: 12, color: isDark ? MobileColors.darkText3 : MobileColors.lightText3)),
          if (p.description != null && p.description!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(p.description!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: isDark ? MobileColors.darkText2 : MobileColors.lightText2,
                  height: 1.5,
                )),
          ],
          if (p.features.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...p.features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 14, color: MobileColors.success),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(f,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: isDark ? MobileColors.darkText2 : MobileColors.lightText2,
                            )),
                      ),
                    ],
                  ),
                )),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _subscribe(context, ref, p, t),
              child: const Text('اشترك الآن'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _subscribe(BuildContext context, WidgetRef ref, TrainerPlan p, TrainerProfile t) async {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return;
    final start = DateTime.now();
    await ref.read(mobileServiceProvider).createSubscription({
      'trainee_id': user.id,
      'trainer_id': t.userId,
      'plan_id': p.id,
      'plan_name': p.name,
      'started_at': start.toIso8601String(),
      'expires_at': start.add(Duration(days: p.durationDays)).toIso8601String(),
      'price': p.price,
      'status': 'active',
    });
    ref.read(subscriptionRefreshProvider.notifier).state++;
    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم الاشتراك بنجاح ✓')),
      );
    }
  }

  void _showRequestCoachHelp(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RequestCoachScreen()),
    );
  }
}
