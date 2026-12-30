import 'package:eco_rider_user/Screen/auth/verifyOtp.dart';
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
import 'loginMobile.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.notice});

  /// Why the customer has to log in again.
  final String? notice;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SafeSetState {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: Stack(
          children: [
            customAuthDegine(context, "assets/images/login.png"),
            ResponsiveFillCard(
              type: OverlayCardType.authLogin,
              child: Column(
                  children: [
                    const SizedBox(
                      height: 13,
                    ),
                    Row(
                      children: [
                        Text(
                          'Login',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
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
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 60,
                    ),
                    InkWell(
                      onTap: () {
                        if (isLoading) return;
                        if (_formKey.currentState!.validate()) {
                          loginmobileApi();
                          //  Navigator.push(context, MaterialPageRoute(builder: (context) => Dashboard(),));
                        }
                      },
                      child: !isLoading
                          ? CustomButton(
                              textt: "Get OTP",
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
                            builder: (context) => const LoginMobile(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            " Sign Up",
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) customSnackbar(context, widget.notice!);
      });
    }
  }

  String? isFrom;

  void loginmobileApi() {
    setState(() {
      isLoading = true;
    });
    final param = {'user_phone': mobilecontroller.text.trim()};
    apiBaseHelper
        .postFormMultipartAPICall(loginurl, param)
        .then((getData) async {
      if (!mounted) return;
      bool error = getData['status'];
      String msg = getData['message'].toString();

      if (error == true) {
        customSnackbar(context, msg.toString());
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyOtp(
              isLogin: true,
              Mobile: mobilecontroller.text.trim(),
              isFrom: "login",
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
