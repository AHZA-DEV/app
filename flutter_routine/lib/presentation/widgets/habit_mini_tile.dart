import 'package:flutter/material.dart';

import '../../core/constants/habit_categories.dart';
import '../../core/constants/habit_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/daily_completion.dart';
import '../../data/models/habit.dart';

/// Tile kecil untuk list "Langkah Selanjutnya" di Home.
class HabitMiniTile extends StatelessWidget {
  final Habit habit;
  final DailyCompletion? completion;
  final VoidCallback onTap;

  const HabitMiniTile({
    super.key,
    required this.habit,
    required this.completion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final category = HabitCategory.fromName(habit.category);
    final done = completion?.isFullyCompleted ?? false;
    final inProgress = completion != null && !done;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                HabitIcons.get(habit.iconKey),
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _subtitle(habit, category, completion),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (done)
              Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 16),
              )
            else if (inProgress && habit.hasTarget)
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  value: completion!.progressRatio,
                  strokeWidth: 3,
                  backgroundColor: AppColors.primarySoft,
                  valueColor:
                      const AlwaysStoppedAnimation(AppColors.primary),
                ),
              )
            else
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondaryLight),
          ],
        ),
      ),
    );
  }

  String _subtitle(Habit h, HabitCategory c, DailyCompletion? comp) {
    if (h.hasTarget && h.targetValue != null) {
      if (comp != null) {
        return '${comp.progressValue} / ${h.targetValue} ${h.targetUnit ?? ''}';
      }
      return '${h.targetValue} ${h.targetUnit ?? ''} · ${c.label}';
    }
    return c.label;
  }
}
