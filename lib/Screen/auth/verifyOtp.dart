import 'dart:async';
import 'package:eco_rider_user/Screen/auth/signUp.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/auth_session.dart';
import '../../Helper/customeTost.dart';
import '../../Helper/extension.dart';
import '../../Helper/loadingwidget.dart';
import '../../Helper/test_otp.dart';
import '../../Helper/validators.dart';
import '../../Widget/custom_app_button.dart';
import '../../Widget/responsive_layout.dart';
import '../../Helper/responsive.dart';
import '../homepage/homePage.dart';
import 'changepassword.dart';
import 'custumScreen.dart';

class VerifyOtp extends StatefulWidget {
  bool? isLogin;

  String? Mobile;

  /// "login", "signup", "forgot", or "forgot_old": forgotten password on the
  /// old server, for tests only
  String? isFrom;

  VerifyOtp({super.key, this.Mobile, this.isLogin, this.isFrom});
  @override
  State<VerifyOtp> createState() => _VerifyOtpState();
}

class _VerifyOtpState extends State<VerifyOtp> with SafeSetState {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          customAuthDegineforverifie(
            context,
          ),
          ResponsiveFillCard(
            type: OverlayCardType.authVerify,
            child: Column(
                children: [
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
                    widget.isFrom == "forgot"
                        ? 'If it is registered, a code was sent for'
                        : 'Code has been sent to',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 17,
                        color: AppColors.blackTemp,
                        fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(
                    height: 2,
                  ),
                  Text(
                    widget.Mobile.toString(),
                    style: const TextStyle(
                        fontSize: 20,
                        color: AppColors.blackTemp,
                        fontWeight: FontWeight.w400),
                  ),
                  const TestOtpBox(),
                  const SizedBox(
                    height: 30,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 10, right: 10),
                    child: PinCodeTextField(
                      keyboardType: TextInputType.number,
                      inputFormatters: Validators.digits(TestOtp.length),
                      onChanged: (value) {
                        textotp = value.toString();
                      },
                      cursorColor: Colors.black,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(12),
                        activeColor: AppColors.blackTemp,
                        inactiveColor: AppColors.blackTemp,
                        selectedColor: AppColors.blackTemp,
                        fieldHeight: 55,
                        // Six boxes have to fit on narrow phones too.
                        fieldWidth: ((MediaQuery.of(context).size.width - 110) /
                                6)
                            .clamp(30.0, 55.0),
                      ),
                      enableActiveFill: false,
                      //pinBoxRadius:20,
                      appContext: context,
                      length: TestOtp.length,
                    ),
                  ),
                  const SizedBox(
                    height: 25,
                  ),
                  const Text(
                    "Haven't received the verification code?",
                    style: TextStyle(
                        fontSize: 17,
                        color: AppColors.blackTemp,
                        fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  !isLoading
                      ? InkWell(
                          onTap: _isResendEnabled
                              ? () {
                                  resendOtp();
                                }
                              : null,
                          child: Text(
                            _isResendEnabled
                                ? "Resend"
                                : "Resend in $_resendTime sec",
                            style: TextStyle(
                                fontSize: 17,
                                color: _isResendEnabled
                                    ? AppColors.blackTemp
                                    : Colors.grey,
                                fontWeight: FontWeight.bold),
                          ),
                        )
                      : LoadingWidget(context),
                  const SizedBox(
                    height: 70,
                  ),
                  InkWell(
                    onTap: () {
                      if (isLoading) return;
                      if (Validators.otp(textotp?.toString(), TestOtp.length) != null) {
                        customSnackbar(
                            context, "Please enter the ${TestOtp.length} digit OTP");
                      } else if (widget.isFrom == "login") {
                        verifie();
                      } else {
                        verifyForToken();
                      }
                    },
                    child: CustomButton(
                      textt: "Submit",
                    ),
                  ),
                ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    getFCM();
    startTimer(); // Start 60s timer as soon as screen opens
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool isLoading = false;
  var textotp;

  // Timer variables
  int _resendTime = 60;
  bool _isResendEnabled = false; // Disabled until timer completes
  Timer? _timer;

  void startTimer() {
    setState(() {
      _resendTime = 60;
      _isResendEnabled = false;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTime > 0) {
        setState(() {
          _resendTime--;
        });
      } else {
        setState(() {
          _isResendEnabled = true;
        });
        timer.cancel();
      }
    });
  }

  void resendOtp() {
    setState(() {
      isLoading = true;
    });
    final target = widget.Mobile.toString().trim();
    final request = widget.isFrom == "login" || widget.isFrom == "forgot_old"
        ? apiBaseHelper
            .postFormMultipartAPICall(loginurl, {'user_phone': target})
        : widget.isFrom == "signup"
            ? apiBaseHelper.postAPICall(mobileCheck, {'mobile': target})
            : apiBaseHelper
                .postAPICall(forgotSendOtpUrl, {'identifier': target});
    request.then((getData) {
      if (!mounted) return;
      customSnackbar(context, getData['message'].toString());
      if (getData['status'] == true) startTimer();
      setState(() {
        isLoading = false;
      });
    }).catchError((error) {
      if (!mounted) return;
      customSnackbar(context, 'Something went wrong');
      setState(() {
        isLoading = false;
      });
    });
  }

  /// Signup and forgot password: the server checks the OTP and gives a
  /// one-time token, which the next page needs.
  void verifyForToken() {
    final signup = widget.isFrom == "signup";
    final old = widget.isFrom == "forgot_old";
    final target = widget.Mobile.toString().trim();
    setState(() {
      isLoading = true;
    });
    apiBaseHelper.postAPICall(
        old
            ? verifieurl
            : signup
                ? verifySignupOtpUrl
                : forgotVerifyOtpUrl,
        {
          old
              ? 'user_phone'
              : signup
                  ? 'mobile'
                  : 'identifier': target,
          'otp': textotp.toString(),
          if (old) 'firebaseToken': (fcmToken ?? '').toString(),
        }).then((getData) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      if (getData['status'] != true) {
        customSnackbar(context, getData['message'].toString());
        return;
      }
      // The OTP works only once, so this page is not kept.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => signup
              ? SignUpScr(
                  mobile: widget.Mobile,
                  signupToken: getData['signup_token'].toString())
              : ChangePassword(
                  resetToken: getData['reset_token'].toString(),
                  oldServerMobile: old ? target : null),
        ),
      );
    }).catchError((error) {
      if (!mounted) return;
      customSnackbar(context, 'Something went wrong');
      setState(() {
        isLoading = false;
      });
    });
  }

  var fcmToken;
  getFCM() async {
    try {
      fcmToken = await FirebaseMessaging.instance.getToken() ?? "";
    } catch (_) {
      // Login works without notifications.
    }
  }

  void verifie() {
    setState(() {
      isLoading = true;
    });
    var param = {
      "user_phone": widget.Mobile.toString(),
      'otp': textotp.toString(),
      'firebaseToken': (fcmToken ?? '').toString()
    };
    apiBaseHelper.postAPICall(verifieurl, param).then((getData) async {
      String msg = getData['message'];
      bool error = getData['status'];

      if (error == true) {
        await AuthSession.save(getData['token'].toString());
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', '${getData['data']['id']}');
        if (!mounted) return;
        customSnackbar(context, msg.toString());
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomeScr()),
          (route) => false,
        );
        setState(() {
          isLoading = false;
        });
      } else {
        customSnackbar(context, msg.toString());
        setState(() {
          isLoading = false;
        });
      }
    }).catchError((error) {
      customSnackbar(context, 'Something went wrong');
      setState(() {
        isLoading = false;
      });
    });
  }
}
