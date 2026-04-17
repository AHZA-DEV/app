import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  /// Normalisasi ke tanggal saja (jam 00:00).
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Key stabil untuk membandingkan tanggal (yyyy-MM-dd).
  static String dateKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String formatFullID(DateTime dt) {
    return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dt);
  }

  static String formatShortID(DateTime dt) {
    return DateFormat('d MMM yyyy', 'id_ID').format(dt);
  }

  static String formatMonthYear(DateTime dt) {
    return DateFormat('MMMM yyyy', 'id_ID').format(dt);
  }

  static int daysBetween(DateTime a, DateTime b) {
    final from = dateOnly(a);
    final to = dateOnly(b);
    return to.difference(from).inDays;
  }

  static String greetingByHour() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat Pagi';
    if (h < 15) return 'Selamat Siang';
    if (h < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }
}
