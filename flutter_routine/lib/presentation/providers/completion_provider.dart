import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/daily_completion.dart';
import '../../data/models/habit.dart';
import '../../data/models/user_streak.dart';
import '../../data/repositories/completion_repository.dart';
import '../../data/services/hive_service.dart';
import '../../core/utils/date_utils.dart';
import 'habit_provider.dart';

final completionRepositoryProvider = Provider<CompletionRepository>((ref) {
  final habitRepo = ref.watch(habitRepositoryProvider);
  return CompletionRepository(HiveService.instance, habitRepo);
});

/// State untuk presensi hari ini.
class TodayState {
  final List<Habit> allHabits;
  final Set<String> completedIds;

  const TodayState({required this.allHabits, required this.completedIds});

  List<Habit> get pending =>
      allHabits.where((h) => !completedIds.contains(h.id)).toList();

  int get total => allHabits.length;
  int get done => completedIds.length;
  double get progress => total == 0 ? 0 : done / total;
  bool get allDone => total > 0 && done == total;
}

class TodayNotifier extends StateNotifier<TodayState> {
  TodayNotifier(this._completionRepo, List<Habit> habits)
      : super(_build(_completionRepo, habits));

  final CompletionRepository _completionRepo;

  static TodayState _build(CompletionRepository repo, List<Habit> habits) {
    final today = DateTime.now();
    final completions = repo.getByDate(today);
    return TodayState(
      allHabits: habits,
      completedIds: completions.map((c) => c.habitId).toSet(),
    );
  }

  void refresh(List<Habit> habits) {
    state = _build(_completionRepo, habits);
  }

  Future<DailyCompletion?> markDone(String habitId) async {
    final completion =
        await _completionRepo.markCompleted(habitId: habitId, date: DateTime.now());
    if (completion != null) {
      state = TodayState(
        allHabits: state.allHabits,
        completedIds: {...state.completedIds, habitId},
      );
    }
    return completion;
  }

  Future<void> undo(String habitId) async {
    await _completionRepo.unmark(habitId: habitId, date: DateTime.now());
    state = TodayState(
      allHabits: state.allHabits,
      completedIds: state.completedIds.where((id) => id != habitId).toSet(),
    );
  }
}

final todayProvider =
    StateNotifierProvider<TodayNotifier, TodayState>((ref) {
  final repo = ref.watch(completionRepositoryProvider);
  final habits = ref.watch(habitListProvider);
  final notifier = TodayNotifier(repo, habits);
  // Sync with habit list changes
  ref.listen(habitListProvider, (_, next) => notifier.refresh(next));
  return notifier;
});

/// Provider untuk streak & statistik.
final streakProvider = Provider<UserStreak>((ref) {
  final repo = ref.watch(completionRepositoryProvider);
  // Watch today & habits agar recompute saat berubah
  ref.watch(todayProvider);
  ref.watch(habitListProvider);
  return repo.calculateStreak();
});

/// Map dateKey -> jumlah completion (buat heatmap & kalender).
final completionsHeatmapProvider = Provider<Map<String, int>>((ref) {
  final repo = ref.watch(completionRepositoryProvider);
  ref.watch(todayProvider);
  return repo.completionCountByDate();
});

/// Completion pada bulan tertentu (dipakai rekap).
final monthCompletionsProvider =
    Provider.family<List<DailyCompletion>, DateTime>((ref, month) {
  final repo = ref.watch(completionRepositoryProvider);
  ref.watch(todayProvider);
  return repo.getByMonth(month.year, month.month);
});

/// Completion pada tanggal tertentu (daily detail).
final dateCompletionsProvider =
    Provider.family<List<DailyCompletion>, DateTime>((ref, date) {
  final repo = ref.watch(completionRepositoryProvider);
  ref.watch(todayProvider);
  return repo.getByDate(AppDateUtils.dateOnly(date));
});
