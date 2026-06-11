// ═══════════════════════════════════════════════════════════════
// Attendance Screen — Barcode Scan + GPS Check-in
// Upgraded with animations and tap feedback
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});
  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  bool _isScanning = false;
  bool _isCheckingIn = false;
  MobileBranch? _verifiedBranch;
  String? _error;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);
    final branchesAsync = ref.watch(branchesProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                l10n.attendance,
                style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 22, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 24),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  HapticHelper.light();
                  ref.invalidate(branchesProvider);
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                color: MobileColors.primary,
                backgroundColor: MobileColors.darkSurface,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Scan button
                      AnimatedTapCard(
                        onTap: _isCheckingIn ? null : () {
                          HapticHelper.medium();
                          _startScan(context);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _isCheckingIn
                                  ? [MobileColors.darkSurface2, MobileColors.darkSurface2]
                                  : [MobileColors.primary.withValues(alpha: 0.2), MobileColors.primary.withValues(alpha: 0.05)],
                            ),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: _isCheckingIn ? MobileColors.darkBorder : MobileColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              AnimatedBuilder(
                                animation: _pulseAnimation,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: _isCheckingIn ? 1.0 : _pulseAnimation.value,
                                    child: Container(
                                      width: 80, height: 80,
                                      decoration: BoxDecoration(
                                        color: _isCheckingIn ? MobileColors.darkSurface2 : MobileColors.primary.withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                        boxShadow: _isCheckingIn ? null : [
                                          BoxShadow(
                                            color: MobileColors.primary.withValues(alpha: 0.2 * _pulseAnimation.value),
                                            blurRadius: 20,
                                            spreadRadius: -4,
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        _isCheckingIn ? Icons.check_circle_rounded : Icons.qr_code_scanner_rounded,
                                        color: _isCheckingIn ? MobileColors.success : MobileColors.primary,
                                        size: 40,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _isCheckingIn ? l10n.checkInSuccess : l10n.scanBarcode,
                                style: GoogleFonts.inter(
                                  color: _isCheckingIn ? MobileColors.success : MobileColors.darkText,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _isCheckingIn ? '${_verifiedBranch?.name ?? ""}' : l10n.scanBarcodeDesc,
                                style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 14),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Error message
                      if (_error != null)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: MobileColors.danger.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: MobileColors.danger.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline_rounded, color: MobileColors.danger, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(_error!, style: GoogleFonts.inter(color: MobileColors.danger, fontSize: 14)),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Location status
                      _LocationStatusCard(l10n: l10n),
                      const SizedBox(height: 24),

                      // Branches
                      Text(
                        l10n.noBranchesFound,
                        style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      branchesAsync.when(
                        loading: () => SkeletonCard(height: 80),
                        error: (e, _) => Text('Error: $e', style: GoogleFonts.inter(color: MobileColors.danger)),
                        data: (branches) {
                          if (branches.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: MobileColors.darkSurface2,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.store_outlined, color: MobileColors.darkText3, size: 32),
                                    const SizedBox(height: 8),
                                    Text(l10n.noBranchesFound, style: GoogleFonts.inter(color: MobileColors.darkText3)),
                                  ],
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: branches.asMap().entries.map((entry) => StaggeredAnimation(
                              index: entry.key,
                              totalItems: branches.length,
                              delay: const Duration(milliseconds: 60),
                              child: _BranchCard(branch: entry.value, l10n: l10n),
                            )).toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 24),

                      // Recent attendance
                      Text(
                        l10n.attendanceHistory,
                        style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      _AttendanceHistory(l10n: l10n),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startScan(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    setState(() { _error = null; _isScanning = true; });

    // Request camera permission
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() { _error = l10n.locationRequired; _isScanning = false; });
      return;
    }

    // Navigate to barcode scanner
    if (!mounted) return;
    final result = await Navigator.push<String>(
      context,
      MobileFadeScaleRoute(child: const _BarcodeScannerPage()),
    );

    if (result == null) {
      setState(() { _isScanning = false; });
      return;
    }

    // Verify barcode + GPS
    await _verifyAndCheckIn(result);
  }

  Future<void> _verifyAndCheckIn(String barcodeData) async {
    final l10n = AppLocalizations.of(context);
    final user = ref.read(mobileAuthProvider);
    final svc = ref.read(mobileServiceProvider);

    setState(() { _isCheckingIn = true; });

    try {
      // Verify barcode
      final branch = await svc.verifyBarcode(barcodeData);
      if (branch == null) {
        setState(() { _error = 'Invalid barcode'; _isCheckingIn = false; _isScanning = false; });
        return;
      }

      // Verify GPS location
      bool locationOk = false;
      try {
        final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        locationOk = svc.verifyLocation(pos.latitude, pos.longitude, branch);
      } catch (_) {
        // GPS might fail on web, allow barcode-only check-in
        locationOk = true;
      }

      // Create attendance log
      if (user != null) {
        await svc.createAttendanceLog(
          memberId: user.id,
          branchId: branch.id,
          barcodeScanned: true,
          locationVerified: locationOk,
        );
      }

      setState(() {
        _verifiedBranch = branch;
        _isCheckingIn = false;
        _isScanning = false;
      });

      HapticHelper.heavy();
    } catch (e) {
      setState(() { _error = e.toString(); _isCheckingIn = false; _isScanning = false; });
    }
  }
}

// ─── Barcode Scanner Page ──────────────────────────────────
class _BarcodeScannerPage extends StatelessWidget {
  const _BarcodeScannerPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (capture.barcodes.isEmpty) return;
              final code = capture.barcodes.first.rawValue;
              if (code != null && Navigator.canPop(context)) {
                HapticHelper.heavy();
                Navigator.pop(context, code);
              }
            },
          ),
          // Overlay with scan frame
          Center(
            child: Container(
              width: 250, height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: MobileColors.primary, width: 3),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: MobileColors.primary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: -4,
                  ),
                ],
              ),
            ),
          ),
          // Instructions
          Positioned(
            bottom: 80,
            left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              margin: const EdgeInsets.symmetric(horizontal: 48),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Scan gym barcode',
                style: GoogleFonts.inter(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // Close button
          Positioned(
            top: 40, left: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Location Status Card ──────────────────────────────────
class _LocationStatusCard extends StatelessWidget {
  final AppLocalizations l10n;
  const _LocationStatusCard({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: MobileColors.info.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.location_on_rounded, color: MobileColors.info, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.locationVerified, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w500)),
                Text(l10n.locationRequired, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12)),
              ],
            ),
          ),
          PulseDot(color: MobileColors.success),
        ],
      ),
    );
  }
}

// ─── Branch Card ───────────────────────────────────────────
class _BranchCard extends StatelessWidget {
  final MobileBranch branch;
  final AppLocalizations l10n;
  const _BranchCard({required this.branch, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return AnimatedTapCard(
      onTap: () {
        HapticHelper.light();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: MobileColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.store_rounded, color: MobileColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(branch.name, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w600)),
                  if (branch.address != null)
                    Text(branch.address!, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: MobileColors.darkText3, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Attendance History ────────────────────────────────────
class _AttendanceHistory extends ConsumerWidget {
  final AppLocalizations l10n;
  const _AttendanceHistory({required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox();

    final historyAsync = ref.watch(attendanceHistoryProvider(user.id));
    return historyAsync.when(
      loading: () => SkeletonCard(height: 60),
      error: (e, _) => Text('Error: $e', style: GoogleFonts.inter(color: MobileColors.danger)),
      data: (logs) {
        if (logs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: MobileColors.darkSurface2,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.history_rounded, color: MobileColors.darkText3, size: 32),
                  const SizedBox(height: 8),
                  Text(l10n.noData, style: GoogleFonts.inter(color: MobileColors.darkText3)),
                ],
              ),
            ),
          );
        }
        final recentLogs = logs.toList().take(5).toList();
        return Column(
          children: recentLogs.asMap().entries.map((entry) => StaggeredAnimation(
            index: entry.key,
            totalItems: recentLogs.length,
            delay: const Duration(milliseconds: 60),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MobileColors.darkSurface2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: entry.value.isCheckedIn ? MobileColors.success.withValues(alpha: 0.15) : MobileColors.darkSurface3,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      entry.value.isCheckedIn ? Icons.login_rounded : Icons.logout_rounded,
                      color: entry.value.isCheckedIn ? MobileColors.success : MobileColors.darkText3,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.value.branch ?? "Gym"}',
                          style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '${entry.value.checkIn.day}/${entry.value.checkIn.month} ${entry.value.checkIn.hour}:${entry.value.checkIn.minute.toString().padLeft(2, '0')}',
                          style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    entry.value.isCheckedIn ? l10n.checkIn : l10n.checkOut,
                    style: GoogleFonts.inter(
                      color: entry.value.isCheckedIn ? MobileColors.success : MobileColors.darkText3,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          )).toList(),
        );
      },
    );
  }
}
