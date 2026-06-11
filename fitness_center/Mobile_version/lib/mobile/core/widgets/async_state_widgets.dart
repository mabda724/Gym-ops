import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import 'mobile_ui_utils.dart';

/// Unified loading, error, and empty states for async Riverpod data.
class AsyncStateView<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final String emptyTitle;
  final String emptyMessage;
  final IconData emptyIcon;
  final EdgeInsetsGeometry padding;

  const AsyncStateView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage = 'Check back later or pull to refresh.',
    this.emptyIcon = Icons.inbox_rounded,
    this.padding = const EdgeInsets.symmetric(vertical: 32),
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => Padding(
        padding: padding,
        child: const Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: MobileColors.primary,
            ),
          ),
        ),
      ),
      error: (error, _) => Padding(
        padding: padding,
        child: _StateMessage(
          icon: Icons.error_outline_rounded,
          iconColor: MobileColors.danger,
          title: 'Something went wrong',
          message: error.toString().replaceFirst('Exception: ', ''),
          actionLabel: onRetry != null ? 'Try again' : null,
          onAction: onRetry,
        ),
      ),
      data: (data) {
        if (data is Iterable && data.isEmpty) {
          return Padding(
            padding: padding,
            child: _StateMessage(
              icon: emptyIcon,
              iconColor: MobileColors.darkText3,
              title: emptyTitle,
              message: emptyMessage,
              actionLabel: onRetry != null ? 'Refresh' : null,
              onAction: onRetry,
            ),
          );
        }
        if (data is Map && data.isEmpty) {
          return Padding(
            padding: padding,
            child: _StateMessage(
              icon: emptyIcon,
              iconColor: MobileColors.darkText3,
              title: emptyTitle,
              message: emptyMessage,
              actionLabel: onRetry != null ? 'Refresh' : null,
              onAction: onRetry,
            ),
          );
        }
        return builder(data);
      },
    );
  }
}

class _StateMessage extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _StateMessage({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 40),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.spaceGrotesk(
                color: MobileColors.darkText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                color: MobileColors.darkText3,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: () {
                  HapticHelper.light();
                  onAction!();
                },
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
