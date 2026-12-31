import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Helper/Colors.dart';
import '../../Helper/auth_session.dart';
import '../../Helper/nointernetcreen.dart';
import '../auth/loginScreen.dart';
import '../homepage/homePage.dart';
import 'IntroScreen.dart';

class SplashScr extends StatefulWidget {
  const SplashScr({Key? key}) : super(key: key);

  @override
  State<SplashScr> createState() => _SplashScrState();
}

class _SplashScrState extends State<SplashScr> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    internetConnection();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.width,
      width: MediaQuery.of(context).size.width,
      color: AppColors.whiteTemp,
      child: Center(
        child: Container(
          height: MediaQuery.of(context).size.width * 0.55,
          width: MediaQuery.of(context).size.width * 0.55,
          decoration: const BoxDecoration(
              image: DecorationImage(
            image: AssetImage('assets/images/splash logo.png'),
          )),
        ),
      ),
    );
  }

  var userId;

  // void sessionmanage() {
  //   Future.delayed(
  //     Duration(seconds: 3),
  //     () async {
  //       final SharedPreferences prefs = await SharedPreferences.getInstance();
  //       userId = prefs.getString('userId');
  //       print(userId);
  //       print(userId.runtimeType);
  //
  //       if (userId == null) {
  //         Navigator.pushReplacement(
  //             context,
  //             MaterialPageRoute(
  //               builder: (context) => IntroScreen(),
  //             ));
  //         // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Dashboard(),));
  //       } else {
  //         Navigator.pushReplacement(
  //             context,
  //             MaterialPageRoute(
  //               builder: (context) => HomeScr(),
  //             ));
  //       }
  //     },
  //   );
  // }
  void sessionmanage() {
    Future.delayed(
      Duration(seconds: 3),
      () async {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        userId = prefs.getString('userId');
        if (userId != null && AuthSession.token == null) {
          // Logged in with an older version of the app: log in once more.
          await prefs.remove('userId');
          userId = null;
        }
        final bool introSeen = prefs.getBool(introSeenKey) ?? false;
        if (!mounted) return;

        if (userId == null) {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                // The introduction is shown only the first time
                builder: (context) =>
                    introSeen ? const LoginPage() : IntroScreen(),
              ));
        } else {
          // Agar user logged in hai to directly Home par jao
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => HomeScr(),
              ));
        }
      },
    );
  }

  void internetConnection({int attempt = 1}) async {
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 10));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        sessionmanage();
      }
    } catch (e) {
      // The first lookup can fail for a moment right after the app is started.
      if (e is SocketException && attempt < 3) {
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) internetConnection(attempt: attempt + 1);
        return;
      }
      // No connection or the lookup timed out.
      if (!mounted) return;
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => Internetcheck(),
          ));
    }
  }
}
