import 'dart:async';

import 'package:eco_rider_user/Helper/rating_prompt.dart';
import 'package:eco_rider_user/Helper/ride_state.dart';
import 'package:eco_rider_user/Model/PromoCodeList.dart';
import 'package:eco_rider_user/Model/allBookingModel.dart';
import 'package:eco_rider_user/Screen/faq/faqScreen.dart';
import 'package:eco_rider_user/Widget/cancel_ride_dialog.dart';
import 'package:eco_rider_user/Widget/promo_sheet.dart';
import 'package:eco_rider_user/Widget/rate_driver_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> open(WidgetTester tester, void Function(BuildContext) show) async {
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
            onPressed: () => show(context), child: const Text('open')),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('ride state', () {
    void expectState(String status, String state, String text,
        {bool cancel = false, bool rate = false}) {
      final ride = RideState(status, state);
      expect([ride.text, ride.canCancel, ride.canRate], [text, cancel, rate],
          reason: '$status/$state');
    }

    test('text, cancel button and rating agree', () {
      expectState('Processing', '0', 'Processing', cancel: true);
      expectState('Processing', '1', 'Accepted', cancel: true);
      expectState('Processing', '5', 'Processing', cancel: true);
      expectState('Processing', '6', 'Started');
      expectState('Processing', '4', 'Cancelled');
      expectState('Cancelled', '4', 'Cancelled');
      expectState('cancelled', '0', 'Cancelled');
      expectState('Cancelled', '5', 'Cancelled');
      expectState('complete', '3', 'Completed', rate: true);
      expectState('complete', '4', 'Completed');
    });
  });

  group('automatic rating popup', () {
    final now = DateTime(2026, 12, 29, 12);
    BookingDataModel ride(String id, String status, String state, String day,
            {bool rated = false}) =>
        BookingDataModel(
            uneaqueId: id,
            status: status,
            acceptReject: state,
            pickupDate: day,
            ratingGiven: rated);

    test('only a recent, completed, unrated ride, once', () {
      final rides = [
        ride('9', 'Cancelled', '4', '2026-12-29'),
        ride('8', 'complete', '3', '2026-12-29', rated: true),
        ride('7', 'complete', '3', '2026-12-28'),
        ride('6', 'complete', '3', '2026-10-01'),
      ];
      expect(RatingPrompt.rideToRate(rides, [], now)?.uneaqueId, '7');
      expect(RatingPrompt.rideToRate(rides, ['7'], now), isNull);
      expect(RatingPrompt.rideToRate([], [], now), isNull);
    });
  });

  group('rating dialog', () {
    testWidgets('needs a star, sends once, keeps the text after a failure',
        (tester) async {
      final calls = <String>[];
      var reply = Completer<String?>();
      bool? result;
      await open(tester, (context) async {
        result = await showRateDriverDialog(context,
            bookingId: '1',
            driverId: '2',
            driverName: 'Ravi', submit: (stars, comment) {
          calls.add('$stars|$comment');
          return reply.future;
        });
      });
      expect(find.textContaining('Ravi'), findsOneWidget);
      await tester.tap(find.text('Submit Rating'));
      expect(calls, isEmpty);

      await tester.tap(find.byKey(const ValueKey('star4')));
      await tester.enterText(find.byType(TextField), 'Good driver');
      await tester.pump();
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
      expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
      await tester.tap(find.text('Submit Rating'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton), warnIfMissed: false);
      expect(calls, ['4|Good driver']);

      reply.completeError('No Internet connection');
      await tester.pumpAndSettle();
      expect(find.text('No Internet connection'), findsOneWidget);
      expect(find.text('Good driver'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));

      reply = Completer<String?>()..complete(null);
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      expect(find.text('Thank you!'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(calls.length, 2);
      expect(result, isTrue);
    });

    testWidgets('closing without a rating', (tester) async {
      bool? result;
      await open(tester, (context) async {
        result = await showRateDriverDialog(context,
            bookingId: '1',
            driverId: '2',
            submit: (_, __) async => null);
      });
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('fits a small phone with the keyboard open', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 480);
      tester.view.viewInsets = const FakeViewPadding(bottom: 220);
      addTearDown(tester.view.reset);
      await open(
          tester,
          (context) => showRateDriverDialog(context,
              bookingId: '1',
              driverId: '2',
              driverName: 'A very long driver name that does not fit in one line',
              submit: (_, __) async => null));
      expect(tester.takeException(), isNull);
    });
  });

  group('cancel dialog', () {
    testWidgets('reason first, one request, success', (tester) async {
      final reply = Completer<String?>();
      final calls = <String>[];
      bool? result;
      await open(tester, (context) async {
        result = await showCancelRideDialog(context,
            loadReasons: () async => ['Changed plan', 'Other'],
            cancel: (reason) {
              calls.add(reason);
              return reply.future;
            });
      });
      await tester.tap(find.text('Cancel Ride'));
      expect(calls, isEmpty);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Changed plan').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel Ride'));
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton), warnIfMissed: false);
      expect(calls, ['Changed plan']);
      reply.complete(null);
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('a refusal is shown and is not a success', (tester) async {
      bool? result = true;
      await open(tester, (context) async {
        result = await showCancelRideDialog(context,
            loadReasons: () async => ['Other'],
            cancel: (_) async => 'This ride has already started');
      });
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Other').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel Ride'));
      await tester.pumpAndSettle();
      expect(find.text('This ride has already started'), findsOneWidget);
      expect(find.text('Cancel Ride'), findsNothing);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('no reasons loaded', (tester) async {
      var tries = 0;
      await open(
          tester,
          (context) => showCancelRideDialog(context,
              loadReasons: () async =>
                  tries++ == 0 ? throw 'offline' : ['Other'],
              cancel: (_) async => null));
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    });
  });

  testWidgets('promo offers', (tester) async {
    PromoData promo(String code, String type, String amount,
            {String min = '', String max = ''}) =>
        PromoData(
            promocode: code,
            type: type,
            amount: amount,
            minOrderAmount: min,
            maxOrderAmount: max,
            enddate: '2027-06-10');
    PromoData? chosen;
    await open(tester, (context) async {
      chosen = await showPromoSheet(
          context,
          [
            promo('TEN', 'Percentage', '10', min: '300', max: '3000'),
            promo('BIG', 'Fixed', '50', min: '900'),
          ],
          500);
    });
    expect(find.text('10% off'), findsOneWidget);
    expect(find.text('For fares from ₹300 up to ₹3000 • Valid till 10/06/2027'),
        findsOneWidget);
    expect(find.text('Not for this fare: minimum ₹900'), findsOneWidget);
    await tester.tap(find.text('Apply').last);
    await tester.pumpAndSettle();
    expect(chosen, isNull);
    await tester.tap(find.text('Apply').first);
    await tester.pumpAndSettle();
    expect(chosen?.promocode, 'TEN');
  });

  testWidgets('FAQ answers show no tags and keep line breaks', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Column(children: [
      faqAnswer('First line\nIt\'s "quoted" & 5 < 6'),
      faqAnswer('<p>Call <b>us</b> &amp; wait</p>'),
    ]))));
    expect(find.text('First line\nIt\'s "quoted" & 5 < 6'), findsOneWidget);
    expect(find.textContaining('<b>', findRichText: true), findsNothing);
    expect(find.textContaining('& wait', findRichText: true), findsOneWidget);
  });
}
