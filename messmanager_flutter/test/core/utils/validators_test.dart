import 'package:flutter_test/flutter_test.dart';
import 'package:messmanager/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('bdPhone accepts ASCII, Bengali, and whitespace-trimmed numbers; rejects invalid digits', () {
      expect(Validators.bdPhone('01711223344'), isNull);
      expect(Validators.bdPhone('০১৭১১২২৩৩৪৪'), isNull);
      expect(Validators.bdPhone('  01711223344  '), isNull);
      expect(Validators.bdPhone(' 017-1122-3344 '), isNull);
      expect(Validators.bdPhone('  ০১৭১১-২২৩৩৪৪  '), isNull);
      expect(Validators.bdPhone('01211223344'), 'validation.invalid_phone');
      expect(Validators.bdPhone('০১২১১২২৩৩৪৪'), 'validation.invalid_phone');
      expect(Validators.bdPhone('০১৭১১২২৩৩৪'), 'validation.invalid_phone');
      expect(Validators.bdPhone('০১৭১১abc৩৪৪'), 'validation.invalid_phone');
      expect(Validators.bdPhone('   '), 'validation.required');
      expect(Validators.bdPhone(''), 'validation.required');
    });

    test('email validates format', () {
      expect(Validators.email('member@mess.local'), isNull);
      expect(Validators.email('bad-email'), 'validation.invalid_email');
    });

    test('password enforces minimum length', () {
      expect(Validators.password('secret1'), isNull);
      expect(Validators.password('123'), 'validation.password_short');
    });

    test('positiveAmount validates Bengali, ASCII, poysha, and rejects invalid Bangla digits', () {
      expect(Validators.positiveAmount('৫০০'), isNull);
      expect(Validators.positiveAmount('0.50'), isNull);
      expect(Validators.positiveAmount('০.০৫'), isNull);
      expect(Validators.positiveAmount('0'), 'validation.invalid_amount');
      expect(Validators.positiveAmount('০'), 'validation.invalid_amount');
      expect(Validators.positiveAmount('-50'), 'validation.invalid_amount');
      expect(Validators.positiveAmount('-৫০০'), 'validation.invalid_amount');
      expect(Validators.positiveAmount('৫০০.১২৩'), 'validation.invalid_amount');
      expect(Validators.positiveAmount('৫০ক'), 'validation.invalid_amount');
    });
  });
}
