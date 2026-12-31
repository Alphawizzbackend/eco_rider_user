import 'dart:convert';

import 'package:eco_rider_user/Helper/fare_lines.dart';
import 'package:eco_rider_user/Model/allBookingModel.dart';
import 'package:eco_rider_user/Screen/Mybooking/BookinDetails.dart';
import 'package:eco_rider_user/Screen/auth/loginScreen.dart';
import 'package:eco_rider_user/Screen/profile/userProfile.dart';
import 'package:eco_rider_user/Screen/splash/IntroScreen.dart';
import 'package:eco_rider_user/Widget/delete_account.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeMap extends GoogleMapsFlutterPlatform {
  @override
  Future<void> init(int mapId) async {}

  @override
  Widget buildViewWithConfiguration(
          int creationId, PlatformViewCreatedCallback onPlatformViewCreated,
          {required MapWidgetConfiguration widgetConfiguration,
          MapConfiguration mapConfiguration = const MapConfiguration(),
          MapObjects mapObjects = const MapObjects()}) =>
      const SizedBox.expand();
}

/// Requests the page sent, and the answers of the fake server.
final sentRequests = <String>[];
final answers = <String, Map>{};

/// Opens a page of the app on a small phone, against a fake server.
void pageTest(String name, Widget Function() page,
        Future<void> Function(WidgetTester tester) check) =>
    testWidgets(
        name,
        (tester) => http.runWithClient(() async {
              tester.view.devicePixelRatio = 2;
              tester.view.physicalSize = const Size(720, 1600);
              addTearDown(tester.view.reset);
              GoogleMapsFlutterPlatform.instance = FakeMap();
              tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
                  const MethodChannel(
                      'plugins.it_nomads.com/flutter_secure_storage'),
                  (_) async => null);
              SharedPreferences.setMockInitialValues({'userId': '55'});
              sentRequests.clear();
              final letters = FontLoader('Poppins');
              for (final style in ['Regular', 'Medium', 'Bold']) {
                letters.addFont(
                    rootBundle.load('assets/font/Poppins-$style.ttf'));
              }
              await tester.runAsync(letters.load);
              await tester.pumpWidget(MaterialApp(
                  theme: ThemeData(fontFamily: 'Poppins'), home: page()));
              await wait(tester);
              await check(tester);
              await tester.pumpWidget(const SizedBox());
              await tester.pump(const Duration(seconds: 12));
            },
            () => MockClient((request) async {
                  final name = request.url.pathSegments.last;
                  sentRequests.add('$name ${request.body}');
                  return http.Response(
                      jsonEncode(answers[name] ??
                          {'status': false, 'message': 'no answer set'}),
                      200,
                      headers: {
                        'content-type': 'application/json; charset=utf-8'
                      });
                })));

Future<void> wait(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

BookingDataModel finishedRide({Map<String, dynamic> more = const {}}) =>
    BookingDataModel.fromJson({
      'id': '9',
      'user_id': '55',
      'uneaque_id': '880009',
      'status': 'complete',
      'accept_reject': '3',
      'pickup_date': '2026-12-29',
      'pickup_time': '10:00:00',
      'drop_date': '2026-12-29',
      'drop_time': '14:00:00',
      'end_time': '15:00:20',
      'pickup_address': 'Palasia Square, Indore',
      'drop_address': 'Vijay Nagar, Indore',
      'latitude': '22.71',
      'longitude': '75.85',
      'payment_media': 'Wallet',
      'hours': '4',
      'per_hour_charge': '100',
      'day_hours': '4',
      'day_amount': '400',
      'base_fare': '400',
      'admin_commision': '40',
      'gst_amount': '7.20',
      'amount': '567.20',
      'extra_time': '60',
      'extra_time_charge': '120',
      ...more,
    });

void main() {
  group('booking details', () {
    pageTest('the lines add up to the total, overtime included',
        () => BookingDetails(model: finishedRide()), (tester) async {
      await tester.dragUntilVisible(find.text('Overtime'),
          find.byType(Scrollable).first, const Offset(0, -200));
      expect(find.text('60 min, paid to the driver in cash'), findsOneWidget);
      expect(find.text('₹ 120'), findsOneWidget);
      expect(find.text('₹ 100/hr × 4 hrs'), findsOneWidget);
      expect(find.text('₹ 400'), findsOneWidget); // not listed twice
      expect(find.text('Base Charge'), findsNothing);
      expect(find.textContaining('567.20'), findsWidgets);
      expect(find.text('Ride ended at 03:00 PM', skipOffstage: false),
          findsOneWidget);
      expect(find.bySemanticsLabel('Back'), findsOneWidget);
    });

    pageTest('no overtime, no such line',
        () => BookingDetails(
            model: finishedRide(
                more: {'extra_time': '0', 'extra_time_charge': '0'})),
        (tester) async {
      expect(find.text('Overtime', skipOffstage: false), findsNothing);
      expect(find.text('Day Charge', skipOffstage: false), findsOneWidget);
    });
  });

  pageTest('the profile leads to deleting the account',
      () => const Scaffold(body: UserProfile()), (tester) async {
    answers['delete_user'] = {'status': true, 'message': 'deleted'};
    await tester.dragUntilVisible(find.text('Delete Account'),
        find.byType(Scrollable).last, const Offset(0, -100));
    await tester.tap(find.text('Delete Account'));
    await wait(tester);
    expect(find.text('Delete account?'), findsOneWidget);
    expect(sentRequests.any((r) => r.startsWith('delete_user')), false);
    await tester.tap(find.text('Delete'));
    await wait(tester);
    expect(sentRequests, contains('delete_user user_id=55'));
    expect(find.byType(LoginPage), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect([prefs.getString('userId'), prefs.getBool(introSeenKey)], [null, true]);
  });

  test('the base charge does not repeat the lines above it', () {
    expect(showBaseCharge(base: 400, distance: 0, day: '400', night: 0), false);
    expect(showBaseCharge(base: '400', distance: 0, day: null, night: ''), true);
    expect(showBaseCharge(base: 0), false);
  });

  test('overtime names the minutes and who got the money', () {
    final ride =
        BookingDataModel.fromJson({'extra_time': '60', 'extra_time_charge': 120});
    expect(ride.extraTime, '60');
    expect(overtimeText(ride.extraTime, 'Cash'), '60 min');
    expect(overtimeText('60', 'Wallet'), '60 min, paid to the driver in cash');
  });

  test('time at which the ride ended', () {
    expect(endTimeText('18:05:09'), '06:05 PM');
    expect(endTimeText('2026-12-30 00:10:00'), '12:10 AM');
    expect([endTimeText(null), endTimeText(''), endTimeText('null')], ['', '', '']);
  });

  group('delete account', () {
    late List<bool> sent;
    bool? result;
    Future<void> open(WidgetTester tester, List<dynamic> answers) async {
      sent = [];
      result = null;
      await tester.pumpWidget(MaterialApp(
          home: Builder(
              builder: (context) => TextButton(
                  onPressed: () async {
                    result = await askDeleteAccount(context, (confirmed) async {
                      sent.add(confirmed);
                      final answer = answers[sent.length - 1];
                      if (answer is Exception) throw answer;
                      return answer;
                    });
                  },
                  child: const Text('open')))));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets('nothing is sent without a yes', (tester) async {
      await open(tester, []);
      await tap(tester, 'Keep account');
      expect([sent, result], [<bool>[], false]);
    });

    testWidgets('money in the wallet is asked separately', (tester) async {
      await open(tester, [
        {'status': false, 'needs_confirm': true, 'message': 'You still have Rs 50'},
        {'status': true},
      ]);
      await tap(tester, 'Delete');
      expect(find.textContaining('You still have Rs 50'), findsOneWidget);
      expect(sent, [false]);
      await tap(tester, 'Delete');
      expect([sent, result], [[false, true], true]);
    });

    testWidgets('a refusal of the server is shown', (tester) async {
      await open(tester, [
        {'status': false, 'message': 'You have an open booking.'},
      ]);
      await tap(tester, 'Delete');
      expect(find.text('You have an open booking.'), findsOneWidget);
      await tap(tester, 'OK');
      expect([sent, result], [[false], false]);
    });

    testWidgets('no connection: the account stays', (tester) async {
      await open(tester, [Exception('offline')]);
      await tap(tester, 'Delete');
      expect(find.text('Account not deleted'), findsOneWidget);
      await tap(tester, 'OK');
      expect(result, false);
    });
  });

  testWidgets('the introduction is remembered', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: IntroScreen()));
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.tap(find.text('GET STARTED'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect((await SharedPreferences.getInstance()).getBool(introSeenKey), true);
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
