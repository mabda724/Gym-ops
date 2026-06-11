import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../providers.dart';

// Connectivity state provider
final connectivityProvider = StateProvider<ConnectivityResult>((ref) => ConnectivityResult.none);

// Cache status provider
final cacheStatusProvider = StateProvider<bool>((ref) => false);

class OfflineIndicator extends ConsumerStatefulWidget {
  const OfflineIndicator({super.key});

  @override
  ConsumerState<OfflineIndicator> createState() => _OfflineIndicatorState();
}

class _OfflineIndicatorState extends ConsumerState<OfflineIndicator> {
  StreamSubscription<ConnectivityResult>? _subscription;
  final _connectivity = Connectivity();

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      if (mounted) {
        ref.read(connectivityProvider.notifier).state = result;
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    if (mounted) {
      ref.read(connectivityProvider.notifier).state = result;
    }
  }

  @override
  Widget build(BuildContext context) {
    final connectivity = ref.watch(connectivityProvider);
    final isDark = ref.watch(isDarkProvider);
    final isOffline = connectivity == ConnectivityResult.none;

    if (!isOffline) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.warm.withValues(alpha: 0.1),
        border: Border.all(color: AppColors.warm.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: 16,
            color: AppColors.warm,
          ),
          const SizedBox(width: 8),
          Text(
            'Offline Mode - Using Cached Data',
            style: GoogleFonts.inter(
              color: AppColors.warm,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class CacheStatusWidget extends ConsumerWidget {
  const CacheStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkProvider);
    final hasCache = ref.watch(cacheStatusProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: hasCache 
            ? AppColors.accent.withValues(alpha: 0.1)
            : (isDark ? AppColors.darkSurface2 : AppColors.lightSurface2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasCache 
              ? AppColors.accent.withValues(alpha: 0.3)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasCache ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
            size: 14,
            color: hasCache ? AppColors.accent : (isDark ? AppColors.darkText3 : AppColors.lightText3),
          ),
          const SizedBox(width: 6),
          Text(
            hasCache ? 'Cached' : 'Live',
            style: GoogleFonts.inter(
              color: hasCache 
                  ? AppColors.accent 
                  : (isDark ? AppColors.darkText3 : AppColors.lightText3),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
