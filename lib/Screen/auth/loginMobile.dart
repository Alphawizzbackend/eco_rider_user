import 'package:eco_rider_user/Screen/auth/verifyOtp.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/customeTost.dart';
import '../../Helper/extension.dart';
import '../../Helper/loadingwidget.dart';
import '../../Widget/custom_app_button.dart';
import '../../Widget/responsive_layout.dart';
import '../../Helper/responsive.dart';
import 'custumScreen.dart';
import 'loginScreen.dart';

class LoginMobile extends StatefulWidget {
  const LoginMobile({super.key});

  @override
  State<LoginMobile> createState() => _LoginMobileState();
}

class _LoginMobileState extends State<LoginMobile> with SafeSetState {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: Stack(
          children: [
            customAuthDegine(context, "assets/images/login.png"),
            ResponsiveFillCard(
              type: OverlayCardType.authSignup,
              child: Column(
                  children: [
                    const SizedBox(
                      height: 13,
                    ),
                    Row(
                      children: [
                        Text(
                          'Create New Account',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 45,
                    ),
                    TextFormField(
                      maxLength: 10,
                      controller: mobilecontroller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        counterText: "",
                        prefixIcon: const Icon(
                          Icons.call,
                          color: AppColors.tabtextColor,
                        ),
                        hintText: 'Mobile Number',
                        hintStyle: const TextStyle(fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(vertical: 5),
                        focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                                color: AppColors.tabtextColor, width: 1)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                                color: AppColors.tabtextColor, width: 1)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                                color: AppColors.tabtextColor, width: 1)),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: AppColors.tabtextColor),
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please Enter Mobile Number';
                        } else if (value.length < 10) {
                          return 'Please Enter Valid Mobile Number';
                        }
                        return null; // Return null if the input is valid
                      },
                    ),
                    const SizedBox(
                      height: 50,
                    ),
                    InkWell(
                      onTap: () {
                        if (isLoading) return;
                        if (_formKey.currentState!.validate()) {
                          loginmobileApi();
                        }
                      },
                      child: !isLoading
                          ? CustomButton(
                              textt: "Send OTP",
                            )
                          : LoadingWidget(context),
                    ),
                    const SizedBox(
                      height: 50,
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Already have an account? ",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Login",
                            style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 15,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 100,
                    ),
                  ],
                ),
            ),
          ],
        ),
      ),
    );
  }

  var fcmToken;
  getFCM() async {
    try {
      fcmToken = await FirebaseMessaging.instance.getToken() ?? "";
    } catch (_) {
      // Login works without notifications.
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getFCM();
  }

  String? isFrom;

  void loginmobileApi() {
    setState(() {
      isLoading = true;
    });
    var param = {
      'mobile': mobilecontroller.text.toString(),
    };
    apiBaseHelper.postAPICall(mobileCheck, param).then((getData) async {
      bool error = getData['status'];
      String msg = getData['message'].toString();
      if (!mounted) return;
      if (error == true) {
        customSnackbar(context, msg.toString());
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyOtp(
              isLogin: true,
              Mobile: mobilecontroller.text,
              isFrom: "signup",
            ),
          ),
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
    }).catchError((e) {
      customSnackbar(context, e.toString());
      setState(() {
        isLoading = false;
      });
    });
  }

  TextEditingController mobilecontroller = TextEditingController();
  bool isLoading = false;

  bool _obscureText = true;
  String login = 'Email';

  void updateLoginType(String value) {
    if (value == 'Email') {
      num = 0;
    } else {
      num = 1;
    }
    login = value;

    setState(() {});
  }

  int num = 0;

  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final _formKey = GlobalKey<FormState>();
}
