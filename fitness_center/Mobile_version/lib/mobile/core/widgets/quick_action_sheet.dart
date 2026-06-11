// ═══════════════════════════════════════════════════════════════
// Quick Action Sheet — Bottom sheet with contextual shortcuts
// Swipe-to-dismiss, haptic feedback, staggered animation
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import 'mobile_ui_utils.dart';

class QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

class QuickActionSheet extends StatelessWidget {
  final List<QuickAction> actions;

  const QuickActionSheet({super.key, required this.actions});

  static Future<void> show(BuildContext context, List<QuickAction> actions) {
    HapticHelper.medium();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => QuickActionSheet(actions: actions),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: MobileColors.darkBorder.withValues(alpha: 0.4),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 40,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: MobileColors.darkBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            'Quick Actions',
            style: GoogleFonts.spaceGrotesk(
              color: MobileColors.darkText,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),

          // Action grid
          ...List.generate(actions.length, (i) {
            final action = actions[i];
            return StaggeredAnimation(
              index: i,
              totalItems: actions.length,
              delay: const Duration(milliseconds: 60),
              child: _ActionTile(action: action),
            );
          }),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final QuickAction action;
  const _ActionTile({required this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () {
          HapticHelper.light();
          Navigator.pop(context);
          Future.delayed(const Duration(milliseconds: 150), action.onTap);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: MobileColors.darkSurface2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: MobileColors.darkBorder.withValues(alpha: 0.3),
              width: 0.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(action.icon, color: action.color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  action.label,
                  style: GoogleFonts.outfit(
                    color: MobileColors.darkText,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: MobileColors.darkText3,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
