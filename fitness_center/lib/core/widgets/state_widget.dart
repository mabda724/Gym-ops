import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

/// Reusable state widget for loading, empty, and error states
class StateWidget extends StatelessWidget {
  final StateType type;
  final String? message;
  final String? subMessage;
  final VoidCallback? onRetry;
  final IconData? customIcon;

  const StateWidget({
    super.key,
    required this.type,
    this.message,
    this.subMessage,
    this.onRetry,
    this.customIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    switch (type) {
      case StateType.loading:
        return _buildLoadingState(isDark);
      case StateType.empty:
        return _buildEmptyState(isDark);
      case StateType.error:
        return _buildErrorState(isDark);
    }
  }

  Widget _buildLoadingState(bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            message ?? 'Loading...',
            style: GoogleFonts.inter(
              color: isDark ? AppColors.darkText2 : AppColors.lightText2,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (subMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              subMessage!,
              style: GoogleFonts.inter(
                color: isDark ? AppColors.darkText3 : AppColors.lightText3,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    final icon = customIcon ?? Icons.inbox_rounded;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final iconColor = isDark ? AppColors.darkText3 : AppColors.lightText3;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                size: 40,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message ?? 'No data found',
              style: GoogleFonts.inter(
                color: isDark ? AppColors.darkText : AppColors.lightText,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                subMessage!,
                style: GoogleFonts.inter(
                  color: isDark ? AppColors.darkText2 : AppColors.lightText2,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(bool isDark) {
    final bgColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final errorColor = AppColors.red;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: errorColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                customIcon ?? Icons.error_outline_rounded,
                size: 40,
                color: errorColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message ?? 'Something went wrong',
              style: GoogleFonts.inter(
                color: isDark ? AppColors.darkText : AppColors.lightText,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                subMessage!,
                style: GoogleFonts.inter(
                  color: isDark ? AppColors.darkText2 : AppColors.lightText2,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum StateType {
  loading,
  empty,
  error,
}

/// Extension to easily use StateWidget with AsyncValue
extension StateWidgetExtension on Object {
  Widget whenState({
    required Widget Function() loading,
    required Widget Function(String? message, String? subMessage) error,
    required Widget Function() empty,
    required Widget Function() data,
  }) {
    if (this is AsyncLoading) {
      return loading();
    } else if (this is AsyncError) {
      final asyncError = this as AsyncError;
      return error(asyncError.error.toString(), 'Please try again later');
    } else if (this is AsyncData) {
      final asyncData = this as AsyncData;
      if (asyncData.value == null || (asyncData.value is List && (asyncData.value as List).isEmpty)) {
        return empty();
      }
      return data();
    }
    return loading();
  }
}
