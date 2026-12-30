import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../Api services/api_services/apiConstants.dart';
import '../../Helper/Colors.dart';
import '../../Model/referralModel.dart';
import '../auth/custumScreen.dart';
import 'NoData.dart';

class ReferListScreen extends StatefulWidget {
  @override
  State<ReferListScreen> createState() => _ReferListScreenState();
}

class _ReferListScreenState extends State<ReferListScreen> {
  late Future<ReferralModel?> my;

  @override
  void initState() {
    super.initState();
    my = getReferrals();
  }

  Future<ReferralModel?> getReferrals() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${baseUrl}user_referral_history'),
    );
    request.fields.addAll({
      'user_id': userId.toString(),
    });
    print('ferhjfjefkefv:_____${request.fields}______');
    http.StreamedResponse response = await request.send();
    var responseBody = await response.stream.bytesToString();
    var jsonData = jsonDecode(responseBody);

    if (response.statusCode == 200) {
      if (jsonData['data'] == null || (jsonData['data'] as List).isEmpty) {
        return null;
      }
      return ReferralModel.fromJson(jsonData);
    } else {
      print(response.reasonPhrase);
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Exact same divisor as customdecorationFORScr white container top padding
    final double whiteAreaTop = MediaQuery.of(context).size.height / 10.0;

    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            // Layer 1: Custom AppBar (orange bg + white rounded body)
            customdecorationFORScr(context, "Referral History"),

            // Layer 2: List sits exactly inside the white area
            Positioned(
              top: whiteAreaTop + 16, // white container start + inner spacing
              left: 16,
              right: 16,
              bottom: 0,
              child: FutureBuilder<ReferralModel?>(
                future: my,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data == null) {
                    return NoDataFound(slug: 'Wallet Transaction');
                  }

                  final referralModel = snapshot.data!;
                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: referralModel.data?.length ?? 0,
                    itemBuilder: (context, index) {
                      final item = referralModel.data![index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              offset: const Offset(1, 1),
                              blurRadius: 5,
                              color: Colors.grey.shade300,
                            )
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Referral Name: ${item.referrerName ?? ''}",
                              style: TextStyle(
                                color: AppColors.blackTemp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Status: ${item.status ?? ''}",
                              style: TextStyle(
                                color: AppColors.blackTemp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Referral Amount : ₹${item.referralBonus ?? ''}",
                              style: TextStyle(
                                color: AppColors.blackTemp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
