// The same rules as on the server: EcoRider-website/api/application/libraries/Input_rules.php
// Each check returns the message for the user, or null when the value is fine.
import 'package:flutter/services.dart';

class Validators {
  Validators._();

  /// A profile can hold old values that do not fit today's rules. Only a new or changed value is checked.
  static String? ifChanged(
      String? value, String? stored, String? Function(String?) check) {
    final text = clean(value);
    return text.isNotEmpty && text == clean(stored) ? null : check(value);
  }

  /// Without spaces at the ends and without "null", which older versions stored for "nothing".
  static String clean(String? value) {
    final text = (value ?? '').trim();
    return text == 'null' ? '' : text;
  }

  /// 10 digits without +91, 0, spaces and hyphens; other texts give ''.
  static String mobileDigits(String? value) {
    final text = clean(value).replaceAll(RegExp(r'[\s().-]+'), '');
    return RegExp(r'^(?:\+?91|0)?([0-9]{10})$').firstMatch(text)?.group(1) ??
        '';
  }

  static String? name(String? value) {
    final text = clean(value);
    if (text.isEmpty) return 'Please enter the name';
    if (text.runes.length < 2 || text.runes.length > 50) {
      return 'The name must have 2 to 50 letters';
    }
    if (!RegExp(r"^[\p{L}\p{M}][\p{L}\p{M} .'’-]*$", unicode: true)
        .hasMatch(text)) {
      return 'Only letters, spaces, dots, hyphens and apostrophes';
    }
    return _englishLetters(text);
  }

  static String? mobile(String? value) {
    if (clean(value).isEmpty) return 'Please enter the mobile number';
    return RegExp(r'^[6-9]').hasMatch(mobileDigits(value))
        ? null
        : 'Please enter a valid 10 digit mobile number';
  }

  static String? email(String? value, {int max = 100}) {
    final text = clean(value);
    if (text.isEmpty) return 'Please enter the email address';
    if (text.length > max) return 'The email can have up to $max characters';
    final ok = RegExp(
            r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}$")
        .hasMatch(text);
    return ok &&
            !text.startsWith('.') &&
            !text.contains('..') &&
            !text.contains('.@')
        ? null
        : 'Please enter a valid email address';
  }

  static String? mobileOrEmail(String? value) =>
      mobile(value) == null || email(value) == null
          ? null
          : 'Please enter a valid mobile number or email';

  static String? otp(String? value, int length) =>
      RegExp('^[0-9]{$length}\$').hasMatch(clean(value))
          ? null
          : 'Please enter the $length digit OTP';

  /// Optional.
  static String? referralCode(String? value) =>
      RegExp(r'^[A-Za-z0-9_-]{0,11}$').hasMatch(clean(value))
          ? null
          : 'Please enter a valid referral code';

  static const int maxMessage = 250;

  // Names and addresses are stored in a form that keeps only western letters.
  static String? _englishLetters(String text) =>
      RegExp(r'[^\x00-\xFF\u2018\u2019\u201C\u201D\u2013\u2014\u2022\u2026\u20AC]')
              .hasMatch(text)
          ? 'Please write this in English letters'
          : null;

  // ---------------------------------------------------------------- while typing

  static List<TextInputFormatter> get nameInput => [
        FilteringTextInputFormatter.allow(
            RegExp(r"[\p{L}\p{M} .'’-]", unicode: true)),
        LengthLimitingTextInputFormatter(50),
      ];

  static List<TextInputFormatter> digits(int max) => [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(max),
      ];

  static List<TextInputFormatter> get mobileInput => [MobileInputFormatter()];

  static List<TextInputFormatter> limit(int max) =>
      [LengthLimitingTextInputFormatter(max)];
}

/// Keeps 10 digits. A pasted "+91 98765 43210" or "098765 43210" becomes the plain number.
class MobileInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (text.length > 10) {
      final number = Validators.mobileDigits(newValue.text);
      text = number.isNotEmpty ? number : text.substring(0, 10);
    }
    if (text == newValue.text) return newValue;
    return TextEditingValue(
        text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
