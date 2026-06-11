// ═══════════════════════════════════════════════════════════════
// Subscription Widget — Display current subscription and upgrade options
// Shows plan details, expiration, and upgrade possibilities
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../i18n/app_localizations.dart';
import '../../models/mobile_models.dart';

class SubscriptionWidget extends StatelessWidget {
  final Subscription subscription;
  final AppLocalizations l10n;
  final VoidCallback? onUpgrade;
  final VoidCallback? onRenew;

  const SubscriptionWidget({
    super.key,
    required this.subscription,
    required this.l10n,
    this.onUpgrade,
    this.onRenew,
  });

  Color _getPlanColor() {
    switch (subscription.type) {
      case SubscriptionType.basic:
        return MobileColors.info;
      case SubscriptionType.premium:
        return MobileColors.primary;
      case SubscriptionType.vip:
        return MobileColors.purple;
      case SubscriptionType.annual:
        return MobileColors.success;
      default:
        return MobileColors.info;
    }
  }

  String _getPlanName() {
    switch (subscription.type) {
      case SubscriptionType.basic:
        return l10n.basicPlan;
      case SubscriptionType.premium:
        return l10n.premiumPlan;
      case SubscriptionType.vip:
        return l10n.vipPlan;
      case SubscriptionType.annual:
        return 'Annual';
      default:
        return subscription.type.label;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _getPlanColor().withValues(alpha: 0.15),
            _getPlanColor().withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getPlanColor().withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getPlanColor(),
                          _getPlanColor().withValues(alpha: 0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getPlanName(),
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.subscriptionCurrentPlan,
                    style: GoogleFonts.spaceGrotesk(
                      color: MobileColors.darkText,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (subscription.isExpiringSoon)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: MobileColors.warning.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning_rounded,
                        color: MobileColors.warning,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.expiringSoon,
                        style: GoogleFonts.inter(
                          color: MobileColors.warning,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Stats Grid
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.attach_money_rounded,
                  label: l10n.monthlyPrice,
                  value: '\$${subscription.monthlyPrice.toStringAsFixed(0)}',
                ),
              ),
              Container(width: 1, height: 40, color: MobileColors.darkBorder),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.event_rounded,
                  label: l10n.sessionsPerMonth,
                  value: '${subscription.sessionsPerMonth}',
                ),
              ),
              Container(width: 1, height: 40, color: MobileColors.darkBorder),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.calendar_today_rounded,
                  label: l10n.remainingDays,
                  value: '${subscription.remainingDays}',
                  isWarning: subscription.remainingDays <= 7,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Features List
          if (subscription.features.isNotEmpty) ...[
            Text(
              'Included Features',
              style: GoogleFonts.spaceGrotesk(
                color: MobileColors.darkText2,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: subscription.features.take(4).map((feature) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: MobileColors.darkBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: MobileColors.darkBorder.withValues(alpha: 0.3),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    feature,
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText2,
                      fontSize: 11,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  label: l10n.upgradePlan,
                  icon: Icons.upgrade_rounded,
                  color: MobileColors.primary,
                  onTap: onUpgrade,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  label: l10n.renew,
                  icon: Icons.refresh_rounded,
                  color: MobileColors.success,
                  onTap: onRenew,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    bool isWarning = false,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: isWarning ? MobileColors.warning : MobileColors.darkText3,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            color: isWarning ? MobileColors.warning : MobileColors.darkText,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            color: MobileColors.darkText3,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
