import 'package:flutter_test/flutter_test.dart';
import 'package:messmanager/core/formatting/bangla_numerals.dart';

void main() {
  group('BanglaNumerals', () {
    test('converts ASCII digits to Bengali numerals when bangla is true', () {
      expect(BanglaNumerals.format('1250'), '১২৫০');
      expect(BanglaNumerals.format('৳ 1,25,000.50'), '৳ ১,২৫,০০০.৫০');
    });

    test('normalizes Bengali digits to ASCII when bangla is false', () {
      expect(BanglaNumerals.format('০১৭১১০০০০০০', bangla: false), '01711000000');
      expect(BanglaNumerals.toAsciiDigits('৫০০.২৫'), '500.25');
    });
  });
}
