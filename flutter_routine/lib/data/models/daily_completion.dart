import 'package:hive/hive.dart';

/// Catatan presensi untuk 1 habit di 1 tanggal.
/// - Binary habit: cukup ada record = selesai.
/// - Target habit: [progressValue] menumpuk; selesai jika >= targetSnapshot.
class DailyCompletion {
  final String id;
  final String habitId;
  final String dateKey; // yyyy-MM-dd
  final DateTime completionDate;
  DateTime completedAt; // waktu tap terakhir
  int progressValue; // jumlah tap (binary=1) atau akumulasi (target)
  int? targetSnapshot; // snapshot target pada hari ini

  DailyCompletion({
    required this.id,
    required this.habitId,
    required this.dateKey,
    required this.completionDate,
    required this.completedAt,
    this.progressValue = 1,
    this.targetSnapshot,
  });

  bool get isFullyCompleted {
    if (targetSnapshot == null) return true; // binary
    return progressValue >= targetSnapshot!;
  }

  double get progressRatio {
    if (targetSnapshot == null) return 1.0;
    if (targetSnapshot == 0) return 0.0;
    return (progressValue / targetSnapshot!).clamp(0.0, 1.0);
  }
}

class DailyCompletionAdapter extends TypeAdapter<DailyCompletion> {
  @override
  final int typeId = 12; // bumped dari 2 ke 12

  @override
  DailyCompletion read(BinaryReader reader) {
    final id = reader.readString();
    final habitId = reader.readString();
    final dateKey = reader.readString();
    final completionDate = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final completedAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final progressValue = reader.readInt();
    final hasTarget = reader.readBool();
    final targetSnapshot = hasTarget ? reader.readInt() : null;
    return DailyCompletion(
      id: id,
      habitId: habitId,
      dateKey: dateKey,
      completionDate: completionDate,
      completedAt: completedAt,
      progressValue: progressValue,
      targetSnapshot: targetSnapshot,
    );
  }

  @override
  void write(BinaryWriter writer, DailyCompletion obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.habitId);
    writer.writeString(obj.dateKey);
    writer.writeInt(obj.completionDate.millisecondsSinceEpoch);
    writer.writeInt(obj.completedAt.millisecondsSinceEpoch);
    writer.writeInt(obj.progressValue);
    writer.writeBool(obj.targetSnapshot != null);
    if (obj.targetSnapshot != null) writer.writeInt(obj.targetSnapshot!);
  }
}
