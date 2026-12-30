import 'package:flutter/material.dart';

/// The OTP on the screen, for local tests while there is no SMS gateway.
/// The server sends "test_otp" only in its local test mode (OTP_SHOW_IN_APP),
/// so with a normal server nothing is shown.
class TestOtp {
  static final code = ValueNotifier<String?>(null);

  /// Keeps the code of an "OTP sent" answer. Gives the answer back unchanged.
  static dynamic read(dynamic answer) {
    if (answer is Map && answer['resend_after'] != null) {
      code.value = answer['test_otp']?.toString();
    }
    return answer;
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
