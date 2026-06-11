import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';

final connectivityProvider =
    StateProvider<List<ConnectivityResult>>((ref) => [ConnectivityResult.none]);

class OfflineIndicator extends ConsumerStatefulWidget {
  const OfflineIndicator({super.key});

  @override
  ConsumerState<OfflineIndicator> createState() => _OfflineIndicatorState();
}

class _OfflineIndicatorState extends ConsumerState<OfflineIndicator> {
  StreamSubscription<List<ConnectivityResult>>? _subscription;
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
    final isOffline = connectivity.isEmpty ||
        connectivity.every((r) => r == ConnectivityResult.none);

    if (!isOffline) return const SizedBox.shrink();

    return Material(
      color: MobileColors.warning.withValues(alpha: 0.15),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 16,
                color: MobileColors.warning,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'You are offline. Some features may be unavailable.',
                  style: GoogleFonts.outfit(
                    color: MobileColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
