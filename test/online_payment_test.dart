// Online booking payment, run against a LOCAL test server and a fake Razorpay.
// No real payment, no real key. Skipped unless both addresses are given:
//   flutter test test/online_payment_test.dart
//     --dart-define=SERVER_ROOT=http://127.0.0.1:8012/
//     --dart-define=FAKE_RAZORPAY=http://127.0.0.1:8099
//     --dart-define=TEST_USER_ID=<test customer in the test database>
//     --dart-define=TEST_USER_TOKEN=<login token of that customer>
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:eco_rider_user/Vehicl/SelectVehicle.dart';
import 'package:eco_rider_user/Widget/custom_app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const server = String.fromEnvironment('SERVER_ROOT');
const fakeRazorpay = String.fromEnvironment('FAKE_RAZORPAY');
const userId = String.fromEnvironment('TEST_USER_ID');
const userToken = String.fromEnvironment('TEST_USER_TOKEN');

/// Cuts the app off from the server.
bool offline = false;

class _TestHttp extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    if (offline) throw const SocketException('offline (test)');
    return _TokenHttp(super.createHttpClient(context));
  }
}

/// Adds the login token. The app does this in AuthClient, but the live test
/// binding does not run the pages inside runWithClient.
class _TokenHttp implements HttpClient {
  _TokenHttp(this._inner);
  final HttpClient _inner;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    final request = await _inner.openUrl(method, url);
    if (url.toString().startsWith(server)) {
      request.headers.set('Authorization', 'Bearer $userToken');
    }
    return request;
  }

  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);

  @override
  void close({bool force = false}) => _inner.close(force: force);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<Map<String, dynamic>> post(String url, Object body,
    {bool form = false}) async {
  final client = HttpClient();
  final request = await client.postUrl(Uri.parse(url));
  request.headers.contentType = form
      ? ContentType('application', 'x-www-form-urlencoded')
      : ContentType.json;
  request.write(form
      ? Uri(queryParameters: Map<String, String>.from(body as Map)).query
      : jsonEncode(body));
  final response = await request.close();
  final text = await response.transform(utf8.decoder).join();
  client.close(force: true);
  return Map<String, dynamic>.from(jsonDecode(text));
}

Future<int> bookings() async {
  final reply = await post('${server}api/Authentication/apiUserGetAllBooking',
      {'user_id': userId},
      form: true);
  final data = reply['data'];
  if (data is! Map) return 0;
  return ((data['upcomingbooking'] ?? []) as List).length +
      ((data['pastbooking'] ?? []) as List).length;
}

void main() {
  final binding = LiveTestWidgetsFlutterBinding.ensureInitialized()
      as LiveTestWidgetsFlutterBinding;
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  HttpOverrides.global = _TestHttp();
  final bool ready = server.startsWith('http://127.0.0.1') &&
      fakeRazorpay.startsWith('http://127.0.0.1') &&
      userId.isNotEmpty &&
      userToken.isNotEmpty;

  final messenger = binding.defaultBinaryMessenger;
  final List<Map> opened = [];
  final List<String> toasts = [];
  var paymentCount = 0;
  // What the customer does on the Razorpay page.
  String onPage = 'pay';

  setUp(() async {
    offline = false;
    opened.clear();
    toasts.clear();
    SharedPreferences.setMockInitialValues({'userId': userId});
    await post('$fakeRazorpay/_control', {'mode': 'ok'});
    messenger.setMockMethodCallHandler(
        const MethodChannel('PonnamKarthik/fluttertoast'), (call) async {
      toasts.add('${(call.arguments as Map)['msg']}');
      return true;
    });
    // Pictures on the next page are not part of this test.
    messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) => Completer<Object?>().future);
    messenger.setMockMethodCallHandler(const MethodChannel('razorpay_flutter'),
        (call) async {
      if (call.method != 'open') return null;
      final options = Map.of(call.arguments as Map);
      opened.add(options);
      if (onPage == 'close' || onPage == 'fail') {
        return {
          'type': 1,
          'data': {'code': onPage == 'close' ? 2 : 0, 'message': onPage}
        };
      }
      final id =
          'pay_app${DateTime.now().millisecondsSinceEpoch}${paymentCount++}';
      await post('$fakeRazorpay/_control', {
        'pay': {
          'id': id,
          'order_id': options['order_id'],
          'amount': options['amount'],
          'status': 'captured'
        }
      });
      final signed = await post('$fakeRazorpay/_sign',
          {'id': id, 'order_id': options['order_id']});
      if (onPage == 'pay_then_offline') offline = true;
      if (onPage == 'pay_then_razorpay_down') {
        await post('$fakeRazorpay/_control', {'mode': 'down'});
      }
      return {
        'type': 0,
        'data': {
          'razorpay_payment_id': id,
          'razorpay_order_id': options['order_id'],
          'razorpay_signature':
              onPage == 'wrong_signature' ? 'x' * 64 : signed['signature'],
        }
      };
    });
  });

  Future<void> wait(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 100 && !done(); i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final snack = find.descendant(
          of: find.byType(SnackBar), matching: find.byType(Text));
      for (final e in snack.evaluate()) {
        final text = '${(e.widget as Text).data}';
        if (!toasts.contains(text)) toasts.add(text);
      }
    }
    expect(done(), isTrue, reason: 'nothing happened; messages: $toasts');
  }

  /// Opens the real booking page with a chosen time, up to the Pay button.
  Future<dynamic> openPage(WidgetTester tester) async {
    final page = SelectVehicle(
      cabId: '1',
      cityId: '24',
      pickCity: 'Kolkata',
      dropCity: 'Kolkata',
      pickAddress: 'ZZTEST A',
      dropAddress: 'ZZTEST B',
      dropLat: '22.58',
      dropLng: '88.37',
      distance: '5',
    );
    await tester.pumpWidget(MaterialApp(home: page));
    final dynamic state = tester.state(find.byType(SelectVehicle));
    // Set after the page opened, so that no map is drawn in the test.
    page.pickupLat = '22.57';
    page.pickupLong = '88.36';
    await wait(tester, () => state.selectVehicleId != null);
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    state.selectedDate = tomorrow;
    state.selectedEndDate = tomorrow;
    state.timeCtr.text = '10:00 AM';
    state.timeEndCtr.text = '02:00 PM';
    expect(await state.getCharges(), isTrue);
    state.setState(() => state.currentContainer = 2);
    await tester.pump(const Duration(milliseconds: 300));
    return state;
  }

  Future<void> tapText(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(finder.first);
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<dynamic> openOnline(WidgetTester tester) async {
    final state = await openPage(tester);
    // The offers may still load and move the page under the finger.
    for (var i = 0;
        i < 5 && find.textContaining('Pay ₹').evaluate().isEmpty;
        i++) {
      await tapText(tester, find.text('Online Payment'));
    }
    expect(find.textContaining('Pay ₹'), findsWidgets);
    return state;
  }

  final payButton = find.byType(CustomButton);

  group('online booking', () {
    testWidgets('paid: one booking, server order and amount used',
        (tester) async {
      onPage = 'pay';
      final before = await bookings();
      final state = await openOnline(tester);
      final double total = state.finalAmt;
      await tapText(tester, payButton);
      await wait(tester, () => find.byType(SelectVehicle).evaluate().isEmpty);
      expect(await bookings(), before + 1);
      expect(opened.single['order_id'], startsWith('order_'));
      expect(opened.single['amount'], (total * 100).round());
      expect(opened.single['key'], startsWith('rzp_test_'));
    });

    for (final what in ['close', 'fail']) {
      testWidgets('payment page: $what gives no booking', (tester) async {
        onPage = what;
        final before = await bookings();
        final state = await openOnline(tester);
        await tapText(tester, payButton);
        await wait(tester, () => toasts.contains('Payment was not completed'));
        expect(await bookings(), before);
        expect(state.transactionId, isNull);
        expect(state.isLoading, isFalse);
      });
    }

    testWidgets('refused payment: no booking, customer can pay again',
        (tester) async {
      onPage = 'wrong_signature';
      final before = await bookings();
      final state = await openOnline(tester);
      await tapText(tester, payButton);
      await wait(tester, () => opened.isNotEmpty && !state.isLoading);
      expect(await bookings(), before);
      expect(state.transactionId, isNull);
      expect(find.textContaining('Pay ₹'), findsWidgets);
    });

    for (final what in ['pay_then_offline', 'pay_then_razorpay_down']) {
      testWidgets('$what: retry books without a second payment',
          (tester) async {
        onPage = what;
        final before = await bookings();
        final state = await openOnline(tester);
        await tapText(tester, payButton);
        await wait(tester, () => opened.isNotEmpty && !state.isLoading);
        expect(state.transactionId, isNotNull);
        offline = false;
        expect(await bookings(), before);
        await post('$fakeRazorpay/_control', {'mode': 'ok'});
        // A changed choice must not change the booking that was paid.
        state.timeEndCtr.text = '09:00 PM';
        await tester.pump(const Duration(seconds: 5));
        await tapText(tester, payButton);
        await wait(tester, () => find.byType(SelectVehicle).evaluate().isEmpty);
        expect(opened, hasLength(1));
        expect(await bookings(), before + 1);
      });
    }

    testWidgets('cash booking needs no payment page', (tester) async {
      final before = await bookings();
      await openPage(tester);
      await tapText(tester, payButton);
      await wait(tester, () => find.byType(SelectVehicle).evaluate().isEmpty);
      expect(opened, isEmpty);
      expect(await bookings(), before + 1);
    });
  }, skip: ready ? false : 'needs the local test server');
}
