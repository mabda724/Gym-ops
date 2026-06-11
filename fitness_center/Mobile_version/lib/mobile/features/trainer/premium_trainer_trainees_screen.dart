import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../home/premium_dashboard_theme.dart';
import '../home/premium_glass_widgets.dart';

class PremiumTrainerTraineesScreen extends ConsumerWidget {
  const PremiumTrainerTraineesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        gradient: PremiumDashboardColors.bgGradient,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              
              // Title
              Text(
                'My Trainees',
                style: PremiumDashboardTextStyles.titleLarge,
              ),
              const SizedBox(height: 8),
              
              Text(
                'Manage your training clients',
                style: PremiumDashboardTextStyles.subtitleMedium,
              ),
              const SizedBox(height: 32),

              // Stats row
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Total',
                      value: '24',
                      color: PremiumDashboardColors.purplePrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _StatCard(
                      label: 'Active',
                      value: '18',
                      color: PremiumDashboardColors.tealPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _StatCard(
                      label: 'New',
                      value: '6',
                      color: PremiumDashboardColors.orangeAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Trainee cards
              _TraineeCard(
                name: 'Mohammed Ali',
                progress: 0.75,
                sessionsCompleted: 12,
                totalSessions: 16,
                color: PremiumDashboardColors.purplePrimary,
              ),
              const SizedBox(height: 16),

              _TraineeCard(
                name: 'Sara Johnson',
                progress: 0.60,
                sessionsCompleted: 9,
                totalSessions: 15,
                color: PremiumDashboardColors.tealPrimary,
              ),
              const SizedBox(height: 16),

              _TraineeCard(
                name: 'Ahmed Hassan',
                progress: 0.40,
                sessionsCompleted: 6,
                totalSessions: 15,
                color: PremiumDashboardColors.orangeAccent,
              ),
              const SizedBox(height: 16),

              _TraineeCard(
                name: 'Fatima Noor',
                progress: 0.90,
                sessionsCompleted: 18,
                totalSessions: 20,
                color: PremiumDashboardColors.blueAccent,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              color: PremiumDashboardColors.textPrimary,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: PremiumDashboardTextStyles.cardSubtitle.copyWith(
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _TraineeCard extends StatelessWidget {
  final String name;
  final double progress;
  final int sessionsCompleted;
  final int totalSessions;
  final Color color;

  const _TraineeCard({
    required this.name,
    required this.progress,
    required this.sessionsCompleted,
    required this.totalSessions,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.8),
                      color.withOpacity(0.4),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    name.split(' ').map((n) => n[0]).take(2).join().toUpperCase(),
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: PremiumDashboardTextStyles.cardTitle.copyWith(
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$sessionsCompleted / $totalSessions sessions',
                      style: PremiumDashboardTextStyles.cardSubtitle.copyWith(
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(progress * 100).toInt()}%',
                  style: GoogleFonts.outfit(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: PremiumDashboardColors.glassOverlayLight,
              borderRadius: BorderRadius.circular(3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: FractionallySizedBox(
                widthFactor: progress,
                alignment: Alignment.centerLeft,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withOpacity(0.8),
                        color.withOpacity(0.6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
