import 'bangla_numerals.dart';

/// Formats UTC instants into Asia/Dhaka (`UTC+06:00`) display strings.
abstract final class DhakaDateFormatter {
  static const Duration _dhakaOffset = Duration(hours: 6);
  static const List<String> _enMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static DateTime toDhaka(DateTime utcOrLocal) => utcOrLocal.toUtc().add(_dhakaOffset);

  static String formatDate(DateTime dateTime, {bool banglaDigits = true}) {
    final dhaka = toDhaka(dateTime);
    final day = dhaka.day.toString().padLeft(2, '0');
    final month = _enMonths[dhaka.month - 1];
    final formatted = '$day $month ${dhaka.year}';
    return BanglaNumerals.format(formatted, bangla: banglaDigits);
  }

  static String formatTime(DateTime dateTime, {bool banglaDigits = true}) {
    final dhaka = toDhaka(dateTime);
    final hour24 = dhaka.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = (hour24 % 12 == 0 ? 12 : hour24 % 12).toString().padLeft(2, '0');
    final minute = dhaka.minute.toString().padLeft(2, '0');
    return BanglaNumerals.format('$hour12:$minute $period', bangla: banglaDigits);
  }
}
