import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../home/premium_dashboard_theme.dart';
import '../home/premium_glass_widgets.dart';

class PremiumTrainerProgramsScreen extends ConsumerWidget {
  const PremiumTrainerProgramsScreen({super.key});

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
                'My Programs',
                style: PremiumDashboardTextStyles.titleLarge,
              ),
              const SizedBox(height: 8),
              
              Text(
                'Create and manage training programs',
                style: PremiumDashboardTextStyles.subtitleMedium,
              ),
              const SizedBox(height: 32),

              // Create new program button
              GestureDetector(
                onTap: () {},
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    gradient: PremiumDashboardColors.purpleNeonGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: PremiumDashboardColors.purplePrimary.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Create New Program',
                        style: GoogleFonts.spaceGrotesk(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Program cards
              _ProgramCard(
                title: 'Strength Foundation',
                trainees: 8,
                weeks: 12,
                difficulty: 'Intermediate',
                color: PremiumDashboardColors.purplePrimary,
              ),
              const SizedBox(height: 16),

              _ProgramCard(
                title: 'HIIT Pro',
                trainees: 12,
                weeks: 8,
                difficulty: 'Advanced',
                color: PremiumDashboardColors.orangeAccent,
              ),
              const SizedBox(height: 16),

              _ProgramCard(
                title: 'Beginner Yoga',
                trainees: 15,
                weeks: 6,
                difficulty: 'Beginner',
                color: PremiumDashboardColors.tealPrimary,
              ),
              const SizedBox(height: 16),

              _ProgramCard(
                title: 'Muscle Building',
                trainees: 6,
                weeks: 16,
                difficulty: 'Advanced',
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

class _ProgramCard extends StatelessWidget {
  final String title;
  final int trainees;
  final int weeks;
  final String difficulty;
  final Color color;

  const _ProgramCard({
    required this.title,
    required this.trainees,
    required this.weeks,
    required this.difficulty,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.8),
                      color.withOpacity(0.4),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.fitness_center_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: PremiumDashboardTextStyles.cardTitle.copyWith(
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildInfo(Icons.people_rounded, '$trainees trainees'),
                        const SizedBox(width: 16),
                        _buildInfo(Icons.calendar_today_rounded, '$weeks weeks'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  difficulty,
                  style: GoogleFonts.outfit(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: PremiumDashboardColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfo(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: PremiumDashboardColors.textSecondary,
          size: 14,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: PremiumDashboardTextStyles.cardSubtitle.copyWith(
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
