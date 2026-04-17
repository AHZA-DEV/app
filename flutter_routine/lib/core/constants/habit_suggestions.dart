import 'habit_categories.dart';

class HabitSuggestion {
  final String name;
  final String iconKey;
  final int colorIndex; // index dari AppColors.habitColors
  final HabitCategory category;
  final String? description;

  const HabitSuggestion({
    required this.name,
    required this.iconKey,
    required this.colorIndex,
    required this.category,
    this.description,
  });
}

class HabitSuggestions {
  HabitSuggestions._();

  static const List<HabitSuggestion> all = [
    HabitSuggestion(
      name: 'Olahraga 30 Menit',
      iconKey: 'run',
      colorIndex: 0,
      category: HabitCategory.kesehatan,
      description: 'Jaga tubuh tetap aktif setiap hari',
    ),
    HabitSuggestion(
      name: 'Minum Air 8 Gelas',
      iconKey: 'water',
      colorIndex: 1,
      category: HabitCategory.kesehatan,
      description: 'Hidrasi untuk tubuh yang sehat',
    ),
    HabitSuggestion(
      name: 'Meditasi 10 Menit',
      iconKey: 'meditation',
      colorIndex: 4,
      category: HabitCategory.mindfulness,
      description: 'Tenangkan pikiran, temukan fokus',
    ),
    HabitSuggestion(
      name: 'Baca Buku',
      iconKey: 'book',
      colorIndex: 2,
      category: HabitCategory.produktivitas,
      description: 'Minimal 10 halaman per hari',
    ),
    HabitSuggestion(
      name: 'Tidur Tepat Waktu',
      iconKey: 'sleep',
      colorIndex: 8,
      category: HabitCategory.kesehatan,
      description: 'Sebelum jam 23:00',
    ),
    HabitSuggestion(
      name: 'Makan Sehat',
      iconKey: 'food',
      colorIndex: 10,
      category: HabitCategory.kesehatan,
      description: 'Sayur & protein di setiap makan',
    ),
    HabitSuggestion(
      name: 'Jalan Pagi',
      iconKey: 'walk',
      colorIndex: 6,
      category: HabitCategory.kesehatan,
    ),
    HabitSuggestion(
      name: 'Belajar Sesuatu Baru',
      iconKey: 'study',
      colorIndex: 9,
      category: HabitCategory.produktivitas,
    ),
    HabitSuggestion(
      name: 'Menulis Jurnal',
      iconKey: 'journal',
      colorIndex: 5,
      category: HabitCategory.mindfulness,
    ),
    HabitSuggestion(
      name: 'Yoga',
      iconKey: 'yoga',
      colorIndex: 11,
      category: HabitCategory.kesehatan,
    ),
    HabitSuggestion(
      name: 'Menabung',
      iconKey: 'money',
      colorIndex: 7,
      category: HabitCategory.keuangan,
    ),
    HabitSuggestion(
      name: 'Bersyukur',
      iconKey: 'heart',
      colorIndex: 5,
      category: HabitCategory.mindfulness,
    ),
  ];
}
