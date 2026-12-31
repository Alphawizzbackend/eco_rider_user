// The input rules of the forms and the profile edit dialog.
import 'dart:io';

import 'package:eco_rider_user/Helper/validators.dart';
import 'package:eco_rider_user/Screen/auth/forgetPassword.dart';
import 'package:eco_rider_user/Screen/auth/loginScreen.dart';
import 'package:eco_rider_user/Screen/profile/updateProfile.dart';
import 'package:eco_rider_user/Widget/custom_app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final requests = <http.BaseRequest>[];

http.Client server() => MockClient((request) async {
      requests.add(request);
      return http.Response(
          request.url.path.endsWith('apigetCity')
              ? '{"status":false,"data":[]}'
              : '{"status":true,"message":"ok","data":{"username":"Old 1","email":"old@example.com",'
                  '"mobile":"9000000001","gender":"male","dob":"0000-00-00","city_id":"1"}}',
          200);
    });

Future<void> open(WidgetTester t, Widget page) async {
  t.view.devicePixelRatio = 2;
  t.view.physicalSize = const Size(900, 2200);
  addTearDown(t.view.reset);
  requests.clear();
  SharedPreferences.setMockInitialValues({'userId': '1'});
  await t.pumpWidget(
      MaterialApp(theme: ThemeData(fontFamily: 'Poppins'), home: page));
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Every value of the list passes or fails the check.
void allOk(String? Function(String?) check, List<String> values) {
  for (final v in values) {
    expect(check(v), isNull, reason: '"$v" should be accepted');
  }
}

void allBad(String? Function(String?) check, List<String?> values) {
  for (final v in values) {
    expect(check(v), isNotNull, reason: '"$v" should be refused');
  }
}

String typed(List<TextInputFormatter> rules, String text) {
  var value = TextEditingValue(text: text);
  for (final rule in rules) {
    value = rule.formatEditUpdate(TextEditingValue.empty, value);
  }
  return value.text;
}

void main() {
  // The default test font is twice as wide as the real one.
  setUpAll(() => (FontLoader('Poppins')
        ..addFont(Future.value(ByteData.sublistView(
            File('assets/font/Poppins-Regular.ttf').readAsBytesSync()))))
      .load());

  test('mobile number', () {
    allOk(Validators.mobile, [
      '9876543210',
      '6000000000',
      ' 9876543210 ',
      '+91 98765 43210',
      '09876543210'
    ]);
    allBad(Validators.mobile, [
      null,
      '',
      'null',
      '12345',
      '5876543210',
      '98765432101',
      '98765abcde',
      '9876543210 1'
    ]);
    expect(Validators.mobileDigits('+91 98765-43210'), '9876543210');
    expect(Validators.mobileDigits('test@example.com'), '');
  });

  test('a pasted number keeps its 10 digits', () {
    expect(typed(Validators.mobileInput, '+91 98765 43210'), '9876543210');
    expect(typed(Validators.mobileInput, '098765 43210'), '9876543210');
    expect(typed(Validators.mobileInput, '9198765'), '9198765');
    expect(typed(Validators.mobileInput, '98a7'), '987');
    expect(typed(Validators.mobileInput, '98765432109999'), '9876543210');
  });

  test('name', () {
    allOk(Validators.name, [
      'Om',
      'Ravi Kumar',
      "D'Souza",
      'A. P. J. Abdul Kalam',
      'Anne-Marie',
      'José'
    ]);
    allBad(Validators.name, [
      null,
      '',
      '   ',
      'null',
      'A',
      '12345',
      'Ravi1',
      '<b>Ravi</b>',
      '...',
      'रवि',
      'a' * 51
    ]);
  });

  test('email', () {
    allOk(Validators.email, [
      'a@b.in',
      'first.last+tag@mail.example.com',
      ' test@example.com ',
      'x@example.technology'
    ]);
    allBad(Validators.email, [
      null,
      '',
      'test',
      'test@',
      '@example.com',
      'a b@example.com',
      'a..b@example.com',
      '.a@example.com',
      'a.@example.com',
      'a@b',
      '<script>@example.com',
      '${'a' * 100}@example.com'
    ]);
    expect(Validators.email('${'a' * 45}@example.com', max: 50), isNotNull);
  });

  test('OTP', () {
    expect(Validators.otp('123456', 6), isNull);
    expect(Validators.otp('0000', 4), isNull);
    for (final v in [null, '', '12345', '1234567', '12a456', '12 456']) {
      expect(Validators.otp(v, 6), isNotNull);
    }
    expect(typed(Validators.digits(4), '1a2b3c4d5'), '1234');
  });

  test('referral code is optional', () {
    allOk(Validators.referralCode, ['', 'ECO123', 'ab_c-9']);
    allBad(Validators.referralCode, ['ABC DEF', "x' OR 1", 'A' * 12]);
  });

  test('an old value that was not changed stays allowed', () {
    expect(Validators.ifChanged('R4vi', 'R4vi', Validators.name), isNull);
    expect(Validators.ifChanged(' R4vi ', 'R4vi', Validators.name), isNull);
    expect(Validators.ifChanged('R5vi', 'R4vi', Validators.name), isNotNull);
    expect(Validators.ifChanged('', '', Validators.name), isNotNull);
    expect(Validators.ifChanged('null', 'null', Validators.name), isNotNull);
  });

  testWidgets(
      'login: a pasted number works, a short one sends nothing',
      (t) => http.runWithClient(() async {
            await open(t, const LoginPage());
            await t.enterText(find.byType(TextFormField), '12345');
            await t.tap(find.widgetWithText(CustomButton, 'Get OTP'));
            await t.pump();
            expect(
                find.text('Please Enter Valid Mobile Number'), findsOneWidget);
            expect(requests, isEmpty);
            await t.enterText(find.byType(TextFormField), '+91 98765 43210');
            expect(find.text('9876543210'), findsOneWidget);
          }, server));

  testWidgets(
      'forgot password: a wrong text sends nothing',
      (t) => http.runWithClient(() async {
            await open(t, const forgotPassword());
            await t.enterText(find.byType(TextFormField), 'ann@cust.test');
            await t.tap(find.widgetWithText(CustomButton, 'Submit'));
            await t.pump();
            expect(find.text('Please enter the mobile number'), findsOneWidget);
            expect(requests, isEmpty);
          }, server));

  testWidgets(
      'profile: the edit dialog shows the error under the field',
      (t) => http.runWithClient(() async {
            await open(t, const UpdateProfile());
            expect(find.text('Old 1'), findsOneWidget);
            // "0000-00-00" is no date of birth.
            expect(find.textContaining('-0001'), findsNothing);
            await t.tap(find.text('Old 1'));
            await t.pumpAndSettle();
            final field = find.descendant(
                of: find.byType(AlertDialog),
                matching: find.byType(TextFormField));
            // The old name is allowed as long as it is not changed.
            await t.tap(find.text('Save'));
            await t.pumpAndSettle();
            expect(find.byType(AlertDialog), findsNothing);
            await t.tap(find.text('Old 1'));
            await t.pumpAndSettle();
            await t.enterText(field, 'A');
            await t.tap(find.text('Save'));
            await t.pump();
            expect(find.text('The name must have 2 to 50 letters'),
                findsOneWidget);
            await t.enterText(field, '  New Name ');
            await t.tap(find.text('Save'));
            await t.pumpAndSettle();
            expect(find.byType(AlertDialog), findsNothing);
            expect(find.text('New Name'), findsOneWidget);
          }, server));
}
