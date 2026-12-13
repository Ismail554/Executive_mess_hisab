import 'bangla_numerals.dart';

/// Exact BDT currency formatter backed by integer minor units (`poysha`).
///
/// Stores and formats money in integer minor units (`125000` -> `৳ ১,২৫০`)
/// to prevent binary floating-point rounding drift.
abstract final class BdtMoneyFormatter {
  static String formatMinor(
    int amountMinor, {
    bool banglaDigits = true,
    bool showZeroPoysha = false,
  }) {
    final isNegative = amountMinor < 0;
    final absMinor = amountMinor.abs();
    final taka = absMinor ~/ 100;
    final poysha = absMinor % 100;

    final groupedTaka = _formatSouthAsianGrouping(taka);
    final poyshaPart = (poysha > 0 || showZeroPoysha) ? '.${poysha.toString().padLeft(2, '0')}' : '';
    final asciiFormatted = '${isNegative ? '-' : ''}৳ $groupedTaka$poyshaPart';

    return BanglaNumerals.format(asciiFormatted, bangla: banglaDigits);
  }

  /// Parses user-entered Taka strings (ASCII or Bengali digits) into integer `poysha`.
  /// Returns `null` if the input is empty or not a valid non-negative decimal.
  static int? parseToMinor(String input) {
    final normalized = BanglaNumerals.toAsciiDigits(input).replaceAll(',', '').replaceAll('৳', '').trim();
    if (normalized.isEmpty) return null;

    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(normalized);
    if (match == null) return null;

    final taka = int.tryParse(match.group(1)!);
    if (taka == null) return null;

    final rawPoysha = match.group(2) ?? '';
    final poysha = rawPoysha.isEmpty ? 0 : int.parse(rawPoysha.padRight(2, '0'));
    return taka * 100 + poysha;
  }

  /// South-Asian grouping (`1,25,000` for 1.25 lakh).
  static String _formatSouthAsianGrouping(int value) {
    final digits = value.toString();
    if (digits.length <= 3) return digits;

    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) {
      groups.insert(0, rest);
    }
    return '${groups.join(',')},$lastThree';
  }
}
