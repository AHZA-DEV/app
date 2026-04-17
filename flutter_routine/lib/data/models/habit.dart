import 'package:hive/hive.dart';

/// Model Habit dengan dukungan HYBRID tracking:
/// - Binary (default): cukup 1 tap fingerprint per hari untuk "selesai".
/// - Target-based: setiap tap naikkan counter. Selesai jika counter >= target.
class Habit {
  final String id;
  String name;
  String iconKey;
  int colorIndex; // legacy, tidak dipakai di UI monokromatik
  String category;
  String? description;
  bool isActive;

  // Target (opsional)
  bool hasTarget;
  int? targetValue; // 8 gelas, 30 menit, dll
  String? targetUnit; // 'gelas', 'menit', 'halaman', 'kali', 'ml'
  int incrementStep; // berapa nilai ditambah per 1 tap fingerprint (default 1)

  DateTime createdAt;
  DateTime updatedAt;

  Habit({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorIndex,
    required this.category,
    this.description,
    this.isActive = true,
    this.hasTarget = false,
    this.targetValue,
    this.targetUnit,
    this.incrementStep = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  Habit copyWith({
    String? name,
    String? iconKey,
    int? colorIndex,
    String? category,
    String? description,
    bool? isActive,
    bool? hasTarget,
    int? targetValue,
    String? targetUnit,
    int? incrementStep,
    DateTime? updatedAt,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorIndex: colorIndex ?? this.colorIndex,
      category: category ?? this.category,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      hasTarget: hasTarget ?? this.hasTarget,
      targetValue: targetValue ?? this.targetValue,
      targetUnit: targetUnit ?? this.targetUnit,
      incrementStep: incrementStep ?? this.incrementStep,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  String get targetLabel {
    if (!hasTarget || targetValue == null) return '';
    final unit = targetUnit ?? '';
    return 'Target: $targetValue $unit'.trim();
  }
}

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 11; // bumped dari 1 ke 11 karena schema baru

  @override
  Habit read(BinaryReader reader) {
    final id = reader.readString();
    final name = reader.readString();
    final iconKey = reader.readString();
    final colorIndex = reader.readInt();
    final category = reader.readString();
    final hasDesc = reader.readBool();
    final description = hasDesc ? reader.readString() : null;
    final isActive = reader.readBool();
    final hasTarget = reader.readBool();
    final hasTargetValue = reader.readBool();
    final targetValue = hasTargetValue ? reader.readInt() : null;
    final hasTargetUnit = reader.readBool();
    final targetUnit = hasTargetUnit ? reader.readString() : null;
    final incrementStep = reader.readInt();
    final createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final updatedAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    return Habit(
      id: id,
      name: name,
      iconKey: iconKey,
      colorIndex: colorIndex,
      category: category,
      description: description,
      isActive: isActive,
      hasTarget: hasTarget,
      targetValue: targetValue,
      targetUnit: targetUnit,
      incrementStep: incrementStep,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.iconKey);
    writer.writeInt(obj.colorIndex);
    writer.writeString(obj.category);
    writer.writeBool(obj.description != null);
    if (obj.description != null) writer.writeString(obj.description!);
    writer.writeBool(obj.isActive);
    writer.writeBool(obj.hasTarget);
    writer.writeBool(obj.targetValue != null);
    if (obj.targetValue != null) writer.writeInt(obj.targetValue!);
    writer.writeBool(obj.targetUnit != null);
    if (obj.targetUnit != null) writer.writeString(obj.targetUnit!);
    writer.writeInt(obj.incrementStep);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
  }
}
