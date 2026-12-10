import '../constants/tamil_constants.dart';

class DateFormatters {
  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatGregorianLong(DateTime date, bool isTamil) {
    final month = isTamil
        ? TamilConstants.gregorianMonthsTa[date.month - 1]
        : TamilConstants.gregorianMonthsEn[date.month - 1];
    final weekday = isTamil
        ? TamilConstants.weekdaysFullTa[date.weekday % 7]
        : TamilConstants.weekdaysFullEn[date.weekday % 7];
    return '${date.day} $month ${date.year} • $weekday';
  }

  static String formatGregorianShort(DateTime date, bool isTamil) {
    final month = isTamil
        ? TamilConstants.gregorianMonthsTa[date.month - 1]
        : TamilConstants.gregorianMonthsEn[date.month - 1].substring(0, 3);
    return '${date.day} $month ${date.year}';
  }

  static String formatTime12Hour(double hoursLocal) {
    var h = hoursLocal;
    while (h < 0) {
      h += 24.0;
    }
    while (h >= 24.0) {
      h -= 24.0;
    }
    final totalMinutes = (h * 60).round() % (24 * 60);
    final hour24 = totalMinutes ~/ 60;
    final minute = totalMinutes % 60;
    final suffix = hour24 >= 12 ? 'PM' : 'AM';
    var hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;
    return '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $suffix';
  }

  static String formatTimeRange(double startHours, double endHours) {
    return '${formatTime12Hour(startHours)} - ${formatTime12Hour(endHours)}';
  }
}
