
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/auth_session.dart';
import '../../Helper/extension.dart';
import '../../Helper/loadingwidget.dart';
import '../../Widget/custom_app_button.dart';
import '../../Widget/responsive_layout.dart';
import '../../Helper/responsive.dart';
import '../../Helper/customeTost.dart';
import 'custumScreen.dart';
import 'loginScreen.dart';




class ChangePassword extends StatefulWidget {

  /// One-time token from the server, given for a correct OTP.
  final String resetToken;

  /// Set only for tests on the old server, which has no reset token.
  final String? oldServerMobile;
  const ChangePassword(
      {super.key, required this.resetToken, this.oldServerMobile});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> with SafeSetState {


  @override
  Widget build(BuildContext context) {
    return

      Scaffold(
        body:

        Stack(
          children: [

            customchangepassword(context,),

            ResponsiveFillCard(
              type: OverlayCardType.authForget,
              child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 20,
                      ),

                      Row(
                        children: [
                          Text('Create Password',style: TextStyle(fontSize: 18,color: AppColors.blackTemp,fontWeight: FontWeight.w500)),
                        ],
                      ),

SizedBox(height: 20,),

                      TextFormField(
                        maxLength: 72,
                        obscureText: true,
                        controller: passwordC,
                        keyboardType: TextInputType.visiblePassword,
                        decoration: InputDecoration(
                          counterText: "",
                          prefixIcon: const Icon(
                            Icons.lock,
                            color: AppColors.blackTemp,
                          ),
                          hintText: 'Password',
                          hintStyle: TextStyle(fontSize: 13),
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide:
                              BorderSide(color: AppColors.whiteTemp, width: 2)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide:
                              const BorderSide(color: AppColors.whiteTemp, width: 2)),
                          errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide:
                              BorderSide(color: AppColors.whiteTemp, width: 2)),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.whiteTemp),
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),

                        validator: (value) {
                          return passwordError(value);
                        },
                      ),
                      SizedBox(height: 10,),
                      TextFormField(
                        maxLength: 72,
                        obscureText: true,
                        controller: passwordConfirmC,
                        keyboardType: TextInputType.visiblePassword,
                        decoration: InputDecoration(
                          counterText: "",
                          prefixIcon: const Icon(
                            Icons.lock,
                            color: AppColors.blackTemp,
                          ),
                          hintText: 'Confirm Password',
                          hintStyle: TextStyle(fontSize: 13),
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide:
                              BorderSide(color: AppColors.whiteTemp, width: 2)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide:
                              const BorderSide(color: AppColors.whiteTemp, width: 2)),
                          errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide:
                              BorderSide(color: AppColors.whiteTemp, width: 2)),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.whiteTemp),
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),

                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please Enter Confirm Password';
                          }else if (value.toString()!=passwordC.text.toString()) {
                            return 'Confirm Password Not Match';
                          }
                          return null; // Return null if the input is valid
                        },
                      ),
                      SizedBox(
                        height: 70,
                      ),

                      InkWell(

                          onTap: () {


                            if (isLoading) return;
                            if(_formKey.currentState!.validate()){

                              changepassword();

    }




                          },
                          child:
!isLoading?
                          CustomButton(textt: "Submit",):

LoadingWidget(context),
                      )
                    ],
                  ),
                ),
            )
          ],
        ),
      );
  }

  final passwordC = TextEditingController();
  final passwordConfirmC = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  void changepassword() {
    setState(() {
      isLoading = true;
    });
    apiBaseHelper.postAPICall(createpasswordurl, {
      if (widget.oldServerMobile != null)
        'user_phone': widget.oldServerMobile!
      else
        'reset_token': widget.resetToken,
      'password': passwordC.text,
      'confirm_password': passwordConfirmC.text,
    }).then((getData) async {
      if (getData['status'] == true) {
        // Every login of this account has ended, also the one on this phone.
        await AuthSession.clear();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('userId');
      }
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      final message = getData['message'].toString();
      if (getData['status'] == true) {
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => LoginPage(notice: message)),
            (Route<dynamic> route) => false);
      } else {
        customSnackbar(context, message);
      }
    }).catchError((e) {
      if (!mounted) return;
      customSnackbar(context, e.toString());
      setState(() {
        isLoading = false;
      });
    });
  }
}
