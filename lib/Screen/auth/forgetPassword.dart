
import 'package:eco_rider_user/Screen/auth/verifyOtp.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/loadingwidget.dart';
import '../../Helper/validators.dart';
import '../../Widget/custom_app_button.dart';
import '../../Widget/responsive_layout.dart';
import '../../Helper/responsive.dart';
import '../../Helper/customeTost.dart';
import '../../Helper/extension.dart';
import 'custumScreen.dart';




class forgotPassword extends StatefulWidget {
  const forgotPassword({super.key});

  @override
  State<forgotPassword> createState() => _forgotPasswordState();
}

class _forgotPasswordState extends State<forgotPassword> with SafeSetState {

  final mobileC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          customAuthDegineforForget(context,),

          ResponsiveFillCard(
            type: OverlayCardType.authForget,
            child: Column(
                children: [
                  SizedBox(
                    height: 70,
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Enter the mobile number',style: TextStyle(fontSize: 20,color: AppColors.blackTemp,fontWeight: FontWeight.w400)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      Text('linked to your account',style: TextStyle(fontSize: 20,color: AppColors.blackTemp,fontWeight: FontWeight.w400)),
                    ],
                  ),

                  SizedBox(
                    height: 30,
                  ),


                  Form(
                    key: _formKey,
                    child:


                    TextFormField(
                      controller: mobileC,
                      keyboardType: TextInputType.phone,
                      inputFormatters: Validators.mobileInput,
                      decoration: InputDecoration(
                        counterText: "",
                        prefixIcon: const Icon(
                          Icons.call,
                          color: AppColors.tabtextColor,
                        ),
                        hintText: 'Mobile Number',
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

                      validator: Validators.mobile,
                    )
                  ),



                  SizedBox(
                    height: 40,
                  ),
                  InkWell(

                    onTap: () {

                      if (isLoading) return;
                      if(_formKey.currentState!.validate()){
                        sendOtp();
                      }




                    },
                    child:
                    !isLoading?
                    CustomButton(textt: "Submit",):
                    LoadingWidget(context)

                  )
                ],
            ),
          )
        ],
      ),
    );
  }

  bool isLoading = false;

  void sendOtp() {
    final mobile = Validators.mobileDigits(mobileC.text);
    var isFrom = "forgot";
    setState(() {
      isLoading = true;
    });
    apiBaseHelper
        .postAPICall(forgotSendOtpUrl, {'identifier': mobile})
        .catchError((Object e) {
      // Tests on the old server, which does not have this address yet.
      if (kReleaseMode || !e.toString().contains('StatusCode: 500')) throw e;
      isFrom = "forgot_old";
      return apiBaseHelper
          .postFormMultipartAPICall(loginurl, {'user_phone': mobile});
    }).then((getData) {
      if (!mounted) return;
      customSnackbar(context, getData['message'].toString());
      if (getData['status'] == true) {
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  VerifyOtp(Mobile: mobile, isFrom: isFrom),
            ));
      }
      setState(() {
        isLoading = false;
      });
    }).catchError((e) {
      if (!mounted) return;
      customSnackbar(context, e.toString());
      setState(() {
        isLoading = false;
      });
    });
  }
}
