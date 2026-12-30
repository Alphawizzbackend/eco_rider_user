import 'dart:convert';
import 'package:dotted_border/dotted_border.dart';
import 'package:eco_rider_user/Helper/Colors.dart';
import 'package:eco_rider_user/Helper/responsive.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiConstants.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/extension.dart';
import '../../Model/referralModel.dart';
import '../auth/custumScreen.dart';
import 'SimBtn.dart';

class ReferEarn extends StatefulWidget {
  @override
  _ReferEarnState createState() => _ReferEarnState();
}

class _ReferEarnState extends State<ReferEarn> with SafeSetState {
  String? referralCode;
  String? walletAmount;
  String? referralEarnAmount;
  bool isloading = false;
  List<ReferralData> referralList = [];
  bool referralLoading = false;

  @override
  void initState() {
    super.initState();
    getuserdata();
    fetchReferralList();
    fetchReferralAmount();
  }

  getuserdata() async {
    setState(() => isloading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');
    apiBaseHelper
        .postAPICall(getprofileurl, {'user_id': userId.toString()}).then(
      (getDta) {
        if (getDta['status'] == true) {
          setState(() {
            referralCode = getDta['data']['referral_code'] ?? "";
            walletAmount = getDta['data']['wallet_amount'] ?? "0";
            isloading = false;
          });
        } else {
          setState(() => isloading = false);
        }
      },
    ).catchError((_) => setState(() => isloading = false));
  }

  Future<void> fetchReferralList() async {
    setState(() => referralLoading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${baseUrl}user_referral_history'),
      );
      request.fields.addAll({'user_id': userId.toString()});
      http.StreamedResponse response = await request.send();
      var responseBody = await response.stream.bytesToString();
      var jsonData = jsonDecode(responseBody);
      if (response.statusCode == 200 &&
          jsonData['data'] != null &&
          (jsonData['data'] as List).isNotEmpty) {
        final model = ReferralModel.fromJson(jsonData);
        setState(() {
          referralList = (model.data ?? [])
              .where(
                  (e) => (e.transactionType ?? '').toLowerCase() == 'referral')
              .toList();
          referralLoading = false;
        });
      } else {
        setState(() => referralLoading = false);
      }
    } catch (_) {
      setState(() => referralLoading = false);
    }
  }

  Future<void> fetchReferralAmount() async {
    try {
      var request = http.MultipartRequest(
        'GET',
        Uri.parse('${baseUrl}get_referral_amounts'),
      );
      http.StreamedResponse response = await request.send();
      var responseBody = await response.stream.bytesToString();
      var jsonData = jsonDecode(responseBody);
      if (response.statusCode == 200 && jsonData['status'] == true) {
        setState(() {
          referralEarnAmount = jsonData['data']['user_referral']['refferal_amount']
              .toString();
        });
      }
    } catch (_) {}
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: referralCode ?? ''));
    Fluttertoast.showToast(
      msg: 'Referral Code Copied!',
      backgroundColor: Colors.green,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            customdecorationFORScr(context, "Refer & Earn"),
            Container(
              margin: EdgeInsets.only(
                  top: Responsive.cardTop(context, OverlayCardType.secondary)),
              width: MediaQuery.of(context).size.width,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30)),
              ),
              child: isloading
                  ? SizedBox(
                      height: (Responsive.height(context) - Responsive.cardTop(context, OverlayCardType.secondary)) * 0.75,
                      child: const Center(child: CircularProgressIndicator()),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // ── Wallet Balance Card ──
                          // Container(
                          //   width: double.infinity,
                          //   padding: const EdgeInsets.symmetric(
                          //       vertical: 18, horizontal: 20),
                          //   decoration: BoxDecoration(
                          //     gradient: const LinearGradient(
                          //       colors: [
                          //         AppColors.primary,
                          //         AppColors.secondary
                          //       ],
                          //       begin: Alignment.topLeft,
                          //       end: Alignment.bottomRight,
                          //     ),
                          //     borderRadius: BorderRadius.circular(16),
                          //     boxShadow: [
                          //       BoxShadow(
                          //         color: AppColors.primary.withOpacity(0.3),
                          //         blurRadius: 10,
                          //         offset: const Offset(0, 5),
                          //       ),
                          //     ],
                          //   ),
                          //   child: Row(
                          //     children: [
                          //       Container(
                          //         padding: const EdgeInsets.all(10),
                          //         decoration: BoxDecoration(
                          //           color: Colors.white.withOpacity(0.2),
                          //           shape: BoxShape.circle,
                          //         ),
                          //         child: const Icon(
                          //           Icons.account_balance_wallet_rounded,
                          //           color: Colors.white,
                          //           size: 28,
                          //         ),
                          //       ),
                          //       const SizedBox(width: 14),
                          //       Column(
                          //         crossAxisAlignment: CrossAxisAlignment.start,
                          //         children: [
                          //           const Text(
                          //             "Total Wallet Balance",
                          //             style: TextStyle(
                          //               color: Colors.white70,
                          //               fontSize: 13,
                          //             ),
                          //           ),
                          //           const SizedBox(height: 4),
                          //           Text(
                          //             "₹ ${walletAmount ?? '0'}",
                          //             style: const TextStyle(
                          //               color: Colors.white,
                          //               fontSize: 24,
                          //               fontWeight: FontWeight.bold,
                          //             ),
                          //           ),
                          //         ],
                          //       ),
                          //     ],
                          //   ),
                          // ),
                          //
                          // const SizedBox(height: 20),

                          // ── Rapido-style Earn Banner ──
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.secondary,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Left: illustration
                                ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    bottomLeft: Radius.circular(16),
                                  ),
                                  child: Image.asset(
                                    'assets/images/refer.png',
                                    width: 110,
                                    height: 140,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                // Right: text + code
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Earn up to ₹${referralEarnAmount ?? '...'} per\nfriend you invite',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            height: 1.4,
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        // Code chip with copy
                                        GestureDetector(
                                          onTap: _copyCode,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(0.18),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    referralCode ?? '...',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      letterSpacing: 1.5,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(4),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.15),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4),
                                                  ),
                                                  child: const Icon(
                                                    Icons.copy_rounded,
                                                    color: Colors.white,
                                                    size: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── Share Button ──
                          SimBtn(
                            size: 0.8,
                            title: "Share",
                            onBtnSelected: () async {
                              PackageInfo info =
                                  await PackageInfo.fromPlatform();
                              String playStoreLink =
                                  "https://play.google.com/store/apps/details?id=${info.packageName}";
                              Share.share(
                                "${info.appName}\nRefer Code: ${referralCode ?? ''}\n\nDownload Now: $playStoreLink",
                              );
                            },
                          ),

                          const SizedBox(height: 28),

                          // ── Referral History ──
                          Align(
                            alignment: Alignment.centerLeft,
                            child: const Text(
                              "Referral History",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.tabtextColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          referralLoading
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                )
                              : referralList.isEmpty
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 30),
                                      child: const Center(
                                        child: Text(
                                          "No Referral History Found",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: referralList.length,
                                      itemBuilder: (context, index) {
                                        final item = referralList[index];

                                        // Format date
                                        String formattedDate = '-';
                                        try {
                                          if (item.createdAt != null &&
                                              item.createdAt!.isNotEmpty) {
                                            final dt = DateTime.parse(
                                                item.createdAt!.trim());
                                            formattedDate =
                                                DateFormat('dd/MM/yy hh:mm a')
                                                    .format(dt);
                                          }
                                        } catch (_) {
                                          formattedDate = item.createdAt ?? '-';
                                        }

                                        // Status color
                                        final status =
                                            (item.status ?? '').toLowerCase();
                                        final Color statusColor =
                                            status == 'rewarded'
                                                ? Colors.green
                                                : status == 'pending'
                                                    ? Colors.orange
                                                    : Colors.grey;

                                        return Container(
                                          padding: const EdgeInsets.all(14),
                                          margin:
                                              const EdgeInsets.only(bottom: 10),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(13),
                                            border: Border.all(
                                                color: AppColors.primary,
                                                width: 1),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Top row: names + status badge
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Container(
                                                    width: 40,
                                                    height: 40,
                                                    decoration: BoxDecoration(
                                                      color: AppColors.primary
                                                          .withOpacity(0.12),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(
                                                      Icons
                                                          .person_outline_rounded,
                                                      color: AppColors.primary,
                                                      size: 20,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          item.referrerName ??
                                                              '-',
                                                          style:
                                                              const TextStyle(
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            fontSize: 14,
                                                            color: AppColors
                                                                .blackTemp,
                                                          ),
                                                        ),
                                                        if (item.friendName !=
                                                                null &&
                                                            item.friendName!
                                                                .isNotEmpty)
                                                          Text(
                                                            "Friend: ${item.friendName}",
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 12,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                  // Status badge
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: statusColor
                                                          .withOpacity(0.12),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
                                                    ),
                                                    child: Text(
                                                      item.status ?? '-',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: statusColor,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 10),
                                              const Divider(height: 1),
                                              const SizedBox(height: 10),
                                              // Bonus row
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _bonusTile(
                                                      "Your Bonus",
                                                      "₹ ${item.referralBonus ?? '0'}",
                                                      Colors.green,
                                                      CrossAxisAlignment.start,
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: _bonusTile(
                                                      "Friend Bonus",
                                                      "₹ ${item.friendBonus ?? '0'}",
                                                      Colors.blue,
                                                      CrossAxisAlignment.end,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              // Date row
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons
                                                        .calendar_today_outlined,
                                                    size: 12,
                                                    color: Colors.grey,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    formattedDate,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bonusTile(String label, String value, Color color,
      [CrossAxisAlignment align = CrossAxisAlignment.start]) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
