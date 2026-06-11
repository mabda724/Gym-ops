import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../widgets/mobile_ui_utils.dart';

enum FeedbackType { success, error, info, warning }

class AppFeedback {
  static void show(
    BuildContext context, {
    required String message,
    FeedbackType type = FeedbackType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final color = switch (type) {
      FeedbackType.success => MobileColors.success,
      FeedbackType.error => MobileColors.danger,
      FeedbackType.warning => MobileColors.warning,
      FeedbackType.info => MobileColors.info,
    };

    final icon = switch (type) {
      FeedbackType.success => Icons.check_circle_rounded,
      FeedbackType.error => Icons.error_outline_rounded,
      FeedbackType.warning => Icons.warning_amber_rounded,
      FeedbackType.info => Icons.info_outline_rounded,
    };

    HapticHelper.light();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          behavior: SnackBarBehavior.floating,
          backgroundColor: MobileColors.darkSurface2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: color.withValues(alpha: 0.4)),
          ),
          content: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.outfit(
                    color: MobileColors.darkText,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: MobileColors.primary,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, type: FeedbackType.success);

  static void error(BuildContext context, String message) =>
      show(context, message: message, type: FeedbackType.error);

  static void info(BuildContext context, String message) =>
      show(context, message: message, type: FeedbackType.info);
}
