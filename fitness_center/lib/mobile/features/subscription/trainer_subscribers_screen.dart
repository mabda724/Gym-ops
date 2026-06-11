// ═══════════════════════════════════════════════════════════════
// Trainer Subscribers Screen
// Trainer views active subscribers / one-time help requests
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';

class TrainerSubscribersScreen extends ConsumerWidget {
  final String trainerId;
  const TrainerSubscribersScreen({super.key, required this.trainerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subsAsync = ref.watch(trainerSubscribersProvider(trainerId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: MobileAppBar(title: 'مشتركي', showGradient: true, onBack: () => Navigator.pop(context)),
      body: subsAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return const MobileEmptyState(icon: Icons.people_outline_rounded, title: 'لا يوجد مشتركون بعد');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.read(subscriptionRefreshProvider.notifier).state++,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _subCard(context, ref, list[i], isDark),
            ),
          );
        },
        loading: () => const MobileLoading(),
        error: (e, _) => MobileErrorView(message: e.toString()),
      ),
    );
  }

  Widget _subCard(BuildContext context, WidgetRef ref, TrainerSubscription s, bool isDark) {
    final active = s.isActive;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? MobileColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active
              ? MobileColors.success.withValues(alpha: 0.3)
              : (isDark ? MobileColors.darkBorder : MobileColors.lightBorder),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: active ? MobileColors.success.withValues(alpha: 0.15) : MobileColors.danger.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              active ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: active ? MobileColors.success : MobileColors.danger,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.planName ?? 'اشتراك', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  'ينتهي ${DateFormat('yyyy/MM/dd').format(s.expiresAt)} • ${s.daysRemaining} يوم متبقي',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
                  ),
                ),
                const SizedBox(height: 4),
                Text('${s.price.toStringAsFixed(0)} GYD • ${s.paymentMethod ?? 'cash'}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDark ? MobileColors.darkText2 : MobileColors.lightText2,
                    )),
              ],
            ),
          ),
          StatusBadge(
            label: s.status.name,
            color: active ? MobileColors.success : MobileColors.danger,
            icon: active ? Icons.check : Icons.close,
          ),
        ],
      ),
    );
  }
}
