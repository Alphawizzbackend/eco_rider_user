import 'package:eco_rider_user/Screen/notification/notification.dart';
import 'package:eco_rider_user/Screen/profile/updateProfile.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/auth_session.dart';
import '../../Helper/extension.dart';
import '../../Helper/image_helper.dart';
import '../../Helper/responsive.dart';
import '../../Widget/responsive_layout.dart';
import '../../Helper/loadingwidget.dart';
import '../../Widget/custom_app_button.dart';
import '../../Widget/delete_account.dart';
import '../Mybooking/mybookingScreen.dart';
import '../auth/custumScreen.dart';
import '../auth/loginScreen.dart';
import '../changepasswordinHome/changepasswordinhome.dart';
import '../faq/faqScreen.dart';
import '../privecy/privecy.dart';
import '../splash/IntroScreen.dart';
import '../support/customerSupport.dart';
import '../termcondition/termCondition.dart';
import '../tranjection/gettranjection.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({Key? key}) : super(key: key);

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> with SafeSetState {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getuserdata();
  }

  @override
  Widget build(BuildContext context) {
    return !isloading
        ? Stack(
            children: [
              customAuthDegineforprofle(context),
              ResponsiveFillCard(
                type: OverlayCardType.profile,
                scrollable: false,
                child: Column(children: [
                  SizedBox(
                    height: Responsive.isSmallPhone(context) ? 12 : 20,
                  ),
                  Text(
                    name ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: AppColors.blackTemp,
                        fontSize: 17),
                  ),
                  Text(
                    "${email ?? ""}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.tabtextColor, fontSize: 14),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(children: [
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const UpdateProfile(),
                              ),
                            );
                          },
                          child: tabProfile(context, "Update Profile"),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NotificationScr(),
                              ),
                            );
                          },
                          child: tabProfile(context, "Notifications"),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      Tranjection(walletBalance: walletAmount),
                                ));
                          },
                          child: tabProfile(context, "Wallet"),
                        ),
                        InkWell(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const MyblookingScr(),
                                  ));
                            },
                            child: tabProfile(context, "My Booking")),
                        InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ChangePasswordinHome(),
                                ),
                              );
                            },
                            child: tabProfile(context, "Change Password")),
                        InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const PrivecyScr(),
                                ),
                              );
                            },
                            child: tabProfile(context, 'Privacy Policy')),
                        InkWell(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TermsConditionScrr(),
                                  ));
                            },
                            child: tabProfile(context, 'Terms & Conditions')),
                        InkWell(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => FaqsScrr(),
                                  ));
                            },
                            child: tabProfile(context, 'FAQs')),
                        InkWell(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SupportScr(),
                                  ));
                            },
                            child: tabProfile(context, 'Customer Support')),
                        InkWell(
                            onTap: _deleteAccount,
                            child: tabProfile(context, 'Delete Account')),
                        SizedBox(
                          height: MediaQuery.of(context).size.height / 9,
                        ),
                        InkWell(
                            onTap: () {
                              showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text("Confirm Logout"),
                                      content:
                                          const Text("Are you sure you want to logout?"),
                                      actions: <Widget>[
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary),
                                          child: const Text("YES"),
                                          onPressed: () async {
                                            await sessionremove();
                                            if (!context.mounted) return;
                                            Navigator.pushAndRemoveUntil(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const LoginPage(),
                                                ),
                                                (route) => false);
                                          },
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary),
                                          child: const Text("NO"),
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                        )
                                      ],
                                    );
                                  });
                            },
                            child: CustomButton(textt: "Logout")),
                      ]),
                    ),
                  )
                ]),
              ),
              Positioned(
                top: Responsive.cardTop(context, OverlayCardType.profile) * 0.55,
                left: 20,
                right: 20,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.transparent,
                          border:
                              Border.all(color: AppColors.primary, width: 2)),
                      child: Center(
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.transparent,
                          child: buildAvatar(imagepath, radius: 45),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        : Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Center(
              child: LoadingWidget2(context),
            ),
          );
  }

  Widget tabProfile(BuildContext context, String tabName) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      elevation: 2,
      child: Container(
        height: 50,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          SizedBox(
            width: 15,
          ),
          Text(
            "${tabName}",
            style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.tabtextColor,
                fontSize: 15),
          ),
          Spacer(),
          Icon(
            Icons.arrow_forward_ios,
            color: AppColors.blackTemp,
            size: 16,
          ),
          SizedBox(
            width: 5,
          ),
        ]),
      ),
    );
  }

  String? name;
  String? email;
  String? walletAmount;
  String? imagepath;
  String? id;
  bool isloading = false;

  getuserdata() async {
    setState(() {
      isloading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');

    var param = {
      'user_id': userId.toString(),
    };

    apiBaseHelper.postAPICall(getprofileurl, param).then(
      (getDta) {
        bool error = getDta['status'];
        String msg = getDta['message'];
        if (error == true) {
          setState(() {
            name = getDta['data']['username']?.toString();
            email = getDta['data']['email']?.toString();
            imagepath = (getDta['data']['user_image'] ??
                    getDta['data']['image_path'])
                ?.toString();
            walletAmount = getDta['data']['wallet_amount'].toString();
            id = getDta['data']['city_id'].toString();

            setState(() {
              isloading = false;
            });
          });
        } else {
          setState(() {
            isloading = false;
          });
        }
      },
    ).catchError((_) {
      setState(() {
        isloading = false;
      });
    });
  }

  Future<void> _deleteAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final String userId = prefs.getString('userId') ?? '';
    if (!mounted) return;
    final deleted = await askDeleteAccount(
        context,
        (confirmed) => apiBaseHelper.postAPICall(deleteAccounturl, {
              'user_id': userId,
              if (confirmed) 'confirm_balance_loss': '1',
            }));
    if (!deleted) return;
    // The login ended on the server together with the account
    await AuthSession.clear();
    await prefs.remove('userId');
    await prefs.setBool(introSeenKey, true);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false);
  }

  Future<void> sessionremove() async {
    await AuthSession.logout();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(introSeenKey, true);

    await prefs.remove("userId");
  }
}
