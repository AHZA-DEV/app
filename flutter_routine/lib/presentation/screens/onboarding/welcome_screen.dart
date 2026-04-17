import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'add_initial_habits_screen.dart';

/// Welcome screen setelah onboarding, sebelum add initial habits.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Header
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ROUTINE',
                    style: AppTheme.brandLogoStyle(
                      color: AppColors.primaryDark,
                      size: 18,
                    ),
                  ),
                  Icon(Icons.auto_graph_rounded,
                      color: AppColors.primary.withValues(alpha: 0.5)),
                ],
              ),
              const SizedBox(height: 32),
              // Illustration card
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Faint R background
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Text(
                          'R',
                          style: AppTheme.displayStyle(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            size: 220,
                            weight: FontWeight.w900,
                          ),
                        ),
                      ),
                      // Card skeleton
                      Container(
                        margin: const EdgeInsets.only(top: 24),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppColors.primary.withValues(alpha: 0.12),
                              blurRadius: 32,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.check_rounded,
                                      color: Colors.white, size: 18),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              height: 8,
                              width: 120,
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 28),
                            Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.primaryMid,
                                        AppColors.primary
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.4),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.fingerprint_rounded,
                                    color: Colors.white,
                                    size: 46,
                                  ),
                                )
                                    .animate(
                                        onPlay: (c) =>
                                            c.repeat(reverse: true))
                                    .scaleXY(
                                        begin: 1,
                                        end: 1.05,
                                        duration: 1200.ms,
                                        curve: Curves.easeInOut),
                                Positioned(
                                  right: -20,
                                  top: -8,
                                  child: Transform.rotate(
                                    angle: 0.2,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.08),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                      child: const Text(
                                        'READY?',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 2,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 500.ms)
                          .slideY(begin: 0.1, end: 0),
                    ],
                  ),
                ),
              ),
              // Heading + subtitle
              Text(
                'Selamat Datang di\nROUTINE!',
                textAlign: TextAlign.center,
                style: AppTheme.displayStyle(
                  color: AppColors.textPrimaryLight,
                  size: 30,
                  weight: FontWeight.w800,
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 12),
              const Text(
                'Bangun kebiasaanmu dengan presensi harian yang konsisten dan bermakna.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondaryLight,
                  height: 1.6,
                ),
              ).animate().fadeIn(delay: 450.ms),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                          builder: (_) => const AddInitialHabitsScreen()),
                    );
                  },
                  child: const Text('Tambah Habit Pertama'),
                ),
              ).animate().fadeIn(delay: 600.ms),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                        builder: (_) => const AddInitialHabitsScreen()),
                  );
                },
                child: const Text(
                  'Lewati',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
