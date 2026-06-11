// ═══════════════════════════════════════════════════════════════
// Trainer: Trainee Profile Detail
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';
import 'create_plan_screen.dart';

class TraineeProfileScreen extends ConsumerWidget {
  final MobileMember member;
  const TraineeProfileScreen({super.key, required this.member});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final plansAsync = ref.watch(workoutPlansProvider(member.id));
    final measurementsAsync = ref.watch(progressMeasurementsProvider(member.id));

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(member.fullName, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 18)),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => CreatePlanScreen(memberId: member.id),
            )),
            icon: Icon(Icons.add_rounded, color: MobileColors.primary),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar + info
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: MobileColors.primary.withValues(alpha: 0.15),
                    child: Text(
                      '${member.firstName[0]}${member.lastName[0]}',
                      style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 28, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(member.fullName, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 18, fontWeight: FontWeight.w600)),
                  Text(member.email, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Info row
            Row(
              children: [
                _InfoCard(label: l10n.subscription, value: member.subscriptionPlan ?? '-', icon: Icons.card_membership_rounded),
                const SizedBox(width: 12),
                _InfoCard(label: l10n.plan, value: member.trainingCategory ?? '-', icon: Icons.fitness_center_rounded),
              ],
            ),
            const SizedBox(height: 24),
            // Current plans
            Text(l10n.currentPlan, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            plansAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: MobileColors.primary)),
              error: (e, _) => Text('Error', style: GoogleFonts.inter(color: MobileColors.danger)),
              data: (plans) {
                if (plans.isEmpty) return Text(l10n.noWorkoutsYet, style: GoogleFonts.inter(color: MobileColors.darkText3));
                return Column(
                  children: plans.map((p) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Icon(Icons.fitness_center_rounded, color: MobileColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Text(p.name, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14)),
                      ],
                    ),
                  )).toList(),
                );
              },
            ),
            const SizedBox(height: 24),
            // Measurements
            Text(l10n.measurements, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            measurementsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: MobileColors.primary)),
              error: (e, _) => Text('Error', style: GoogleFonts.inter(color: MobileColors.danger)),
              data: (measurements) {
                if (measurements.isEmpty) return Text(l10n.noData, style: GoogleFonts.inter(color: MobileColors.darkText3));
                final latest = measurements.first;
                return Row(
                  children: [
                    _MeasurementPill(label: l10n.bodyWeight, value: '${latest.weightKg?.toStringAsFixed(1) ?? "--"} kg'),
                    const SizedBox(width: 8),
                    _MeasurementPill(label: l10n.bodyFat, value: '${latest.bodyFatPercent?.toStringAsFixed(1) ?? "--"}%'),
                    const SizedBox(width: 8),
                    _MeasurementPill(label: l10n.muscleMass, value: '${latest.muscleMassKg?.toStringAsFixed(1) ?? "--"} kg'),
                  ],
                );
              },
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _InfoCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: MobileColors.primary, size: 20),
            const SizedBox(height: 8),
            Text(value, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w600)),
            Text(label, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _MeasurementPill extends StatelessWidget {
  final String label, value;
  const _MeasurementPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 10)),
            const SizedBox(height: 4),
            Text(value, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
