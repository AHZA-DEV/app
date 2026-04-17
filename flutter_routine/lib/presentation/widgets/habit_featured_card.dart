import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/constants/habit_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/daily_completion.dart';
import '../../data/models/habit.dart';
import 'fingerprint_button.dart';

/// Featured card habit di Home Screen.
/// Menampilkan icon, nama, target (jika ada), tombol fingerprint, dan progress bar.
class HabitFeaturedCard extends StatelessWidget {
  final Habit habit;
  final DailyCompletion? completion;
  final VoidCallback onTap;

  const HabitFeaturedCard({
    super.key,
    required this.habit,
    required this.completion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final progressValue = completion?.progressValue ?? 0;
    final targetValue = habit.targetValue ?? 1;
    final progress = habit.hasTarget
        ? (completion?.progressRatio ?? 0.0)
        : (completion != null ? 1.0 : 0.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.08),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header: icon bulat + nama + target
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryMid, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  HabitIcons.get(habit.iconKey),
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (habit.hasTarget && habit.targetValue != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Target: ${habit.targetValue} ${habit.targetUnit ?? ''}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondaryLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ] else if (habit.description != null &&
                        habit.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        habit.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          // Fingerprint button center
          Center(
            child: FingerprintButton(
              color: AppColors.primary,
              size: 96,
              label: habit.hasTarget
                  ? 'Tekan untuk check-in'
                  : 'Tekan untuk selesai',
              onPressed: onTap,
            ),
          ),
          const SizedBox(height: 20),
          // Progress bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceAlt
                  : AppColors.lightSurfaceAlt,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    habit.hasTarget ? 'Progress hari ini' : 'Status',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondaryLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    habit.hasTarget
                        ? '$progressValue / ${targetValue} ${habit.targetUnit ?? ''}'
                        : (completion != null ? 'Selesai ✓' : 'Belum'),
                    textAlign: TextAlign.right,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor:
                  isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0);
  }
}
