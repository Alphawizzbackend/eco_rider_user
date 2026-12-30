import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:http/http.dart' as http;

import '../../Api services/api_services/apiConstants.dart';
import '../../Helper/Colors.dart';
import '../../Helper/extension.dart';
import '../../Helper/responsive.dart';
import '../../Helper/loadingwidget.dart';
import '../auth/custumScreen.dart';

class TermsConditionScrr extends StatefulWidget {
  const TermsConditionScrr({Key? key}) : super(key: key);

  @override
  State<TermsConditionScrr> createState() => _TermsConditionScrrState();
}

class _TermsConditionScrrState extends State<TermsConditionScrr> with SafeSetState {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getprivecy();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            customdecorationFORScr(context, "Terms & Conditions"),
            Container(
              margin: EdgeInsets.only(
                  top: Responsive.cardTop(context, OverlayCardType.secondary)),
              height: Responsive.height(context) - Responsive.cardTop(context, OverlayCardType.secondary),
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height: 20,
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: 20,
                        ),
                        Text(
                          "Terms & Conditions",
                          style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: AppColors.blackTemp,
                              fontSize: 17),
                        ),
                      ],
                    ),
                    Column(children: [
                      SizedBox(
                        height: 20,
                      ),
                      Divider(
                        color: AppColors.tabtextColor,
                      ),
                      isLoading
                          ? Container(
                              height: MediaQuery.of(context).size.height / 2,
                              child: Center(child: LoadingWidget2(context)))
                          : getdataa != null &&
                                  getdataa.toString().isNotEmpty
                          ? Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 15),
                              child: Html(
                                data: '${getdataa}',
                              ))
                          : Container(
                              height: MediaQuery.of(context).size.height / 2,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 60,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      "No Data Found",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Terms & Conditions not available",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ])
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  bool isLoading = false;
  var getdataa;

  // Future<void> getprivecy() async {
  //   try {
  //     setState(() {
  //       isLoading = true;
  //     });
  //
  //     var headers = {
  //       'Cookie': 'ci_session=6c0fcaf4599389035573c1a4171e5a8fb5c97331'
  //     };
  //
  //     var request = http.MultipartRequest(
  //       'POST',
  //       Uri.parse('${baseUrl}apiterms_and_conditions'),
  //     );
  //
  //     request.headers.addAll(headers);
  //
  //     http.StreamedResponse response = await request.send();
  //
  //     if (response.statusCode == 200) {
  //       var result = await response.stream.bytesToString();
  //
  //       var finalresult = jsonDecode(result);
  //
  //       if (finalresult['status'] == true &&
  //           finalresult['data'] != null &&
  //           finalresult['data'].isNotEmpty) {
  //         setState(() {
  //           getdataa = finalresult['data'][0]['description'];
  //         });
  //       } else {
  //         print("API ERROR: status false or data empty");
  //       }
  //     } else {
  //       print("API RESPONSE ERROR: ${response.reasonPhrase}");
  //     }
  //   } catch (e) {
  //     print("EXCEPTION: $e");
  //   } finally {
  //     // THIS ALWAYS RUNS → LOADER WILL ALWAYS STOP
  //     if (mounted) {
  //       setState(() {
  //         isLoading = false;
  //       });
  //     }
  //   }
  // }
  Future<void> getprivecy() async {
    try {
      setState(() {
        isLoading = true;
      });

      var request = http.Request(
        'POST',
        Uri.parse('${baseUrl}apiterms_and_conditions'),
      );

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String result = await response.stream.bytesToString();
        var finalresult = jsonDecode(result);

        if (finalresult['status'] == true &&
            finalresult['data'] != null &&
            finalresult['data'].isNotEmpty) {
          setState(() {
            getdataa = finalresult['data'][0]['value'];
          });
        } else {
        }
      } else {
      }
    } catch (e) {
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
