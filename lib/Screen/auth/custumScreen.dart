import 'package:flutter/material.dart';

import '../../Helper/Colors.dart';
import '../../Helper/responsive.dart';
import '../notification/notification.dart';

Widget customAuthDegine(
  BuildContext context,
  String imagePath,
) {
  return Stack(
    children: [
      Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20)),
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
            // Define the colors
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(top: Responsive.headerOffset(context)),
              child: SizedBox(
                  height: Responsive.logoSize(context),
                  width: Responsive.logoSize(context),
                  child: Image.asset(imagePath.toString(), fit: BoxFit.contain)),
            ),
          ],
        ),
      ),
      Container(
        // padding:  EdgeInsets.only(top: MediaQuery.of(context).size.height/3.18),
        padding: EdgeInsets.only(
          top: Responsive.backgroundCardTop(
              context, OverlayCardType.authLogin),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget customAuthDegineforForget(
  BuildContext context,
) {
  return Stack(
    children: [
      Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20)),
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
            // Define the colors
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(right: 20, left: 20, top: 20),
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height / 19,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(
                        Icons.arrow_back_ios,
                        semanticLabel: 'Back',
                        color: AppColors.whiteTemp,
                        size: 20,
                      )),
                  const Text(
                    "Forgot Password",
                    style: TextStyle(
                        fontSize: 20,
                        color: AppColors.whiteTemp,
                        fontWeight: FontWeight.w500),
                  ),
                  SizedBox()
                ],
              ),
              SizedBox(
                height: 15,
              ),
              const Text(
                "Enter your registered mobile number or email. We will send you an OTP to reset your password.",
                style: TextStyle(fontSize: 12, color: AppColors.whiteTemp),
              )
            ],
          ),
        ),
      ),
      Container(
        // padding:  EdgeInsets.only(top: MediaQuery.of(context).size.height/3.18),
        padding: EdgeInsets.only(
          top: Responsive.backgroundCardTop(
              context, OverlayCardType.authForget),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget customAuthDegineforverifie(
  BuildContext context,
) {
  return Stack(
    children: [
      Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20)),
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
            // Define the colors
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(right: 20, left: 20, top: 20),
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height / 19,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(
                        Icons.arrow_back_ios,
                        semanticLabel: 'Back',
                        color: AppColors.whiteTemp,
                        size: 20,
                      )),
                  const Text(
                    "Verification",
                    style: TextStyle(
                        fontSize: 20,
                        color: AppColors.whiteTemp,
                        fontWeight: FontWeight.w500),
                  ),
                  SizedBox()
                ],
              ),
              // SizedBox(height: 15,),
              // Text("There are many variations of passages of Lorem Ipsum available, but the majority have suffered alteration in some form, by injected humour, or randomised words which don't look even slightly believable.",style: TextStyle(fontSize: 12,color: AppColors.whiteTemp),)
            ],
          ),
        ),
      ),
      Container(
        // padding:  EdgeInsets.only(top: MediaQuery.of(context).size.height/3.18),
        padding: EdgeInsets.only(
          top: Responsive.backgroundCardTop(
              context, OverlayCardType.authVerify),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget customchangepassword(
  BuildContext context,
) {
  return Stack(
    children: [
      Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20)),
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
            // Define the colors
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(right: 20, left: 20, top: 20),
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height / 19,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(
                        Icons.arrow_back_ios,
                        semanticLabel: 'Back',
                        color: AppColors.whiteTemp,
                        size: 20,
                      )),
                  const Text(
                    "Create Password",
                    style: TextStyle(
                        fontSize: 20,
                        color: AppColors.whiteTemp,
                        fontWeight: FontWeight.w500),
                  ),
                  SizedBox()
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              const Text(
                "Set a new password for your account.",
                style: TextStyle(fontSize: 12, color: AppColors.whiteTemp),
              )
            ],
          ),
        ),
      ),
      Container(
        // padding:  EdgeInsets.only(top: MediaQuery.of(context).size.height/3.18),
        padding: EdgeInsets.only(
          top: Responsive.backgroundCardTop(
              context, OverlayCardType.authForget),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget customAuthDegineforprofle(
  BuildContext context,
) {
  return Stack(
    children: [
      Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20)),
            color: AppColors.primary),
        child: Padding(
          padding: const EdgeInsets.only(right: 20, left: 20, top: 20),
          child: Column(
            children: [
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                      onTap: () {
                        // This page is a tab of the start screen, so there may be
                        // nothing below it: ask for exit instead of popping it.
                        Navigator.maybePop(context);
                      },
                      child: const Icon(
                        Icons.arrow_back_ios,
                        semanticLabel: 'Back',
                        color: AppColors.whiteTemp,
                        size: 20,
                      )),
                  const Text(
                    "My Profile",
                    style: TextStyle(
                        fontSize: 20,
                        color: AppColors.whiteTemp,
                        fontWeight: FontWeight.w500),
                  ),
                  SizedBox()
                ],
              ),
            ],
          ),
        ),
      ),
      Container(
        // padding:  EdgeInsets.only(top: MediaQuery.of(context).size.height/3.18),
        padding: EdgeInsets.only(
          top: Responsive.backgroundCardTop(context, OverlayCardType.profile),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget customdecorationFORScr(BuildContext context, String titlee) {
  return Stack(
    children: [
      Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20)),
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primary],
            // Define the colors
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(right: 20, left: 20, top: 10),
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height / 60,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(
                      Icons.arrow_back_ios,
                      semanticLabel: 'Back',
                      color: AppColors.whiteTemp,
                      size: 20,
                    ),
                  ),
                  Text(
                    titlee,
                    style: const TextStyle(
                        fontSize: 20,
                        color: AppColors.whiteTemp,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox()
                ],
              ),
            ],
          ),
        ),
      ),
      Container(
        // padding:  EdgeInsets.only(top: MediaQuery.of(context).size.height/3.18),
        padding: EdgeInsets.only(
          top: Responsive.backgroundCardTop(
              context, OverlayCardType.secondary),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              // Top-left corner radius
              topRight: Radius.circular(30),
              // Bottom-right corner with no rounding
            ),
          ),
        ),
      ),
    ],
  );
}

Widget customdwithoutBackScr(BuildContext context, String titlee,
    {bool showBack = false}) {
  return Stack(
    children: [
      Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20)),
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
            // Define the colors
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(right: 20, left: 20, top: 20),
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height / 55,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (showBack)
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(
                        Icons.arrow_back_ios,
                        semanticLabel: 'Back',
                        color: AppColors.whiteTemp,
                        size: 20,
                      ),
                    )
                  else
                    const SizedBox(),
                  Text(
                    titlee,
                    style: const TextStyle(
                        fontSize: 20,
                        color: AppColors.whiteTemp,
                        fontWeight: FontWeight.w500),
                  ),
                  // Same width as the icon, so the title stays centred.
                  SizedBox(width: showBack ? 20 : 0)
                ],
              ),
            ],
          ),
        ),
      ),
      Container(
        // padding:  EdgeInsets.only(top: MediaQuery.of(context).size.height/3.18),
        padding: EdgeInsets.only(
          top: Responsive.backgroundCardTop(
              context, OverlayCardType.bookingManagement),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget customdecorationhomeScreen(BuildContext context, String titlee) {
  return Stack(
    children: [
      Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20)),
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
            // Define the colors
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(right: 20, left: 20, top: 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(
                    width: 20,
                  ),
                  Text(
                    titlee,
                    style: const TextStyle(
                        fontSize: 20,
                        color: AppColors.whiteTemp,
                        fontWeight: FontWeight.w500),
                  ),
                  InkWell(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationScr(),
                            ));
                      },
                      child: const Icon(
                        Icons.notifications,
                        color: AppColors.whiteTemp,
                      ))
                ],
              ),
            ],
          ),
        ),
      ),
      Container(
        // padding:  EdgeInsets.only(top: MediaQuery.of(context).size.height/3.18),
        padding: EdgeInsets.only(
          top: Responsive.backgroundCardTop(
              context, OverlayCardType.homeHeader),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget orderdetailsCustom(BuildContext context, String titlee) {
  return Stack(
    children: [
      Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20)),
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
            // Define the colors
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(right: 20, left: 20, top: 20),
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height / 55,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(
                        Icons.arrow_back_ios,
                        semanticLabel: 'Back',
                        color: AppColors.whiteTemp,
                        size: 20,
                      )),
                  Text(
                    titlee,
                    style: const TextStyle(
                        fontSize: 20,
                        color: AppColors.whiteTemp,
                        fontWeight: FontWeight.w500),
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
                    child: const Icon(
                      Icons.notifications,
                      color: AppColors.whiteTemp,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      Container(
        // padding:  EdgeInsets.only(top: MediaQuery.of(context).size.height/3.18),
        padding: EdgeInsets.only(
          top: Responsive.backgroundCardTop(
              context, OverlayCardType.orderDetails),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
        ),
      ),
    ],
  );
}
