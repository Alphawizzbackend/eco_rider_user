import 'package:eco_rider_user/Screen/splash/splashScreen.dart';
import 'package:eco_rider_user/Widget/sos_alert.dart';
import 'package:eco_rider_user/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the app opens without an error', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
    // The start page checks the internet connection first, so the test ends here
    expect(find.byType(SplashScr), findsOneWidget);
    // Close the app and let the 10 seconds limit of that check run out
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 11));
    expect(tester.takeException(), isNull);
  });

  group('SOS alert', () {
    Future<SosResult> send(
            Future<http.Response> Function(http.Request) server) =>
        http.runWithClient(() => sendSosAlert(locate: () async => null),
            () => MockClient(server));

    test('uses the customer endpoint and shows the answer of the server',
        () async {
      late http.Request request;
      final result = await send((r) async {
        request = r;
        return http.Response(
            '{"status":"success","message":"SOS alert sent to 2 of 2 emergency contacts."}',
            200);
      });
      expect(request.url.path, endsWith('/api/Sos/trigger_passenger'));
      expect(request.bodyFields, isEmpty); // no customer id, no wrong place
      expect(result.sent, isTrue);
      expect(result.message, contains('2 of 2'));
    });

    test('never says sent when it was not', () async {
      for (final answer in [
        http.Response(
            '{"status":"error","message":"SOS alert could NOT be sent."}', 200),
        http.Response('{"status":"success","message":"x"}', 401),
        http.Response('<html>Error</html>', 500),
      ]) {
        final result = await send((_) async => answer);
        expect(result.sent, isFalse);
        expect(result.message, contains('NOT be sent'));
      }
      final offline =
          await send((_) async => throw http.ClientException('offline'));
      expect(offline.sent, isFalse);
      expect(offline.message, contains('Call your local emergency number'));
    });

    testWidgets('asks first, then sends once', (tester) async {
      var sent = 0;
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: SosAlertButton(send: () async {
        sent++;
        await Future<void>.delayed(const Duration(seconds: 2));
        return const SosResult(true, 'Alert sent');
      }))));
      await tester.tap(find.text('Send SOS alert'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      expect(sent, 0);

      await tester.tap(find.text('Send SOS alert'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Sending...'), findsOneWidget);
      await tester.tap(find.text('Sending...')); // must do nothing
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      expect(sent, 1);
      expect(find.text('Alert sent'), findsOneWidget);
    });
  });
}
