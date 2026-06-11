// ═══════════════════════════════════════════════════════════════
// Progress Screen — Body Measurements + Charts
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: user == null ? const SizedBox() : _ProgressBody(l10n: l10n, memberId: user.id),
      ),
    );
  }
}

class _ProgressBody extends ConsumerWidget {
  final AppLocalizations l10n;
  final String memberId;
  const _ProgressBody({required this.l10n, required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measurementsAsync = ref.watch(progressMeasurementsProvider(memberId));
    return measurementsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: MobileColors.primary)),
      error: (e, _) => Center(child: Text(e.toString(), style: GoogleFonts.inter(color: MobileColors.danger))),
      data: (measurements) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(l10n.measurements, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            if (measurements.isNotEmpty) ...[
              // Latest measurement cards
              _MeasurementCard(
                label: l10n.bodyWeight,
                value: '${measurements.first.weightKg?.toStringAsFixed(1) ?? "--"}',
                unit: 'kg',
                icon: Icons.monitor_weight_outlined,
                color: MobileColors.primary,
              ),
              const SizedBox(height: 12),
              _MeasurementCard(
                label: l10n.bodyFat,
                value: '${measurements.first.bodyFatPercent?.toStringAsFixed(1) ?? "--"}',
                unit: '%',
                icon: Icons.water_drop_outlined,
                color: MobileColors.info,
              ),
              const SizedBox(height: 12),
              _MeasurementCard(
                label: l10n.muscleMass,
                value: '${measurements.first.muscleMassKg?.toStringAsFixed(1) ?? "--"}',
                unit: 'kg',
                icon: Icons.fitness_center_rounded,
                color: MobileColors.success,
              ),
              const SizedBox(height: 24),
              // History
              Text(l10n.history, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              ...measurements.map((m) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Text(
                      '${m.measuredAt.day}/${m.measuredAt.month}/${m.measuredAt.year}',
                      style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12),
                    ),
                    const SizedBox(width: 16),
                    Text('${m.weightKg?.toStringAsFixed(1) ?? "--"} kg',
                      style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 13)),
                    const SizedBox(width: 16),
                    Text('${m.bodyFatPercent?.toStringAsFixed(1) ?? "--"}%',
                      style: GoogleFonts.inter(color: MobileColors.info, fontSize: 13)),
                  ],
                ),
              )),
            ] else ...[
              Center(
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    Icon(Icons.show_chart_rounded, color: MobileColors.darkText3, size: 48),
                    const SizedBox(height: 16),
                    Text(l10n.noData, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 14)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _MeasurementCard extends StatelessWidget {
  final String label, value, unit;
  final IconData icon;
  final Color color;
  const _MeasurementCard({required this.label, required this.value, required this.unit, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 13)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(value, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 24, fontWeight: FontWeight.w700)),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(unit, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 13)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
