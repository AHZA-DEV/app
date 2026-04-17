import 'package:hive/hive.dart';

/// Catatan presensi untuk 1 habit di 1 tanggal.
/// Key di Hive box 'completions' = '<habitId>_<yyyy-MM-dd>' agar cepat cek duplikat.
class DailyCompletion {
  final String id;
  final String habitId;
  final String dateKey; // yyyy-MM-dd
  final DateTime completionDate;
  final DateTime completedAt;

  DailyCompletion({
    required this.id,
    required this.habitId,
    required this.dateKey,
    required this.completionDate,
    required this.completedAt,
  });
}

class DailyCompletionAdapter extends TypeAdapter<DailyCompletion> {
  @override
  final int typeId = 2;

  @override
  DailyCompletion read(BinaryReader reader) {
    return DailyCompletion(
      id: reader.readString(),
      habitId: reader.readString(),
      dateKey: reader.readString(),
      completionDate: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      completedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, DailyCompletion obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.habitId);
    writer.writeString(obj.dateKey);
    writer.writeInt(obj.completionDate.millisecondsSinceEpoch);
    writer.writeInt(obj.completedAt.millisecondsSinceEpoch);
  }
}
