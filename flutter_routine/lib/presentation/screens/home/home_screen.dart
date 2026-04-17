import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/habit.dart';
import '../../providers/completion_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/habit_card.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/quote_card.dart';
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
    _confetti = ConfettiController(duration: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _onPresensi(String habitId) async {
    final notifier = ref.read(todayProvider.notifier);
    final completion = await notifier.markDone(habitId);
    if (completion == null) return;
    _confetti.play();

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        content: const Text('Presensi berhasil!'),
        action: SnackBarAction(
          label: 'URUNGKAN',
          onPressed: () {
            ref.read(todayProvider.notifier).undo(habitId);
          },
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

    // Jika semua habit sudah selesai, tampilkan layar selamat
    if (today.total == 0) {
      return _EmptyState();
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${AppDateUtils.greetingByHour()}, $name 👋',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppDateUtils.formatFullID(DateTime.now()),
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.textTheme.bodyMedium?.color
                                    ?.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ProgressRing(
                        progress: today.progress,
                        size: 58,
                        strokeWidth: 5,
                        color: AppColors.primary,
                        backgroundColor: theme.colorScheme.surface,
                        child: Text(
                          '${today.done}/${today.total}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Quote
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                  child: const QuoteCard(),
                ),
                // Card stack area
                Expanded(
                  child: today.allDone
                      ? AllCompletedView(
                          total: today.total,
                          onSeeRekap: () {
                            // Nav handled via bottom bar – for simplicity, just dismiss
                          },
                        )
                      : _CardStack(
                          pending: today.pending,
                          onDone: _onPresensi,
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
                numberOfParticles: 30,
                maxBlastForce: 18,
                minBlastForce: 8,
                emissionFrequency: 0.05,
                gravity: 0.25,
                shouldLoop: false,
                colors: const [
                  AppColors.primary,
                  AppColors.accentBlue,
                  AppColors.accentOrange,
                  Colors.pinkAccent,
                  Colors.amber,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardStack extends StatelessWidget {
  final List<Habit> pending;
  final Function(String) onDone;
  const _CardStack({
    required this.pending,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    if (pending.isEmpty) return const SizedBox.shrink();

    // Tampilkan card teratas + preview card berikutnya di belakang
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Preview card di belakang (jika ada)
          if (pending.length > 1)
            Positioned(
              top: 14,
              left: 24,
              right: 24,
              bottom: 24,
              child: Opacity(
                opacity: 0.4,
                child: Transform.scale(
                  scale: 0.95,
                  child: IgnorePointer(
                    child: HabitPresensiCard(
                      habit: pending[1],
                      onDone: () {},
                    ),
                  ),
                ),
              ),
            ),
          // Card depan - bisa di-swipe
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) {
              final slide = Tween<Offset>(
                begin: const Offset(-0.4, 0),
                end: Offset.zero,
              ).animate(anim);
              return SlideTransition(
                position: slide,
                child: FadeTransition(opacity: anim, child: child),
              );
            },
            child: Dismissible(
              key: ValueKey(pending.first.id),
              direction: DismissDirection.startToEnd,
              resizeDuration: const Duration(milliseconds: 200),
              onDismissed: (_) => onDone(pending.first.id),
              background: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(32),
                ),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 32),
                child: const Icon(Icons.check_circle_rounded,
                    color: AppColors.primary, size: 48),
              ),
              child: HabitPresensiCard(
                habit: pending.first,
                onDone: () => onDone(pending.first.id),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms);
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.rocket_launch_rounded,
                    size: 96,
                    color: AppColors.primary.withValues(alpha: 0.8)),
                const SizedBox(height: 24),
                const Text(
                  'Belum ada habit',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tambahkan habit pertamamu dengan tombol + di bawah',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
