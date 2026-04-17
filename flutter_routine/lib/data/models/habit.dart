import 'package:hive/hive.dart';

/// Model Habit – disimpan di Hive box 'habits'.
/// Menggunakan manual TypeAdapter agar tidak butuh build_runner / code gen.
class Habit {
  final String id;
  String name;
  String iconKey;
  int colorIndex;
  String category;
  String? description;
  bool isActive;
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
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 1;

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
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
  }
}
