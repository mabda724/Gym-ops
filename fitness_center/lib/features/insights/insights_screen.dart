import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/providers.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/responsive_builder.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor2 = isDark ? AppColors.darkText2 : AppColors.lightText2;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;
    final surface3 = isDark ? AppColors.darkSurface3 : AppColors.lightSurface3;

    const insights = [
      ('Nutrition: Sarah Chen', 'Increase protein to 1.8g/kg. Confidence: 94%', AppColors.accent, Icons.restaurant_rounded),
      ('Training: Marcus Rivera', '3-week plateau. Deload + DUP. 87%', AppColors.warm, Icons.fitness_center_rounded),
      ('Retention: Tom Nguyen', '21 days inactive. 20% discount. 91%', AppColors.red, Icons.person_off_rounded),
    ];

    const models = [
      ('Churn Prediction', 93.2, AppColors.accent),
      ('Purchase Propensity', 87.6, AppColors.blue),
      ('Training Response', 79.1, AppColors.purple),
      ('Injury Risk', 74.8, AppColors.warm),
    ];

    final isMobile = ResponsiveBuilder.isMobile(context);

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.insights,
      autoStart: true,
      child: Container(
        color: bgColor,
        child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'AI Insights', icon: Icons.psychology_rounded, trailing: OnboardingHelpButton(tutorial: OnboardingTutorial.insights)),
            const SizedBox(height: 24),
            ResponsiveBuilder(
              mobile: Column(
                children: [
                  KpiCard(title: 'Insights', value: '1,247', subtitle: 'this month', color: AppColors.accent, icon: Icons.lightbulb_rounded, gradient: AppColors.accentGradient),
                  const SizedBox(height: 12),
                  KpiCard(title: 'Actioned', value: '891', subtitle: '71.4%', color: AppColors.blue, icon: Icons.check_circle_rounded, gradient: AppColors.blueGradient),
                  const SizedBox(height: 12),
                  KpiCard(title: 'Saved', value: '38', subtitle: 'members retained', color: AppColors.purple, icon: Icons.save_rounded, gradient: AppColors.purpleGradient),
                  const SizedBox(height: 12),
                  KpiCard(title: 'Revenue', value: 'G\$250,000', subtitle: 'from AI', color: AppColors.warm, icon: Icons.attach_money_rounded, gradient: AppColors.warmGradient),
                ],
              ),
              desktop: Row(
                children: [
                  Expanded(child: KpiCard(title: 'Insights', value: '1,247', subtitle: 'this month', color: AppColors.accent, icon: Icons.lightbulb_rounded, gradient: AppColors.accentGradient)),
                  const SizedBox(width: 12),
                  Expanded(child: KpiCard(title: 'Actioned', value: '891', subtitle: '71.4%', color: AppColors.blue, icon: Icons.check_circle_rounded, gradient: AppColors.blueGradient)),
                  const SizedBox(width: 12),
                  Expanded(child: KpiCard(title: 'Saved', value: '38', subtitle: 'members retained', color: AppColors.purple, icon: Icons.save_rounded, gradient: AppColors.purpleGradient)),
                  const SizedBox(width: 12),
                  Expanded(child: KpiCard(title: 'Revenue', value: 'G\$250,000', subtitle: 'from AI', color: AppColors.warm, icon: Icons.attach_money_rounded, gradient: AppColors.warmGradient)),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SectionHeader(title: 'Active Insights', icon: Icons.auto_awesome_rounded),
            const SizedBox(height: 16),
            ...insights.map((i) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor, width: 0.5),
                boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [i.$3, i.$3.withValues(alpha: 0.4)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), bottomLeft: Radius.circular(14)),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [i.$3, i.$3.withValues(alpha: 0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(i.$4, color: Colors.white, size: 18),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                                Text(i.$1, style: GoogleFonts.inter(color: textColor, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                                const SizedBox(height: 4),
                                Text(i.$2, style: GoogleFonts.inter(color: textColor2, fontSize: 11)),
                              ]),
                            ),
                            Container(width: 1, height: 32, color: borderColor),
                            const SizedBox(width: 16),
                            Icon(Icons.arrow_forward_ios_rounded, color: textColor3, size: 12),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
            const SizedBox(height: 28),
            SectionHeader(title: 'Model Performance', icon: Icons.memory_rounded),
            const SizedBox(height: 16),
            ...models.map((m) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor, width: 0.5),
                boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(m.$1, style: GoogleFonts.inter(color: textColor, fontSize: 13, fontWeight: FontWeight.w600)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: m.$3.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                    child: Text('${m.$2}%', style: GoogleFonts.inter(color: m.$3, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: m.$2 / 100, minHeight: 8, backgroundColor: surface3, valueColor: AlwaysStoppedAnimation<Color>(m.$3)),
                ),
              ]),
            )),
          ],
        ),
      ),
      ),
    );
  }
}
