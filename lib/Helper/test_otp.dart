import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The TEST OTP on the screen, while there is no SMS gateway. Off by default.
/// Only a debug or profile build made with --dart-define=TEST_OTP_KEY=... asks
/// for it, and only a test server that knows this key sends "test_otp".
/// A release build never sends the key and never shows a code.
class TestOtp {
  static String key =
      kReleaseMode ? '' : const String.fromEnvironment('TEST_OTP_KEY');
  static bool get enabled => !kReleaseMode && key.isNotEmpty;

  static final code = ValueNotifier<String?>(null);

  static const length = 6;

  /// Keeps the code of an "OTP sent" answer. Gives the answer back unchanged.
  static dynamic read(dynamic answer) {
    if (answer is Map && answer['resend_after'] != null) {
      code.value = enabled ? answer['test_otp']?.toString() : null;
    }
    return answer;
  }
}

class TestOtpBox extends StatelessWidget {
  const TestOtpBox({super.key});

  @override
  Widget build(BuildContext context) {
    if (!TestOtp.enabled) return const SizedBox.shrink();
    return ValueListenableBuilder<String?>(
      valueListenable: TestOtp.code,
      builder: (context, code, _) => code == null
          ? const SizedBox.shrink()
          : Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                border: Border.all(color: const Color(0xFFFFB300)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'TEST OTP: $code',
                style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
            ),
    );
  }
}
