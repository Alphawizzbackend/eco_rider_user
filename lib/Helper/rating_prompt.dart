import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Api services/api_services/apiBasehelper.dart';
import '../Api services/api_services/apiStrings.dart';
import '../Model/allBookingModel.dart';
import '../Widget/rate_driver_dialog.dart';
import 'ride_state.dart';

/// Asks once for a rating when a ride has just been completed. A customer who
/// closes the popup can still rate from My Booking and Booking Details.
class RatingPrompt with WidgetsBindingObserver {
  RatingPrompt(this._context);

  static const _askedKey = 'rating_asked_bookings';

  /// Changes when a rating was saved, so an open booking list can reload.
  static final ValueNotifier<int> saved = ValueNotifier(0);

  static bool _busy = false;

  final BuildContext _context;
  StreamSubscription<RemoteMessage>? _messages;

  void start() {
    WidgetsBinding.instance.addObserver(this);
    _messages = FirebaseMessaging.onMessage.listen((message) {
      final title = '${message.notification?.title}'.toLowerCase();
      if (title.contains('complete')) check();
    });
    check();
  }

  void stop() {
    WidgetsBinding.instance.removeObserver(this);
    _messages?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) check();
  }

  Future<void> check() async {
    if (_busy) return;
    _busy = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');
      if (userId == null || userId.isEmpty) return;
      final reply =
          await apiBaseHelper.postAPICall(getbookingurl, {'user_id': userId});
      if (reply['status'] != true) return;
      final asked = prefs.getStringList(_askedKey) ?? [];
      final booking = rideToRate(
          BookingModel.fromJson(reply).data?.pastbooking ?? [],
          asked,
          DateTime.now());
      if (booking == null || !_context.mounted) return;

      final id = booking.uneaqueId.toString();
      asked.add(id);
      await prefs.setStringList(_askedKey,
          asked.length > 50 ? asked.sublist(asked.length - 50) : asked);
      if (!_context.mounted) return;
      if (await showRateDriverDialog(
        _context,
        bookingId: id,
        driverId: booking.driverId.toString(),
        driverName: booking.driverName,
        driverImage: booking.driverImage,
      )) {
        saved.value++;
      }
    } catch (_) {
      // No connection: asked again when the app is opened the next time.
    } finally {
      _busy = false;
    }
  }

  /// The newest completed, unrated ride of the last days that was not asked
  /// about yet. Older rides are left alone.
  static BookingDataModel? rideToRate(
      List<BookingDataModel> past, List<String> asked, DateTime now) {
    for (final booking in past) {
      final day = DateTime.tryParse('${booking.dropDate}') ??
          DateTime.tryParse('${booking.pickupDate}');
      if (RideState(booking.status, booking.acceptReject).canRate &&
          booking.ratingGiven == false &&
          !asked.contains(booking.uneaqueId.toString()) &&
          day != null &&
          now.difference(day).inDays <= 3) {
        return booking;
      }
    }
    return null;
  }
}
