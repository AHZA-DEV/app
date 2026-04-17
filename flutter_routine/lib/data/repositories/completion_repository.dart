import 'package:uuid/uuid.dart';

import '../../core/utils/date_utils.dart';
import '../models/daily_completion.dart';
import '../models/user_streak.dart';
import '../services/hive_service.dart';
import 'habit_repository.dart';

class CompletionRepository {
  CompletionRepository(this._hive, this._habitRepo);
  final HiveService _hive;
  final HabitRepository _habitRepo;
  final _uuid = const Uuid();

  String _key(String habitId, DateTime date) =>
      '${habitId}_${AppDateUtils.dateKey(date)}';

  bool isCompletedOn(String habitId, DateTime date) {
    return _hive.completions.containsKey(_key(habitId, date));
  }

  /// Presensi 1 habit untuk tanggal tertentu.
  /// Return null jika sudah presensi sebelumnya.
  Future<DailyCompletion?> markCompleted({
    required String habitId,
    required DateTime date,
  }) async {
    final key = _key(habitId, date);
    if (_hive.completions.containsKey(key)) return null;

    final completion = DailyCompletion(
      id: _uuid.v4(),
      habitId: habitId,
      dateKey: AppDateUtils.dateKey(date),
      completionDate: AppDateUtils.dateOnly(date),
      completedAt: DateTime.now(),
    );
    await _hive.completions.put(key, completion);
    return completion;
  }

  /// Batalkan presensi (untuk fitur Undo).
  Future<void> unmark({
    required String habitId,
    required DateTime date,
  }) async {
    await _hive.completions.delete(_key(habitId, date));
  }

  /// Semua completion untuk tanggal tertentu.
  List<DailyCompletion> getByDate(DateTime date) {
    final key = AppDateUtils.dateKey(date);
    return _hive.completions.values.where((c) => c.dateKey == key).toList();
  }

  /// Semua completion dalam range (inklusif).
  List<DailyCompletion> getInRange(DateTime start, DateTime end) {
    final s = AppDateUtils.dateOnly(start);
    final e = AppDateUtils.dateOnly(end);
    return _hive.completions.values
        .where((c) =>
            !c.completionDate.isBefore(s) && !c.completionDate.isAfter(e))
        .toList();
  }

  /// Semua completion di 1 bulan.
  List<DailyCompletion> getByMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    return getInRange(start, end);
  }

  /// Map tanggal -> jumlah habit yang completed.
  Map<String, int> completionCountByDate({DateTime? from, DateTime? to}) {
    final map = <String, int>{};
    Iterable<DailyCompletion> source = _hive.completions.values;
    if (from != null && to != null) {
      final s = AppDateUtils.dateOnly(from);
      final e = AppDateUtils.dateOnly(to);
      source = source.where((c) =>
          !c.completionDate.isBefore(s) && !c.completionDate.isAfter(e));
    }
    for (final c in source) {
      map[c.dateKey] = (map[c.dateKey] ?? 0) + 1;
    }
    return map;
  }

  /// Hitung streak berdasarkan hari "perfect" (semua habit aktif selesai).
  UserStreak calculateStreak() {
    final habits = _habitRepo.getAll();
    if (habits.isEmpty) return UserStreak.empty();

    final totalHabits = habits.length;
    final all = _hive.completions.values.toList();
    final totalCompletions = all.length;

    // Group by date
    final byDate = <String, int>{};
    for (final c in all) {
      byDate[c.dateKey] = (byDate[c.dateKey] ?? 0) + 1;
    }

    final totalActiveDays = byDate.keys.length;

    // Hari "perfect" = jumlah completion pada hari itu >= jumlah habit aktif
    // (kita pakai jumlah habit saat ini sebagai proxy; v1.0 sederhana)
    final perfectDates = <DateTime>[];
    for (final entry in byDate.entries) {
      if (entry.value >= totalHabits) {
        final parts = entry.key.split('-');
        perfectDates.add(DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        ));
      }
    }
    perfectDates.sort();

    // Longest streak dari perfectDates
    int longest = 0;
    int run = 0;
    DateTime? prev;
    for (final d in perfectDates) {
      if (prev != null && d.difference(prev).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > longest) longest = run;
      prev = d;
    }

    // Current streak: hitung mundur dari hari ini / kemarin
    int current = 0;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final perfectSet = perfectDates.map((d) => AppDateUtils.dateKey(d)).toSet();

    var cursor = today;
    if (!perfectSet.contains(AppDateUtils.dateKey(cursor))) {
      // Kalau hari ini belum perfect, mulai dari kemarin
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (perfectSet.contains(AppDateUtils.dateKey(cursor))) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    DateTime? lastDate;
    if (all.isNotEmpty) {
      all.sort((a, b) => b.completedAt.compareTo(a.completedAt));
      lastDate = all.first.completedAt;
    }

    return UserStreak(
      currentStreak: current,
      longestStreak: longest,
      lastCompletedDate: lastDate,
      totalCompletions: totalCompletions,
      totalActiveDays: totalActiveDays,
    );
  }
}
