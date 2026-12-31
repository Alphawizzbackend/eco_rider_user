import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/fare_lines.dart';
import '../../Helper/Colors.dart';
import '../../Helper/Constants.dart';
import '../../Helper/Widget.dart';
import '../../Helper/customeTost.dart';
import '../../Helper/extension.dart';
import '../../Helper/image_helper.dart';
import '../../Helper/loadingwidget.dart';
import '../../Helper/ride_state.dart';
import '../../Model/ReasonModel.dart';
import '../../Model/allBookingModel.dart';
import '../../Widget/cancel_ride_dialog.dart';
import '../../Widget/rate_driver_dialog.dart';
import '../../Widget/widgets.dart';
import '../support/ChatScreen.dart';
import 'package:intl/intl.dart';

class BookingDetails extends StatefulWidget {
  BookingDataModel? model;

  BookingDetails({Key? key, this.model}) : super(key: key);

  @override
  State<BookingDetails> createState() => _BookingDetailsState();
}

class _BookingDetailsState extends State<BookingDetails> with SafeSetState {
  @override
  void initState() {
    super.initState();
    setMarker();
    getUserCurrentLocation();
    getuserdata();
    // The driver may accept, start or finish the ride while this page is open.
    _messages = FirebaseMessaging.onMessage.listen((_) => _reloadBooking());
  }

  StreamSubscription<RemoteMessage>? _messages;

  @override
  void dispose() {
    _messages?.cancel();
    super.dispose();
  }

  String? username;
  String? userId;
  String? id;
  String? useremail;
  String? mobile;
  String? walletAmount;
  String? imagepath;
  bool isloading = false;

  String formatDateTime(String? date, String? time) {
    if (date == null || date.isEmpty || time == null || time.isEmpty) {
      return '';
    }

    try {
      final dateTime = DateTime.parse('$date $time');
      return DateFormat('dd/MM/yyyy hh:mm a').format(dateTime);
    } catch (e) {
      return '';
    }
  }

  getuserdata() async {
    setState(() => isloading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');
    var param = {'user_id': userId.toString()};
    apiBaseHelper.postAPICall(getprofileurl, param).then((getDta) {
      bool error = getDta['status'];
      if (error == true) {
        setState(() {
          mobile = getDta['data']['mobile'] ?? mobile;
          username = getDta['data']['username'] ?? mobile;
          useremail = getDta['data']['email'] ?? mobile;
          imagepath = getDta['data']['image_path'] ?? "";
          walletAmount = getDta['data']['wallet_amount'] ?? "";
          id = getDta['data']['city_id'] ?? "";
          isloading = false;
        });
      } else {
        setState(() => isloading = false);
      }
    }).catchError((_) {
      setState(() => isloading = false);
    });
  }

  String? name;
  String? email;
  String? lat;
  String? long;
  Position? currentLocation;
  String? currentAddres;
  BitmapDescriptor? sourceIcon;

  List<LatLng> polylineCoordinates = [];
  LatLng destination = LatLng(22.719568, 75.857727);

  Future<void> getUserCurrentLocation() async {
    // The map belongs to the booking: show its pickup point when it is known.
    final pickupLat = _toDouble(widget.model?.latitude);
    final pickupLong = _toDouble(widget.model?.longitude);
    if (pickupLat != null && pickupLong != null) {
      setState(() {
        lat = pickupLat.toString();
        long = pickupLong.toString();
      });
      return;
    }

    final Position position;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
    } catch (_) {
      // No position available: show the map at the pickup point instead.
      setState(() {
        lat = (_toDouble(widget.model?.latitude) ?? destination.latitude)
            .toString();
        long = (_toDouble(widget.model?.longitude) ?? destination.longitude)
            .toString();
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      lat = position.latitude.toString();
      long = position.longitude.toString();
    });

    final GoogleMapController mapController = await _controller.future;
    mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: 15,
        ),
      ),
    );
  }

  final Completer<GoogleMapController> _controller = Completer();

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      DateTime date = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  double? _toDouble(String? value) => double.tryParse((value ?? '').trim());

  RideState get _ride =>
      RideState(widget.model?.status, widget.model?.acceptReject,
          cancelRide: widget.model?.cancelRide);

  bool get _isClosed => _ride.isClosed;

  /// Reads the booking again, so that the status and the buttons are right.
  Future<void> _reloadBooking() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final reply = await apiBaseHelper.postAPICall(
          getbookingurl, {'user_id': prefs.getString('userId').toString()});
      if (reply['status'] != true) return;
      final lists = BookingModel.fromJson(reply).data;
      for (final booking in [
        ...?lists?.upcomingbooking,
        ...?lists?.pastbooking
      ]) {
        if (booking.uneaqueId == widget.model?.uneaqueId) {
          setState(() => widget.model = booking);
          return;
        }
      }
    } catch (_) {
      // Keeps showing what is known.
    }
  }

  Future<List<String>> _cancelReasons() async {
    final reply = await apiBaseHelper.postAPICall(cancelReason, {'type': 'user'});
    if (reply['status'] != true) return [];
    return {
      for (final v in reply['data'])
        (ReasonModel.fromJson(v).reason ?? '').trim()
    }.where((reason) => reason.isNotEmpty).toList();
  }

  Future<String?> _cancelOnServer(String reason) async {
    final prefs = await SharedPreferences.getInstance();
    final reply = await apiBaseHelper.postAPICall(cancelBooking, {
      'booking_id': widget.model?.uneaqueId.toString(),
      'user_id': prefs.getString('userId').toString(),
      'reason': reason,
    });
    return reply['status'] == true ? null : reply['message'].toString();
  }

  Future<void> _cancelRide() async {
    final result = await showCancelRideDialog(context,
        loadReasons: _cancelReasons, cancel: _cancelOnServer);
    if (!mounted) return;
    if (result == true) {
      setState(() {
        widget.model?.status = 'Cancelled';
        widget.model?.acceptReject = '4';
      });
      customSnackbar(context, 'Your ride has been cancelled');
    }
    // Also after a refusal or a lost connection: the ride may have changed.
    await _reloadBooking();
  }

  Future<void> _rateDriver() async {
    final saved = await showRateDriverDialog(
      context,
      bookingId: '${widget.model?.uneaqueId}',
      driverId: '${widget.model?.driverId}',
      driverName: widget.model?.driverName,
      driverImage: widget.model?.driverImage,
    );
    if (saved) setState(() => widget.model?.ratingGiven = true);
    await _reloadBooking();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: AppBar(
          leading: InkWell(
            onTap: () => Navigator.pop(context),
            child:
                const Icon(Icons.arrow_back_ios_rounded,
                    color: Colors.white, semanticLabel: 'Back'),
          ),
          centerTitle: true,
          backgroundColor: AppColors.primary,
          title: const Text(
            "Booking Details",
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
        // FIX 1: Replaced Stack with Column inside SingleChildScrollView
        // This prevents card from going out of screen on any device size
        body: Column(
          children: [
            // MAP - fixed height, always visible
            SizedBox(
              height: 260,
              width: double.infinity,
              child: lat == null
                  ? Center(child: LoadingWidget2(context))
                  : GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(double.parse(lat!), double.parse(long!)),
                        zoom: 13.5,
                      ),
                      markers: {
                        if (_toDouble(widget.model?.driverLat) != null &&
                            _toDouble(widget.model?.driverLong) != null)
                          Marker(
                            visible: true,
                            draggable: true,
                            icon: sourceIcon ??
                                BitmapDescriptor.defaultMarkerWithHue(90),
                            markerId: const MarkerId("driverLocation"),
                            position: LatLng(
                              _toDouble(widget.model?.driverLat)!,
                              _toDouble(widget.model?.driverLong)!,
                            ),
                          ),
                        Marker(
                          visible: true,
                          draggable: true,
                          icon: BitmapDescriptor.defaultMarkerWithHue(90),
                          markerId: const MarkerId("currentLocation"),
                          position: LatLng(
                            double.parse(lat!),
                            double.parse(long!),
                          ),
                        ),
                        Marker(
                          markerId: const MarkerId("destination"),
                          position: destination,
                        ),
                      },
                      polylines: {
                        Polyline(
                          visible: true,
                          jointType: JointType.mitered,
                          polylineId: const PolylineId("route"),
                          points: polylineCoordinates,
                          color: Colors.blue,
                          width: 6,
                        ),
                      },
                      onMapCreated: (mapController) {
                        if (!_controller.isCompleted) {
                          _controller.complete(mapController);
                        }
                      },
                    ),
            ),

            // DETAIL CARD - takes remaining space, scrollable
            Expanded(
              child: Card(
                margin: const EdgeInsets.all(0),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                elevation: 4,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // FIX 2: Replaced Row with multiple Spacers → use Wrap for safe layout
                      _buildTopRow(context),

                      const SizedBox(height: 8),

                      // Status badge
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _ride.color,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              _ride.text,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Date & time
                      // Row(
                      //   children: [
                      //     const Icon(Icons.calendar_today, size: 18),
                      //     const SizedBox(width: 8),
                      //     Flexible(
                      //       child: Text(
                      //         '${_formatDate(widget.model?.pickupDate)} at ${widget.model?.pickupTime}',
                      //         style: const TextStyle(fontSize: 14),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 18),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              formatDateTime(
                                widget.model?.pickupDate,
                                widget.model?.pickupTime,
                              ),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // The time at which the ride really ended
                      if (widget.model?.status?.toString().toLowerCase() ==
                              'complete' &&
                          endTimeText(widget.model?.endTime).isNotEmpty) ...[
                        Row(
                          children: [
                            const Icon(Icons.flag_outlined, size: 18),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Ride ended at ${endTimeText(widget.model?.endTime)}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Duration & payment
                      Row(
                        children: [
                          const Icon(Icons.timer, size: 18),
                          const SizedBox(width: 8),
                          Flexible(child: Text(widget.model?.duration ?? '')),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              widget.model?.paymentMedia ?? '',
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Fare breakdown
                      _buildFareSection(),

                      const SizedBox(height: 16),

                      // Pickup address
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.model?.pickupAddress ?? '',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Drop address
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on, color: Colors.red),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.model?.dropAddress ?? '',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Divider(),
                      const SizedBox(height: 5),

                      // Driver details
                      if ((widget.model?.driverName ?? '').isNotEmpty &&
                          (widget.model?.driverNumber ?? '').isNotEmpty)
                        _buildDriverCard(context),

                      if (_ride.canRate && widget.model?.ratingGiven == false)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _rateDriver,
                              icon: const Icon(Icons.star_rounded),
                              label: const Text('Rate Driver'),
                            ),
                          ),
                        ),

                      const SizedBox(height: 5),

                      // Car / trip type row
                      _buildVehicleRow(),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIX 2: Top row — Booking ID, OTP, Cancel button
  // Replaced double Spacer() + fixed-width issues with Flexible/Wrap approach
  Widget _buildTopRow(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Booking ID
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Booking ID: ',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Flexible(
              child: Text(
                widget.model?.uneaqueId ?? '',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.green, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),

        // OTP badge (hide when complete)
        if (!_isClosed && (widget.model?.startOtp ?? '').isNotEmpty)
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: AppColors.primary,
            ),
            child: Center(
              child: Text(
                'OTP: ${widget.model?.startOtp}',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white),
              ),
            ),
          ),

        // Until the driver starts the ride
        if (_ride.canCancel)
          InkWell(
            onTap: _cancelRide,
            child: Container(
              height: 35,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.red,
              ),
              child: const Center(
                child: Text(
                  "Cancel Ride",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // Returns true if the string value is non-null, non-empty, and non-zero
  bool _hasValue(String? v) {
    if (v == null || v.trim().isEmpty) return false;
    final d = double.tryParse(v);
    if (d == null) return v != 'null';
    return d != 0;
  }

  Widget _buildFareSection() {
    final m = widget.model;

    // Parsed doubles for all fields
    final double totalHours =
        double.tryParse(m?.totalHours?.toString() ?? '0') ?? 0;
    final double distanceKm =
        double.tryParse(m?.distanceKm?.toString() ?? '0') ?? 0;
    final double perKmCharge =
        double.tryParse(m?.perKmCharge?.toString() ?? '0') ?? 0;
    final double distanceAmount =
        double.tryParse(m?.distanceAmount?.toString() ?? '0') ?? 0;
    final double dayHours =
        double.tryParse(m?.dayHours?.toString() ?? '0') ?? 0;
    final double perHourCharge =
        double.tryParse(m?.perHourCharge?.toString() ?? '0') ?? 0;
    final double dayAmount =
        double.tryParse(m?.dayAmount?.toString() ?? '0') ?? 0;
    final double nightHours =
        double.tryParse(m?.nightHours?.toString() ?? '0') ?? 0;
    final double nightChargePerHour =
        double.tryParse(m?.nightChargePerHour?.toString() ?? '0') ?? 0;
    final double nightCharge =
        double.tryParse(m?.nightCharge?.toString() ?? '0') ?? 0;
    final double baseFare =
        double.tryParse(m?.baseFare?.toString() ?? '0') ?? 0;
    final double adminComm =
        double.tryParse(m?.adminCommision?.toString() ?? '0') ?? 0;
    final double gstAmt = double.tryParse(m?.gstAmount?.toString() ?? '0') ?? 0;
    final double platformCharge = adminComm + gstAmt;
    final double promoDiscount =
        double.tryParse(m?.promoDiscount?.toString() ?? '0') ?? 0;
    final double overtime =
        double.tryParse(m?.extraTimeCharge?.toString() ?? '0') ?? 0;

    // Build visible rows dynamically — only show non-zero values
    final List<Widget> rows = [];

    void addDivider() =>
        rows.add(const Divider(height: 1, indent: 14, endIndent: 14));

    // Total Hours
    if (totalHours != 0) {
      if (rows.isNotEmpty) addDivider();
      rows.add(_fareRow(
        'Total Hours',
        '${_fmt(totalHours)} hrs',
      ));
    }

    // Distance Charges: per_km_charge × distance_km = distance_amount
    if (distanceAmount != 0) {
      if (rows.isNotEmpty) addDivider();
      rows.add(_fareRowWithFormula(
        label: 'Distance Charges',
        formula: '₹ ${_fmt(perKmCharge)}/km × ${_fmt(distanceKm)} km',
        value: '₹ ${_fmt(distanceAmount)}',
      ));
    }

    // Day Charge: per_hour_charge × day_hours = day_amount
    if (dayAmount != 0) {
      if (rows.isNotEmpty) addDivider();
      rows.add(_fareRowWithFormula(
        label: 'Day Charge',
        formula: '₹ ${_fmt(perHourCharge)}/hr × ${_fmt(dayHours)} hrs',
        value: '₹ ${_fmt(dayAmount)}',
      ));
    }

    // Night Charge: night_charge_per_hour × night_hours = night_charge
    if (nightCharge != 0) {
      if (rows.isNotEmpty) addDivider();
      rows.add(_fareRowWithFormula(
        label: 'Night Charge',
        formula: '₹ ${_fmt(nightChargePerHour)}/hr × ${_fmt(nightHours)} hrs',
        value: '₹ ${_fmt(nightCharge)}',
      ));
    }

    // Base Charge: the sum of the lines above, shown only when there are none
    if (showBaseCharge(
        base: baseFare,
        distance: distanceAmount,
        day: dayAmount,
        night: nightCharge)) {
      if (rows.isNotEmpty) addDivider();
      rows.add(_fareRow('Base Charge', '₹ ${_fmt(baseFare)}'));
    }

    // Platform Charge: admin_commision + gst_amount
    if (platformCharge != 0) {
      if (rows.isNotEmpty) addDivider();
      rows.add(_fareRowWithFormula(
        label: 'Platform Charge',
        formula: 'Commission ₹${_fmt(adminComm)} + GST ₹${_fmt(gstAmt)}',
        value: '₹ ${_fmt(platformCharge)}',
      ));
    }

    // Overtime: added to the price when the ride ended late
    if (overtime != 0) {
      if (rows.isNotEmpty) addDivider();
      rows.add(_fareRowWithFormula(
        label: 'Overtime',
        formula: overtimeText(m?.extraTime, m?.paymentMedia),
        value: '₹ ${_fmt(overtime)}',
      ));
    }

    // Promo Discount
    if (promoDiscount != 0) {
      if (rows.isNotEmpty) addDivider();
      rows.add(_fareRow(
        'Promo Discount',
        '- ₹ ${_fmt(promoDiscount)}',
        labelColor: Colors.green.shade700,
        valueColor: Colors.green.shade700,
      ));
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: const Text(
              "FARE BREAKDOWN",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: AppColors.primary,
              ),
            ),
          ),

          ...rows,

          // Total Charge = amount
          if (rows.isNotEmpty)
            const Divider(height: 1, indent: 14, endIndent: 14),
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.06),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Text(
                  'Total Charge',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '₹ ${m?.amount ?? '0'}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Format double: remove trailing zeros (35.95 → "35.95", 100.0 → "100")
  String _fmt(double v) {
    if (v == v.truncateToDouble()) {
      return v.toInt().toString();
    }
    // up to 2 decimal places, strip trailing zeros
    String s = v.toStringAsFixed(2);
    s = s.replaceAll(RegExp(r'0+$'), '');
    s = s.replaceAll(RegExp(r'\.$'), '');
    return s;
  }

  /// Row with a sub-label formula (e.g. "₹100/hr × 5 hrs") and a result value
  Widget _fareRowWithFormula({
    required String label,
    required String formula,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formula,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black38,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fareRow(
    String label,
    String value, {
    Color? labelColor,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: labelColor ?? Colors.black54,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // FIX 3: Driver card — made responsive, no overflow
  Widget _buildDriverCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Driver Details: ",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black38),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Driver photo
              buildNetworkImage(
                widget.model?.driverImage,
                height: 50,
                width: 50,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(12),
                errorWidget: Container(
                  height: 50,
                  width: 50,
                  color: Colors.grey[300],
                  child: Icon(Icons.person, size: 30, color: Colors.grey[600]),
                ),
              ),
              const SizedBox(width: 10),

              // Driver info — Expanded to take available space
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.model?.driverName}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${widget.model?.driverNumber}',
                      overflow: TextOverflow.ellipsis,
                    ),
                    DocumentsPendingLabel(widget.model?.driverIsVerified),
                    if (widget.model?.driverComment != null &&
                        widget.model!.driverComment!.isNotEmpty)
                      Text(
                        widget.model!.driverComment!,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (widget.model?.driverRating != null)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          color: AppColors.primary,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.model!.driverRating!,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.star,
                                color: Colors.white, size: 14),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Call & Chat buttons — column to prevent overflow
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_isClosed) ...[
                    _actionButton(
                      icon: Icons.call,
                      label: "Call",
                      onTap: () =>
                          launch("tel:${widget.model?.driverNumber}"),
                    ),
                  ],
                  if (!_isClosed) ...[
                    const SizedBox(height: 6),
                    _actionButton(
                      icon: Icons.chat,
                      label: "Chat",
                      onTap: () async {
                        final SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        String? userId = prefs.getString('userId');
                        String contactKey =
                            'contact_id_${widget.model!.uneaqueId.toString()}';
                        String? savedContactId = prefs.getString(contactKey);
                        if (!context.mounted) return;
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              driverId: widget.model!.driverId.toString(),
                              userType: 'user',
                              contactName: username ?? mobile ?? 'Customer',
                              contactEmail: useremail ?? '',
                              bookingId: widget.model!.uneaqueId.toString(),
                              userId: userId.toString(),
                              contactId: savedContactId,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionButton(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 65,
        height: 30,
        decoration: boxDecoration(radius: 5, bgColor: AppColors.primary),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  // FIX 4: Vehicle row — constrained image sizes, errorBuilder on all images
  Widget _buildVehicleRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _vehicleItem(
          imageWidget: buildNetworkImage(
            widget.model?.carImage,
            height: 50,
            width: 50,
            fit: BoxFit.contain,
            errorWidget: const SizedBox(
              height: 50,
              width: 50,
              child: Icon(Icons.directions_car, size: 40),
            ),
          ),
          label: widget.model?.carModel ?? '',
        ),
        _vehicleItem(
          imageWidget: buildNetworkImage(
            widget.model?.tripImage,
            height: 50,
            width: 50,
            fit: BoxFit.contain,
            errorWidget: const SizedBox(
              height: 50,
              width: 50,
              child: Icon(Icons.route, size: 40),
            ),
          ),
          label: widget.model?.tripType ?? '',
        ),
        _vehicleItem(
          imageWidget: Image.asset(
            "assets/images/manual.png",
            height: 50,
            width: 50,
            fit: BoxFit.contain,
          ),
          label: widget.model?.manualType ?? '',
        ),
      ],
    );
  }

  Widget _vehicleItem({required Widget imageWidget, required String label}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 50, width: 50, child: imageWidget),
        const SizedBox(height: 4),
        SizedBox(
          width: 80,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
      ],
    );
  }

  Future<void> setMarker() async {
    destination = LatLng(
      _toDouble(widget.model?.dropLatitude) ?? destination.latitude,
      _toDouble(widget.model?.dropLongitude) ?? destination.longitude,
    );
    sourceIcon = await bitmapFromNetworkImage(widget.model?.driverImage);
    if (mounted) setState(() {});
  }
}
