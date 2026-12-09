import 'package:intl/intl.dart';

class DateHelper {
  DateHelper._();

  static String toDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String todayKey() => toDateKey(DateTime.now());

  static DateTime fromDateKey(String dateKey) {
    final parts = dateKey.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Ex.: "Hoje, 08 Dez" / "Today, Dec 08" / "Hoy, 08 Dic"
  static String formatTodayHeader(
    DateTime date,
    String localeCode,
    String todayPrefix,
  ) {
    final pattern = localeCode == 'en' ? 'MMM dd' : 'dd MMM';
    final formatted = DateFormat(pattern, localeCode).format(date);
    final capitalized = formatted
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
    return '$todayPrefix, $capitalized';
  }

  static String formatShortDate(DateTime date, String localeCode) {
    final pattern = localeCode == 'en' ? 'MMM dd' : 'dd MMM';
    final formatted = DateFormat(pattern, localeCode).format(date);
    return formatted
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static String formatWeekdayShort(DateTime date, String localeCode) {
    final raw = DateFormat('E', localeCode).format(date).replaceAll('.', '');
    if (raw.isEmpty) return raw;
    return '${raw[0].toUpperCase()}${raw.substring(1, raw.length >= 3 ? 3 : raw.length)}';
  }

  static String formatTime24h(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatMinutesOfDay(int totalMinutes) {
    final normalized = totalMinutes.clamp(0, 1439);
    final h = (normalized ~/ 60).toString().padLeft(2, '0');
    final m = (normalized % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatNumber(int value, String localeCode) {
    return NumberFormat.decimalPattern(localeCode).format(value);
  }
}
