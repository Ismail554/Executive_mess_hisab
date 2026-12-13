/// Converts digits between ASCII (`0-9`) and Bengali (`০-৯`) safely.
abstract final class BanglaNumerals {
  static const List<String> _bnDigits = <String>['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

  /// Converts ASCII digits in [input] to Bengali digits when [bangla] is true.
  static String format(Object input, {bool bangla = true}) {
    final raw = input.toString();
    if (!bangla) return toAsciiDigits(raw);

    final buffer = StringBuffer();
    for (final rune in raw.runes) {
      if (rune >= 0x30 && rune <= 0x39) {
        buffer.write(_bnDigits[rune - 0x30]);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// Normalizes Bengali digits (`০-৯`) in numeric input into ASCII (`0-9`).
  static String toAsciiDigits(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x09E6 && rune <= 0x09EF) {
        buffer.writeCharCode(0x30 + (rune - 0x09E6));
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }
}
