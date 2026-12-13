import '../formatting/bangla_numerals.dart';
import '../formatting/bdt_money_formatter.dart';

/// Centralized form validators returning localization keys when invalid.
abstract final class Validators {
  static final RegExp _bdPhoneRegex = RegExp(r'^01[3-9]\d{8}$');
  static final RegExp _emailRegex = RegExp(r'^[\w.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$');

  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'validation.required';
    }
    return null;
  }

  static String? bdPhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'validation.required';
    final normalized = BanglaNumerals.toAsciiDigits(value).replaceAll(RegExp(r'[\s\-]'), '');
    if (!_bdPhoneRegex.hasMatch(normalized)) {
      return 'validation.invalid_phone';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'validation.required';
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'validation.invalid_email';
    }
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) return 'validation.required';
    if (value.length < minLength) {
      return 'validation.password_short';
    }
    return null;
  }

  static String? positiveAmount(String? value) {
    if (value == null || value.trim().isEmpty) return 'validation.required';
    final minor = BdtMoneyFormatter.parseToMinor(value);
    if (minor == null || minor <= 0) {
      return 'validation.invalid_amount';
    }
    return null;
  }
}
