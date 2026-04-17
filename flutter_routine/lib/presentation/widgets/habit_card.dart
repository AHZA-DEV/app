import 'package:flutter/material.dart';

import '../../core/constants/habit_categories.dart';
import '../../core/constants/habit_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/habit.dart';
import 'fingerprint_button.dart';

/// Card presensi habit – background berwarna sesuai habit, dengan tombol sidik jari besar.
class HabitPresensiCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onDone;

  const HabitPresensiCard({
    super.key,
    required this.habit,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.habitColors[habit.colorIndex % AppColors.habitColors.length];
    final category = HabitCategory.fromName(habit.category);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.78)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: category chip
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(category.emoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      category.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Icon
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(
              HabitIcons.get(habit.iconKey),
              size: 48,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          // Name
          Text(
            habit.name,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.15,
            ),
          ),
          if (habit.description != null && habit.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              habit.description!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.85),
                height: 1.4,
              ),
            ),
          ],
          const Spacer(),
          // Fingerprint button
          Center(
            child: FingerprintButton(
              color: Colors.white,
              onPressed: onDone,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
