import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/daily_quotes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../providers/completion_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/habit_featured_card.dart';
import '../../widgets/habit_mini_tile.dart';
import '../../widgets/progress_ring.dart';
import '../habit/add_habit_screen.dart';
import 'all_completed_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 800));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _onTap(String habitId) async {
    final completion = await ref.read(todayProvider.notifier).tap(habitId);
    if (completion == null) return;
    if (completion.isFullyCompleted) _confetti.play();

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        content: Text(
          completion.isFullyCompleted
              ? 'Selesai! 🎉'
              : 'Check-in tercatat',
        ),
        action: SnackBarAction(
          label: 'URUNGKAN',
          onPressed: () => ref.read(todayProvider.notifier).undo(habitId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProfileProvider);
    final today = ref.watch(todayProvider);
    final theme = Theme.of(context);
    final name = user?.name ?? 'Sahabat';
    final quote = DailyQuotes.forDate(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Empty state
            if (today.total == 0)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.rocket_launch_rounded,
                          size: 96,
                          color: AppColors.primary.withValues(alpha: 0.7)),
                      const SizedBox(height: 24),
                      const Text('Belum ada habit',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text(
                        'Tekan tombol + di bawah untuk menambah habit',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondaryLight),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const AddHabitScreen()),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Tambah Habit'),
                      ),
                    ],
                  ),
                ),
              )
            else
              CustomScrollView(
                slivers: [
                  // Header: ROUTINE logo + stats icon
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ROUTINE',
                            style: AppTheme.brandLogoStyle(
                              color: AppColors.primaryDark,
                              size: 20,
                            ),
                          ),
                          Icon(
                            Icons.auto_graph_rounded,
                            color: AppColors.primary.withValues(alpha: 0.7),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Greeting + progress ring
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppDateUtils.formatFullID(DateTime.now())
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Halo, $name',
                                  style: theme.textTheme.displaySmall
                                      ?.copyWith(height: 1.1),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          ProgressRing(
                            progress: today.progress,
                            size: 64,
                            strokeWidth: 5,
                            color: AppColors.primary,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.12),
                            child: Text(
                              '${(today.progress * 100).toInt()}%',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Quote
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      child: Text(
                        '"${quote['text']}"',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondaryLight,
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                  // Featured card / All completed
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: today.allDone
                          ? AllCompletedView(
                              total: today.total,
                              onSeeRekap: () {},
                            )
                          : HabitFeaturedCard(
                              habit: today.featured!,
                              completion: today
                                  .completions[today.featured!.id],
                              onTap: () => _onTap(today.featured!.id),
                            ),
                    ),
                  ),
                  // "Langkah Selanjutnya" section
                  if (!today.allDone && today.pending.length > 1)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                        child: Text(
                          'Langkah Selanjutnya',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  // Mini tiles
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList.builder(
                      itemCount: today.pending.length > 1
                          ? today.pending.length - 1 + today.doneCount
                          : today.doneCount,
                      itemBuilder: (_, i) {
                        final List others = [
                          ...today.pending.skip(1),
                          ...today.done,
                        ];
                        if (i >= others.length) return null;
                        final h = others[i];
                        return HabitMiniTile(
                          habit: h,
                          completion: today.completions[h.id],
                          onTap: () => _onTap(h.id),
                        );
                      },
                    ),
                  ),
                  // Footer counter
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                '${today.doneCount} dari ${today.total} habit hari ini',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            // Confetti overlay
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 25,
                maxBlastForce: 16,
                minBlastForce: 8,
                emissionFrequency: 0.05,
                gravity: 0.25,
                shouldLoop: false,
                colors: const [
                  AppColors.primary,
                  AppColors.primaryMid,
                  AppColors.primaryLight,
                  Color(0xFFFFC83D),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 250.ms);
  }
}
