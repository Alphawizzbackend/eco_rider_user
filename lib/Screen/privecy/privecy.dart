// import 'dart:convert';
//
// import 'package:eco_rider_user/Api%20services/api_services/apiConstants.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_html/flutter_html.dart';
//
// import 'package:http/http.dart' as http;
// import '../../Helper/Colors.dart';
import '../../Helper/responsive.dart';
// import '../../Helper/loadingwidget.dart';
// import '../auth/custumScreen.dart';
//
// class PrivecyScr extends StatefulWidget {
//   const PrivecyScr({Key? key}) : super(key: key);
//
//   @override
//   State<PrivecyScr> createState() => _PrivecyScrState();
// }
//
// class _PrivecyScrState extends State<PrivecyScr> {
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     getprivecy();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         body: Stack(
//           children: [
//             customdecorationFORScr(context, "Privacy Policy"),
//             Container(
//               margin: EdgeInsets.only(
//                   top: MediaQuery.of(context).size.height * 0.15),
//               height: Responsive.height(context) - Responsive.cardTop(context, OverlayCardType.secondary),
//               width: MediaQuery.of(context).size.width,
//               decoration: BoxDecoration(
//                 color: AppColors.surface,
//                 borderRadius: BorderRadius.only(
//                     topLeft: Radius.circular(30),
//                     topRight: Radius.circular(30)),
//               ),
//               child: SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     SizedBox(
//                       height: 20,
//                     ),
//                     Row(
//                       children: [
//                         SizedBox(
//                           width: 20,
//                         ),
//                         Text(
//                           "Our Privacy Policy",
//                           style: TextStyle(
//                               fontWeight: FontWeight.w500,
//                               color: AppColors.blackTemp,
//                               fontSize: 17),
//                         ),
//                       ],
//                     ),
//                     Column(children: [
//                       SizedBox(
//                         height: 20,
//                       ),
//                       Divider(
//                         color: AppColors.tabtextColor,
//                       ),
//                       !isLoading
//                           ? Padding(
//                               padding:
//                                   const EdgeInsets.symmetric(horizontal: 15),
//                               child: Html(
//                                 data: '${getdataa}',
//                               ))
//                           : Container(
//                               height: MediaQuery.of(context).size.height / 2,
//                               child: Center(child: LoadingWidget2(context))),
//                     ])
//                   ],
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
//
//   bool isLoading = false;
//   var getdataa;
//
//   Future<void> getprivecy() async {
//     try {
//       setState(() {
//         isLoading = true;
//       });
//
//       var headers = {
//         'Cookie': 'ci_session=5ced56ad2a7cea8f2355af0c33e393cb0482cb89',
//       };
//
//       var request = http.Request(
//         'POST',
//         Uri.parse('${baseUrl}apiprivacy_policy'),
//       );
//
//       request.headers.addAll(headers);
//
//       http.StreamedResponse response = await request.send();
//
//       if (response.statusCode == 200) {
//         String result = await response.stream.bytesToString();
//         var jsonData = jsonDecode(result);
//
//         if (jsonData['status'] == true &&
//             jsonData['data'] != null &&
//             jsonData['data'].isNotEmpty) {
//           setState(() {
//             getdataa = jsonData['data'][0]['value'];
//           });
//         } else {
//           print("API ERROR: status false or data empty");
//         }
//       } else {
//         print("API RESPONSE ERROR: ${response.reasonPhrase}");
//       }
//     } catch (e) {
//       print("EXCEPTION: $e");
//     } finally {
//       if (mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//     }
//   }
// }

import 'dart:convert';

import 'package:eco_rider_user/Api%20services/api_services/apiConstants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import 'package:http/http.dart' as http;
import '../../Helper/Colors.dart';
import '../../Helper/responsive.dart';
import '../../Helper/loadingwidget.dart';
import '../auth/custumScreen.dart';

class PrivecyScr extends StatefulWidget {
  const PrivecyScr({Key? key}) : super(key: key);

  @override
  State<PrivecyScr> createState() => _PrivecyScrState();
}

class _PrivecyScrState extends State<PrivecyScr> {
  @override
  void initState() {
    super.initState();
    getprivecy();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            customdecorationFORScr(context, "Privacy Policy"),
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
                          "Our Privacy Policy",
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
                          : getdataa != null && getdataa.isNotEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15),
                                  child: Html(
                                    data: '${getdataa}',
                                  ))
                              : Container(
                                  height:
                                      MediaQuery.of(context).size.height / 2,
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                                          "Privacy policy not available",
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

  Future<void> getprivecy() async {
    try {
      setState(() {
        isLoading = true;
      });

      var headers = {
        'Cookie': 'ci_session=5ced56ad2a7cea8f2355af0c33e393cb0482cb89',
      };

      var request = http.Request(
        'POST',
        Uri.parse('${baseUrl}apiprivacy_policy'),
      );

      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String result = await response.stream.bytesToString();
        var jsonData = jsonDecode(result);

        if (jsonData['status'] == true &&
            jsonData['data'] != null &&
            jsonData['data'].isNotEmpty) {
          setState(() {
            getdataa = jsonData['data'][0]['value'];
          });
        } else {
          // Data nahi mila
          setState(() {
            getdataa = null;
          });
          print("API ERROR: status false or data empty");
        }
      } else {
        // API error
        setState(() {
          getdataa = null;
        });
        print("API RESPONSE ERROR: ${response.reasonPhrase}");
      }
    } catch (e) {
      // Exception
      setState(() {
        getdataa = null;
      });
      print("EXCEPTION: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
