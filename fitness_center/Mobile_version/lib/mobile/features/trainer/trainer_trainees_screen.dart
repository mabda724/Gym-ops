// ═══════════════════════════════════════════════════════════════
// Trainer: My Trainees Screen
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';
import 'trainee_profile_screen.dart';
import 'create_plan_screen.dart';

class TrainerTraineesScreen extends ConsumerWidget {
  const TrainerTraineesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final membersAsync = ref.watch(membersProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.myTrainees, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 22, fontWeight: FontWeight.w600)),
                  IconButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePlanScreen())),
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: MobileColors.primary, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.add_rounded, color: Color(0xFF051424), size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: membersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: MobileColors.primary)),
                error: (e, _) => Center(child: Text('Error: $e', style: GoogleFonts.inter(color: MobileColors.danger))),
                data: (members) {
                  if (members.isEmpty) return Center(child: Text(l10n.noData, style: GoogleFonts.inter(color: MobileColors.darkText3)));
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: members.length,
                    itemBuilder: (ctx, i) => _TraineeCard(
                      member: members[i],
                      l10n: l10n,
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => TraineeProfileScreen(member: members[i]),
                      )),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TraineeCard extends StatelessWidget {
  final MobileMember member;
  final AppLocalizations l10n;
  final VoidCallback onTap;
  const _TraineeCard({required this.member, required this.l10n, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: MobileColors.primary.withValues(alpha: 0.15),
              child: Text(
                '${member.firstName[0]}${member.lastName[0]}',
                style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.fullName, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w600)),
                  Text('${member.subscriptionPlan ?? ""} · ${member.trainingCategory ?? ""}',
                    style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: member.status == 'active' ? MobileColors.success.withValues(alpha: 0.15) : MobileColors.danger.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                member.status == 'active' ? l10n.active : l10n.expired,
                style: GoogleFonts.inter(
                  color: member.status == 'active' ? MobileColors.success : MobileColors.danger,
                  fontSize: 11, fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
