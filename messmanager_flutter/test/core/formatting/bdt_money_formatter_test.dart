import 'package:flutter_test/flutter_test.dart';
import 'package:messmanager/core/formatting/bdt_money_formatter.dart';

void main() {
  group('BdtMoneyFormatter', () {
    test('formats zero, positive, and crore minor units with South-Asian grouping', () {
      expect(BdtMoneyFormatter.formatMinor(0, banglaDigits: false), '৳ 0');
      expect(BdtMoneyFormatter.formatMinor(125000, banglaDigits: false), '৳ 1,250');
      expect(BdtMoneyFormatter.formatMinor(12500000, banglaDigits: true), '৳ ১,২৫,০০০');
      expect(BdtMoneyFormatter.formatMinor(125050, banglaDigits: true), '৳ ১,২৫০.৫০');
      expect(BdtMoneyFormatter.formatMinor(1000000000, banglaDigits: true), '৳ ১,০০,০০,০০০');
      expect(BdtMoneyFormatter.formatMinor(1000000000, banglaDigits: false), '৳ 1,00,00,000');
    });

    test('formats negative balances and optional zero poysha', () {
      expect(BdtMoneyFormatter.formatMinor(-50000, banglaDigits: false), '-৳ 500');
      expect(BdtMoneyFormatter.formatMinor(50000, banglaDigits: false, showZeroPoysha: true), '৳ 500.00');
      expect(BdtMoneyFormatter.formatMinor(50, banglaDigits: false), '৳ 0.50');
      expect(BdtMoneyFormatter.formatMinor(5, banglaDigits: true), '৳ ০.০৫');
    });

    test('parses ASCII and Bengali Taka inputs including 0.50/0.05 poysha and rejects invalid strings', () {
      expect(BdtMoneyFormatter.parseToMinor('1250'), 125000);
      expect(BdtMoneyFormatter.parseToMinor('১,২৫০.৫'), 125050);
      expect(BdtMoneyFormatter.parseToMinor('৳ 500.25'), 50025);
      expect(BdtMoneyFormatter.parseToMinor('0.50'), 50);
      expect(BdtMoneyFormatter.parseToMinor('0.05'), 5);
      expect(BdtMoneyFormatter.parseToMinor('০.৫০'), 50);
      expect(BdtMoneyFormatter.parseToMinor('০.০৫'), 5);
      expect(BdtMoneyFormatter.parseToMinor('১২.৩৪৫'), isNull);
      expect(BdtMoneyFormatter.parseToMinor('১২ক'), isNull);
      expect(BdtMoneyFormatter.parseToMinor('-৫০'), isNull);
      expect(BdtMoneyFormatter.parseToMinor('abc'), isNull);
      expect(BdtMoneyFormatter.parseToMinor('   '), isNull);
    });
  });
}
