import 'package:intl/intl.dart';

/// Format tanggal dalam Bahasa Indonesia (butuh initializeDateFormatting).
class DateFormatter {
  DateFormatter._();

  static const String _locale = 'id_ID';

  /// 1 Desember 2026
  static String full(DateTime d) => DateFormat('d MMMM y', _locale).format(d);

  /// 1 Des 2026
  static String short(DateTime d) => DateFormat('d MMM y', _locale).format(d);

  /// Selasa, 1 Desember 2026
  static String withWeekday(DateTime d) =>
      DateFormat('EEEE, d MMMM y', _locale).format(d);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Label grup untuk daftar transaksi.
  static String groupLabel(DateTime d) {
    final now = DateTime.now();
    if (isSameDay(d, now)) return 'Hari Ini';
    if (isSameDay(d, now.subtract(const Duration(days: 1)))) return 'Kemarin';
    return 'Sebelumnya';
  }

  static String greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }
}
