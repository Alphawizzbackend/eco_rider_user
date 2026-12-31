import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The OTP on the screen, for tests while there is no SMS gateway.
/// The new server sends "test_otp" only in its local test mode
/// (OTP_SHOW_IN_APP). The old server always sends the code, as "otp" or
/// "data"; that one is shown in debug and profile builds only.
class TestOtp {
  static final code = ValueNotifier<String?>(null);

  /// The new server uses 6 digits, the old one 4.
  static int get length => code.value?.length ?? 6;

  /// Keeps the code of an "OTP sent" answer. Gives the answer back unchanged.
  static dynamic read(dynamic answer) {
    if (answer is Map && answer['resend_after'] != null) {
      code.value = answer['test_otp']?.toString();
    } else if (!kReleaseMode && answer is Map && _otpWasSent(answer)) {
      code.value = _oldServerCode(answer);
    }
    return answer;
  }

  static bool _otpWasSent(Map answer) =>
      answer['status'] == true &&
      RegExp(r'\botp (sent|send)\b', caseSensitive: false)
          .hasMatch(answer['message'].toString());

  /// The code in an "OTP sent" answer of the old server, else null.
  static String? _oldServerCode(Map answer) {
    final value = (answer['otp'] ?? answer['data']).toString();
    return RegExp(r'^[0-9]{4,6}$').hasMatch(value) ? value : null;
  }
}

class TestOtpBox extends StatelessWidget {
  const TestOtpBox({super.key});

  @override
  Widget build(BuildContext context) {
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
                'Test OTP: $code',
                style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
            ),
    );
  }
}
