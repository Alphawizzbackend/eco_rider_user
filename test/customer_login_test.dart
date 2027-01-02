// @dart=3.0
// Login, signup, forgot and change password, and session handling, against a fake server.
import 'dart:convert';
import 'dart:io';

import 'package:eco_rider_user/Api%20services/api_services/apiConstants.dart';
import 'package:eco_rider_user/Helper/auth_session.dart';
import 'package:eco_rider_user/Helper/test_otp.dart';
import 'package:eco_rider_user/Screen/auth/changepassword.dart';
import 'package:eco_rider_user/Screen/auth/forgetPassword.dart';
import 'package:eco_rider_user/Screen/auth/loginMobile.dart';
import 'package:eco_rider_user/Screen/auth/loginScreen.dart';
import 'package:eco_rider_user/Screen/auth/signUp.dart';
import 'package:eco_rider_user/Screen/auth/verifyOtp.dart';
import 'package:eco_rider_user/Screen/changepasswordinHome/changepasswordinhome.dart';
import 'package:eco_rider_user/Widget/custom_app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Requests the app sent, and the answer for each endpoint (last url part).
final sent = <http.Request>[];
final answers = <String, (int, Map)>{};
final ended = <String>[];

http.Client fakeServer() => MockClient((request) async {
      sent.add(request);
      await Future.delayed(const Duration(milliseconds: 50));
      final (code, body) = answers[request.url.pathSegments.last] ??
          (200, {'status': false, 'message': 'no answer set'});
      return http.Response(jsonEncode(body), code);
    });

http.Request last(String endpoint) =>
    sent.lastWhere((r) => r.url.pathSegments.last == endpoint);

void appTest(String name, Future<void> Function(WidgetTester t) body,
        {Size size = const Size(780, 1700)}) =>
    testWidgets(
        name,
        (t) => http.runWithClient(() async {
              t.view.devicePixelRatio = 2;
              t.view.physicalSize = size;
              addTearDown(t.view.reset);
              await body(t);
              // Let messages and countdown timers finish.
              await t.pumpWidget(const SizedBox());
              await t.pump(const Duration(seconds: 5));
            }, () => AuthClient(fakeServer())));

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> open(WidgetTester t, Widget page) async {
  await t.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Poppins'), home: page));
  await settle(t);
}

Future<void> tapButton(WidgetTester t, String title) async {
  final button = find.widgetWithText(CustomButton, title);
  await t.ensureVisible(button);
  await t.tap(button);
  await settle(t);
}

void main() {
  // The default test font is twice as wide as the real one.
  setUpAll(() async {
    final font = FontLoader('Poppins')
      ..addFont(Future.value(ByteData.sublistView(
          File('assets/font/Poppins-Regular.ttf').readAsBytesSync())))
      ..addFont(Future.value(ByteData.sublistView(
          File('assets/font/Poppins-Bold.ttf').readAsBytesSync())));
    await font.load();
  });

  setUp(() async {
    sent.clear();
    answers.clear();
    ended.clear();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AuthSession.clear();
    AuthSession.onEnded = ended.add;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('PonnamKarthik/fluttertoast'), (_) async => true);
  });

  appTest('login: the OTP is not shown and is checked by the server', (t) async {
    answers['login'] = (200, {'status': true, 'message': 'OTP sent successfully.', 'resend_after': 60});
    await open(t, const LoginPage());
    await t.enterText(find.byType(TextFormField), '9200011111');
    await tapButton(t, 'Get OTP');
    expect(find.byType(VerifyOtp), findsOneWidget);
    expect(find.textContaining('OTP:'), findsNothing);
    await tapButton(t, 'Submit');
    expect(find.text('Please enter the 6 digit OTP'), findsOneWidget);

    answers['otp_varify'] = (200, {'status': false, 'message': 'Wrong or expired OTP.'});
    await t.enterText(find.byType(PinCodeTextField), '111111');
    await tapButton(t, 'Submit');
    expect(last('otp_varify').bodyFields['otp'], '111111');
    expect(find.text('Wrong or expired OTP.'), findsOneWidget);
    expect(AuthSession.token, isNull);
    expect((await SharedPreferences.getInstance()).getString('userId'), isNull);
  });

  appTest('test build: every OTP page shows the TEST OTP; without the key none does', (t) async {
    addTearDown(() {
      TestOtp.key = '';
      TestOtp.code.value = null;
    });
    (int, Map) sentWith(String otp) => (200, {'status': true, 'message': 'OTP sent successfully.', 'resend_after': 2, 'test_otp': otp});
    answers['login'] = sentWith('112233');
    await open(t, const LoginPage());
    await t.enterText(find.byType(TextFormField), '9200011111');
    await tapButton(t, 'Get OTP');
    expect(find.byType(VerifyOtp), findsOneWidget);
    expect(find.textContaining('112233'), findsNothing);
    expect(last('login').headers.containsKey('X-Test-Otp-Key'), isFalse);

    TestOtp.key = 'k1';
    await t.pumpWidget(const SizedBox());
    await open(t, const LoginPage());
    await t.enterText(find.byType(TextFormField), '9200011111');
    await tapButton(t, 'Get OTP');
    expect(find.text('TEST OTP: 112233'), findsOneWidget);
    expect(last('login').headers['X-Test-Otp-Key'], 'k1');

    // The code is not filled in, and a wrong or expired one is refused.
    await tapButton(t, 'Submit');
    expect(find.text('Please enter the 6 digit OTP'), findsOneWidget);
    answers['otp_varify'] = (200, {'status': false, 'message': 'Wrong or expired OTP.'});
    await t.enterText(find.byType(PinCodeTextField), '999999');
    await tapButton(t, 'Submit');
    expect(find.text('Wrong or expired OTP.'), findsOneWidget);
    expect(AuthSession.token, isNull);

    // Resend shows the new code; a refused resend keeps the code that still works.
    for (final (answer, code) in [
      (sentWith('112244'), '112244'),
      ((200, {'status': false, 'message': 'Please wait.'}), '112244'),
    ]) {
      answers['login'] = answer;
      await t.pump(const Duration(seconds: 61));
      await settle(t);
      await t.ensureVisible(find.text('Resend'));
      await t.tap(find.text('Resend'));
      await settle(t);
      expect(find.text('TEST OTP: $code'), findsOneWidget);
      expect(find.text('TEST OTP: 112233'), findsNothing);
    }

    answers['forgot_password_send_otp'] = sentWith('223344');
    await t.pumpWidget(const SizedBox());
    await open(t, const forgotPassword());
    await t.enterText(find.byType(TextFormField), '9200011111');
    await tapButton(t, 'Submit');
    expect(find.text('TEST OTP: 223344'), findsOneWidget);
  });

  appTest('six OTP boxes fit on a narrow phone', (t) async {
    await open(t, VerifyOtp(isLogin: true, Mobile: '9200011111', isFrom: 'login'));
    expect(t.takeException(), isNull);
  }, size: const Size(640, 1136));

  appTest('a resend that is refused does not restart the countdown', (t) async {
    answers['login'] = (200, {'status': false, 'message': 'Too many OTP requests.'});
    await open(t, VerifyOtp(isLogin: true, Mobile: '9200011111', isFrom: 'login'));
    for (var i = 0; i < 62; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await t.ensureVisible(find.text('Resend'));
    await t.tap(find.text('Resend'));
    await settle(t);
    expect(find.text('Resend'), findsOneWidget);
  });

  appTest('signup: a correct OTP gives the token for the form', (t) async {
    answers['check_mobile'] = (200, {'status': true, 'message': 'Otp sent successfully'});
    answers['verify_signup_otp'] = (200, {'status': true, 'message': 'ok', 'signup_token': 'sig-1'});
    await open(t, const LoginMobile());
    await t.enterText(find.byType(TextFormField), '9200044444');
    await tapButton(t, 'Send OTP');
    await t.enterText(find.byType(PinCodeTextField), '222222');
    await tapButton(t, 'Submit');
    expect(last('verify_signup_otp').bodyFields, {'mobile': '9200044444', 'otp': '222222'});
    final page = t.widget<SignUpScr>(find.byType(SignUpScr));
    expect((page.mobile, page.signupToken), ('9200044444', 'sig-1'));
    expect(find.byType(VerifyOtp), findsNothing);
  });

  appTest('forgot password: identifier, OTP, new password, login page', (t) async {
    await AuthSession.save('tok-1');
    SharedPreferences.setMockInitialValues({'userId': '7'});
    answers['forgot_password_send_otp'] = (200, {'status': true, 'message': 'If this account is registered, an OTP was sent.'});
    answers['forgot_password_verify_otp'] = (200, {'status': true, 'message': 'ok', 'reset_token': 'res-1'});
    answers['apiForgotPassword'] = (200, {'status': true, 'message': 'Your password was changed. Please log in.'});
    await open(t, const forgotPassword());
    await t.enterText(find.byType(TextFormField), 'abc');
    await tapButton(t, 'Submit');
    expect(sent, isEmpty);
    await t.enterText(find.byType(TextFormField), '9200055555');
    await tapButton(t, 'Submit');
    await t.enterText(find.byType(PinCodeTextField), '333333');
    await tapButton(t, 'Submit');
    expect(last('forgot_password_verify_otp').bodyFields, {'identifier': '9200055555', 'otp': '333333'});
    expect(find.byType(ChangePassword), findsOneWidget);

    final n = sent.length;
    await t.enterText(find.byType(TextFormField).at(0), 'short');
    await t.enterText(find.byType(TextFormField).at(1), 'short');
    await tapButton(t, 'Submit');
    expect(sent.length, n);
    await t.enterText(find.byType(TextFormField).at(0), 'Long Pass 12345');
    await t.enterText(find.byType(TextFormField).at(1), 'Long Pass 12345');
    await tapButton(t, 'Submit');
    expect(last('apiForgotPassword').bodyFields,
        {'reset_token': 'res-1', 'password': 'Long Pass 12345', 'confirm_password': 'Long Pass 12345'});
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Your password was changed. Please log in.'), findsOneWidget);
    expect(AuthSession.token, isNull);
    expect((await SharedPreferences.getInstance()).getString('userId'), isNull);
  });

  appTest('change password sends the token, long passwords are not cut', (t) async {
    await AuthSession.save('tok-1');
    SharedPreferences.setMockInitialValues({'userId': '7'});
    answers['changePassword'] = (200, {'status': true, 'message': 'ok'});
    await open(t, const ChangePasswordinHome());
    await t.enterText(find.byType(TextFormField).at(0), 'Old password 1');
    await t.enterText(find.byType(TextFormField).at(1), 'New password 123');
    await t.enterText(find.byType(TextFormField).at(2), 'New password 123');
    await tapButton(t, 'Submit');
    final request = last('changePassword');
    expect(request.headers['Authorization'], 'Bearer tok-1');
    expect(request.bodyFields, {'user_id': '7', 'old_password': 'Old password 1', 'new_password': 'New password 123'});
    await t.ensureVisible(find.text('Forgot or never set a password?'));
    await t.tap(find.text('Forgot or never set a password?'));
    await settle(t);
    expect(find.byType(forgotPassword), findsOneWidget);
  });

  test('the token goes to our server only, and a 401 ends the login once', () async {
    await AuthSession.save('tok-1');
    await AuthSession.load();
    expect(AuthSession.token, 'tok-1');
    SharedPreferences.setMockInitialValues({'userId': '7'});
    final client = AuthClient(fakeServer());
    await client.get(Uri.parse('https://maps.example.com/x'));
    expect(sent.last.headers.containsKey('Authorization'), isFalse);
    answers['get_profile'] = (401, {'status': false, 'message': 'Please log in again.', 'auth_error': 'session_ended'});
    final r = await Future.wait([for (var i = 0; i < 3; i++) client.post(Uri.parse('${baseUrl}get_profile'))]);
    expect(r.every((x) => x.statusCode == 401 && jsonDecode(x.body)['status'] == false), isTrue);
    expect(ended, ['Please log in again.']);
    expect(AuthSession.token, isNull);
    expect((await SharedPreferences.getInstance()).getString('userId'), isNull);
  });

  test('the test key goes to our server only, and only when it is set', () async {
    addTearDown(() => TestOtp.key = '');
    final client = AuthClient(fakeServer());
    await client.post(Uri.parse('${baseUrl}login'));
    expect(sent.last.headers.containsKey('X-Test-Otp-Key'), isFalse);
    TestOtp.key = 'k1';
    await client.post(Uri.parse('${baseUrl}login'));
    expect(sent.last.headers['X-Test-Otp-Key'], 'k1');
    expect(sent.last.headers.containsKey('Authorization'), isFalse);
    await client.get(Uri.parse('https://maps.example.com/x'));
    expect(sent.last.headers.containsKey('X-Test-Otp-Key'), isFalse);
  });

  test('a code in any other field is never kept', () {
    addTearDown(() => TestOtp.key = '');
    TestOtp.key = 'k1';
    TestOtp.read({'status': true, 'message': 'OTP sent successfully.', 'data': 4321});
    TestOtp.read({'status': true, 'message': 'Otp sent successfully', 'otp': 5678});
    expect(TestOtp.code.value, isNull);
    TestOtp.read({'status': true, 'message': 'OTP sent', 'resend_after': 60, 'otp': 5678});
    expect(TestOtp.code.value, isNull);
  });

  test('a 403 does not end the login; logout tells the server', () async {
    await AuthSession.save('tok-1');
    answers['get_profile'] = (403, {'status': false, 'message': 'You can only use your own account.'});
    await http.runWithClient(() async {
      await http.post(Uri.parse('${baseUrl}get_profile'));
      expect(AuthSession.token, 'tok-1');
      await AuthSession.logout();
    }, () => AuthClient(fakeServer()));
    expect(last('logout_customer').headers['Authorization'], 'Bearer tok-1');
    expect(AuthSession.token, isNull);
  });

  test('password rules', () {
    for (final bad in ['', 'a1', 'abcdefgh', '12345678', 'é1' * 30]) {
      expect(passwordError(bad), isNotNull, reason: bad);
    }
    expect(passwordError('New <Pass> 12'), isNull);
  });
}
