import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/models/models.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/app_table.dart';
import '../../core/widgets/section_header.dart';

class LicensingScreen extends ConsumerWidget {
  const LicensingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final licensesAsync = ref.watch(licensesProvider);
    final activeAsync = ref.watch(activeLicenseProvider);
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    return Container(
      color: bgColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Licensing',
              icon: Icons.verified_rounded,
            ),
            const SizedBox(height: 24),
            activeAsync.when(
              data: (data) {
                final lic = data as License?;
                return Row(
                  children: [
                    Expanded(
                      child: KpiCard(
                        title: 'Status',
                        value: lic?.status.toUpperCase() ?? 'NONE',
                        subtitle: lic?.licenseType ?? '---',
                        color: lic != null ? AppColors.accent : AppColors.red,
                        icon: lic != null
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        gradient: lic != null
                            ? AppColors.accentGradient
                            : LinearGradient(
                                colors: [
                                  AppColors.red,
                                  AppColors.red.withValues(alpha: 0.7)
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KpiCard(
                        title: 'Org',
                        value: lic?.organization ?? '---',
                        subtitle:
                            lic != null ? '${lic.branchesAllowed} branches' : '',
                        color: AppColors.blue,
                        icon: Icons.business_rounded,
                        gradient: AppColors.blueGradient,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KpiCard(
                        title: 'Expires',
                        value: lic != null
                            ? lic.expiresAt.substring(
                                0,
                                lic.expiresAt.length > 10
                                    ? 10
                                    : lic.expiresAt.length)
                            : '---',
                        subtitle: '',
                        color: AppColors.purple,
                        icon: Icons.event_rounded,
                        gradient: AppColors.purpleGradient,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KpiCard(
                        title: 'Trial',
                        value: (lic?.isTrial ?? false) ? 'Yes' : 'No',
                        subtitle: '',
                        color: AppColors.warm,
                        icon: Icons.science_rounded,
                        gradient: AppColors.warmGradient,
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Text('Error: $e'),
                ),
              ),
            ),
            const SizedBox(height: 28),
            SectionHeader(
              title: 'License History',
              icon: Icons.history_rounded,
            ),
            const SizedBox(height: 16),
            licensesAsync.when(
              data: (data) {
                final licenses = data as List<License>;
                return AppTable(
                  columns: const [
                    ('k', 'Key', 200),
                    ('tp', 'Type', 90),
                    ('org', 'Org', 160),
                    ('exp', 'Expires', 100),
                    ('st', 'Status', 75),
                  ],
                  rows: licenses
                      .map((l) => <String>[
                            l.licenseKey,
                            l.licenseType,
                            l.organization,
                            l.expiresAt.length > 10
                                ? l.expiresAt.substring(0, 10)
                                : l.expiresAt,
                            l.status,
                          ])
                      .toList(),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Text('Error: $e'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
