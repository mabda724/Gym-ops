// ═══════════════════════════════════════════════════════════════
// Medical History Widget — Display medical conditions & emergency info
// Shows conditions, medications, and emergency contacts for safety
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../i18n/app_localizations.dart';
import '../../models/mobile_models.dart';

class MedicalHistoryWidget extends StatelessWidget {
  final List<MedicalCondition> conditions;
  final List<EmergencyContact> emergencyContacts;
  final AppLocalizations l10n;

  const MedicalHistoryWidget({
    super.key,
    required this.conditions,
    required this.emergencyContacts,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l10n.medicalHistory,
            style: GoogleFonts.spaceGrotesk(
              color: MobileColors.darkText,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Emergency Conditions Alert
        ...(() {
          final emergencyConditions = conditions.where((c) => c.isEmergency).toList();
          if (emergencyConditions.isEmpty) return <Widget>[];
          return <Widget>[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    MobileColors.danger.withValues(alpha: 0.2),
                    MobileColors.warning.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: MobileColors.danger.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: MobileColors.danger,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.emergencyConditions,
                          style: GoogleFonts.spaceGrotesk(
                            color: MobileColors.darkText,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${emergencyConditions.length} condition(s) require attention',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText2,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ];
        })(),

        // Medical Conditions
        if (conditions.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              l10n.conditions,
              style: GoogleFonts.inter(
                color: MobileColors.darkText2,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...conditions.take(3).map((condition) => _buildConditionCard(condition)),
        ] else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: MobileColors.darkSurface2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: MobileColors.darkBorder.withValues(alpha: 0.3),
                  width: 0.5,
                ),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      color: MobileColors.success,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No medical conditions reported',
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText2,
                        fontSize: 14,
                      ),
                  ),
                  ],
                ),
              ),
            ),
          ),

        const SizedBox(height: 20),

        // Emergency Contacts
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.emergencyContacts,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText2,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (emergencyContacts.isNotEmpty)
                Text(
                  '${emergencyContacts.length}',
                  style: GoogleFonts.inter(
                    color: MobileColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (emergencyContacts.isNotEmpty)
          ...emergencyContacts.take(2).map((contact) => _buildContactCard(contact))
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: MobileColors.darkSurface2.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  'No emergency contacts on file',
                  style: GoogleFonts.inter(
                    color: MobileColors.darkText3,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildConditionCard(MedicalCondition condition) {
    final severityColor = switch (condition.severity?.toLowerCase()) {
      'severe' => MobileColors.danger,
      'moderate' => MobileColors.warning,
      _ => MobileColors.info,
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: condition.isEmergency
            ? MobileColors.danger.withValues(alpha: 0.1)
            : MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: condition.isEmergency
              ? MobileColors.danger.withValues(alpha: 0.5)
              : MobileColors.darkBorder.withValues(alpha: 0.3),
          width: condition.isEmergency ? 1.5 : 0.5,
        ),
      ),
      child: Row(
        children: [
          // Status Indicator
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: condition.isEmergency
                  ? MobileColors.danger
                  : severityColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),

          // Condition Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  condition.conditionName,
                  style: GoogleFonts.spaceGrotesk(
                    color: MobileColors.darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (condition.severity != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.severity}: ${condition.severity}',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText3,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (condition.medications != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.medications}: ${condition.medications}',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText3,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Chevron
          Icon(
            Icons.chevron_right_rounded,
            color: MobileColors.darkText3,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(EmergencyContact contact) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: contact.isPrimary
            ? MobileColors.success.withValues(alpha: 0.1)
            : MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: contact.isPrimary
              ? MobileColors.success.withValues(alpha: 0.5)
              : MobileColors.darkBorder.withValues(alpha: 0.3),
          width: contact.isPrimary ? 1.5 : 0.5,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  MobileColors.info,
                  MobileColors.primary,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Contact Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: GoogleFonts.spaceGrotesk(
                    color: MobileColors.darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.phone_rounded,
                      color: MobileColors.darkText3,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      contact.phone,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  contact.relationship,
                  style: GoogleFonts.inter(
                    color: MobileColors.darkText3.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}