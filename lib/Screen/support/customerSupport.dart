import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../Api services/api_services/apiConstants.dart';
import '../../Helper/Colors.dart';
import '../../Helper/customeTost.dart';
import '../../Helper/extension.dart';
import '../../Helper/responsive.dart';
import '../../Helper/loadingwidget.dart';
import '../auth/custumScreen.dart';

class SupportScr extends StatefulWidget {
  const SupportScr({Key? key}) : super(key: key);

  @override
  State<SupportScr> createState() => _SupportScrState();
}

class _SupportScrState extends State<SupportScr> with SafeSetState {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getSupport();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: !isLoading
            ? Stack(
                children: [
                  customdecorationFORScr(context, "Customer Support"),
                  Container(
                    margin: EdgeInsets.only(
                        top: Responsive.cardTop(context, OverlayCardType.secondary)),
                    height: Responsive.height(context) - Responsive.cardTop(context, OverlayCardType.secondary),
                    width: MediaQuery.of(context).size.width,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30)),
                    ),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding:
                            const EdgeInsets.only(left: 20, right: 20, top: 20),
                        child: Column(
                          children: [
                            Container(
                              width: 150,
                              height: 150,
                              decoration: const BoxDecoration(

                                  // shape: BoxShape.circle,

                                  image: DecorationImage(
                                      image: AssetImage(
                                          'assets/images/supportIcon.png'),
                                      fit: BoxFit.fill)),
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            const Center(
                              child: Text(
                                'How Can We Help You?',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.supportColor),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            const Center(
                              child: Text(
                                'Call or email us and our support team will help you.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 15,
                                    color: AppColors.faqanswerColor),
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.support_agent,
                                  size: 20,
                                  color: AppColors.secondary,
                                ),
                                SizedBox(
                                  width: 5,
                                ),
                                InkWell(
                                  onTap: () {
                                    _makePhoneCall("tel:${mobilee.toString()}");
                                  },
                                  child: Text(
                                    '${mobilee ?? ""}',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.supportColor),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 5,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.email,
                                  size: 20,
                                  color: AppColors.secondary,
                                ),
                                SizedBox(
                                  width: 5,
                                ),
                                Flexible(
                                    child: InkWell(
                                  onTap: () {
                                    _sendEmail(emaill);
                                  },
                                  child: Text(
                                    '${emaill ?? ""}',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.supportColor),
                                  ),
                                )),
                              ],
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            SizedBox(
                              height: 30,
                            )
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              )
            : Container(
                height: MediaQuery.of(context).size.height / 2,
                child: Center(child: LoadingWidget2(context))),
      ),
    );
  }

  bool isLoading = false;
  var emaill;
  var mobilee;

  Future<void> getSupport() async {
    setState(() {
      isLoading = true;
    });

    try {
      var request = http.MultipartRequest(
          'POST', Uri.parse('${baseUrl}apiCustomerSupport'));

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var result = await response.stream.bytesToString();
        var finalresult = jsonDecode(result);

        if (finalresult['status'] == true) {
          setState(() {
            mobilee = finalresult['data']['user_number'];
            emaill = finalresult['data']['email'];
          });
        }
      }
    } catch (_) {
      customSnackbar(context, 'Unable to load the support details');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _open(String url, String errorText) async {
    try {
      if (await launch(url)) return;
    } catch (_) {}
    customSnackbar(context, errorText);
  }

  _makePhoneCall(String phoneNumber) async {
    if (mobilee == null) return;
    await _open(phoneNumber, 'Could not open the dialer');
  }

  _sendEmail(String? emailAddress) async {
    if (emailAddress == null) return;
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: emailAddress,
    );
    await _open(emailLaunchUri.toString(), 'Could not open the email app');
  }
}
