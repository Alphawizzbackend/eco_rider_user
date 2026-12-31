import 'dart:async';
import 'dart:convert';
import 'package:eco_rider_user/Screen/Mybooking/mybookingScreen.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Api services/api_services/apiBasehelper.dart';
import '../Api services/api_services/apiConstants.dart';
import '../Api services/api_services/apiStrings.dart';
import '../Helper/fare_lines.dart';
import '../Helper/Colors.dart';
import '../Widget/sos_alert.dart';
import '../Helper/extension.dart';
import '../Helper/responsive.dart';
import '../Helper/customeTost.dart';
import '../Helper/loadingwidget.dart';
import '../Model/ChargeModel.dart';
import '../Model/PromoCodeList.dart';
import '../Model/VehicleModel.dart';
import '../Model/sos_model.dart';
import '../Widget/custom_app_button.dart';
import '../Widget/promo_sheet.dart';
import '../Widget/widgets.dart';

class SelectVehicle extends StatefulWidget {
  String? cabId,
      dropAddress,
      pickAddress,
      dropLat,
      dropLng,
      pickupLat,
      pickCity,
      dropCity,
      cityId,
      distance,
      pickupLong;

  SelectVehicle(
      {Key? key,
      this.cabId,
      this.dropAddress,
      this.pickAddress,
      this.dropLat,
      this.pickupLong,
      this.pickupLat,
      this.pickCity,
      this.cityId,
      this.dropCity,
      this.distance,
      this.dropLng})
      : super(key: key);

  @override
  State<SelectVehicle> createState() => _SelectVehicleState();
}

class _SelectVehicleState extends State<SelectVehicle> with SafeSetState {
  GoogleMapController? mapController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    lat = widget.pickupLat;
    long = widget.pickupLong;
    destination = LatLng(double.tryParse(widget.dropLat ?? '') ?? 22.719568,
        double.tryParse(widget.dropLng ?? '') ?? 75.857727);
    _razorpayy = Razorpay();
    _razorpayy!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpayy!.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpayy!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    //getUserCurrentLocation();
    getVehicle();
    getPromoList();
    getuserdata();
  }

  @override
  void dispose() {
    _razorpayy?.clear();
    timeCtr.dispose();
    timeEndCtr.dispose();
    super.dispose();
  }

  // The booking exactly as it was sent to the server for the payment order.
  Map<String, dynamic>? _onlineBooking;
  // Set once the online payment succeeded.
  String? transactionId;
  bool? isOutstation;
  String? tripType = '';
  num? perKmCharge;
  num? distanceKm;
  double? distanceAmount;

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // The server checks these three values with Razorpay before it books.
    transactionId = response.paymentId.toString();
    _onlineBooking?['transaction_id'] = transactionId;
    _onlineBooking?['signature'] = response.signature ?? '';
    confirmbooking();
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() {
      isLoading = false;
    });
    Fluttertoast.showToast(msg: "Payment was not completed");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    setState(() {
      isLoading = false;
    });
  }

  Razorpay? _razorpayy;

  /// The server creates the payment order, so it knows the customer, the
  /// booking and the exact amount before any money is paid.
  Future<void> payOnline() async {
    setState(() {
      isLoading = true;
    });
    try {
      final booking = await _bookingParams();
      final order =
          await apiBaseHelper.postAPICall(createBookingOrderUrl, booking);
      if (!mounted) return;
      if (order['status'] != true) {
        Fluttertoast.showToast(msg: order['message'].toString());
        setState(() {
          isLoading = false;
        });
        return;
      }
      booking['order_id'] = order['data']['order_id'].toString();
      _onlineBooking = booking;
      _razorpayy?.open({
        'key': order['data']['key_id'],
        'order_id': order['data']['order_id'],
        'amount': order['data']['amount_paise'],
        'name': 'EcoRider',
        'description': 'EcoRider',
        'theme': {'color': '#F25019'}
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Fluttertoast.showToast(msg: "Unable to open the payment page");
    }
  }

  String getDoubledDuration(String? totalHours) {
    if (totalHours == null || totalHours.isEmpty) {
      return '0';
    }

    try {
      double hours = double.parse(totalHours);
      if (widget.cabId == '4') {
        hours = hours * 2;
      }
      return hours.toStringAsFixed(2);
    } catch (e) {
      return '0';
    }
  }

  bool isLoading = false;
  var userId;

  Future<Map<String, dynamic>> _bookingParams() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    userId = prefs.getString('userId');
    String finalDistance = widget.distance.toString();
    if (widget.cabId == '4') {
      try {
        double originalDistance = double.parse(widget.distance ?? '0');
        double doubledDistance = originalDistance * 2;
        finalDistance = doubledDistance.toStringAsFixed(2);
      } catch (e) {
      }
    }
    return {
      'user_id': userId.toString(),
      'trip_id': widget.cabId.toString(),
      'vehicle_id': selectVehicleId.toString(),
      'city_id': widget.cityId.toString(),
      'city_name': widget.pickCity.toString(),
      'reporting_time': reportingTime.toString(),
      'gst_amount': gstAmount.toString(),
      'admin_commission_amount': adminCommissionAmount.toString(),
      'admin_commission': adminCommission.toString(),
      // 'total_hours': totalHours.toString(),
      'night_hours': nightHours.toString(),
      'promo_code': appliedCode ?? '',
      'promo_discount': discount ?? '0',
      'per_hour_charge': perHourCharge.toString(),
      'night_charge_per_hour': nightChargePerHour.toString(),
      'base_amount': baseAmount.toString(),
      'is_outstation': isOutstation == true ? '1' : '0',
      // 'distance_km': (distanceKm ?? 0).toString(),
      'distance_km': finalDistance,
      'per_km_charge': (perKmCharge ?? 0).toString(),
      'distance_amount': (distanceAmount ?? 0).toString(),
      'trip_type_name': tripType?.toString() ?? '',
      'night_charge': nightCharge.toString(),
      'total_amount': finalAmt.toString(),
      'pickup_date': DateFormat('yyyy-MM-dd').format(
        DateTime.parse(
          selectedDate.toString(),
        ),
      ),
      'pickup_time': timeCtr.text,
      'drop_date': DateFormat('yyyy-MM-dd').format(
        DateTime.parse(
          selectedEndDate.toString(),
        ),
      ),
      'drop_lat': widget.dropLat.toString(),
      'drop_long': widget.dropLng.toString(),
      'drop_time': timeEndCtr.text,
      'pickup_address': widget.pickAddress.toString(),
      'drop_address': widget.dropAddress.toString(),
      // 'duration': finalDuration,
      'duration': totalHoursFormatted ?? '',
      'manual_type': isOn == false ? "Auto" : "Manual",
      // 'duration_time': '',
      'payment_type': _paymentMethod.toString(),
      "transaction_id": '',
      'latitude': widget.pickupLat ?? '', //lat.toString(),
      'longitude': widget.pickupLong ?? '', //long.toString(),
      'day_hours': (chargeList?.dayHours ?? 0).toString(),
      'day_amount': (chargeList?.dayAmount ?? 0).toString(),
      'use_wallet': _paymentMethod == 'Wallet' ? '1' : '0',
    };
  }

  Future<void> confirmbooking() async {
    setState(() {
      isLoading = true;
    });
    // A paid booking is repeated unchanged: the payment belongs to it.
    final param =
        transactionId != null ? _onlineBooking! : await _bookingParams();
    apiBaseHelper.postAPICall(bookindurl, param).then(
      (getDta) {
        bool error = getDta['status'];
        String msg = getDta['message'].toString();
        if (!mounted) return;
        if (error == true) {
          customSnackbar(context, msg.toString());
          setState(() {
            isLoading = false;
          });
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const MyblookingScr(),
            ),
          );
        } else {
          customSnackbar(context, msg.toString());
          setState(() {
            isLoading = false;
            if (getDta['payment_pending'] != true) {
              // The server refused this payment, it cannot be used again.
              transactionId = null;
              _onlineBooking = null;
            }
          });
        }
      },
    ).catchError((e) {
      customSnackbar(context, e.toString());
      setState(() {
        isLoading = false;
      });
    });
  }

  bool vehicleLoading = false;
  List<VehcileData> vehcileList = [];
  Future<void> getVehicle() async {
    final bool requestedGear = isOn;
    setState(() {
      vehicleLoading = true;
      vehcileList = [];
      selectVehicleId = null;
      selectedIndex = 0;
    });
    var param = {
      'cab_id': widget.cabId.toString(),
      'type': isOn == false ? "Auto" : "Manual",
    };
    apiBaseHelper.postAPICall(getVehicleurl, param).then(
      (getDta) {
        // The gear type was changed again while this request was running.
        if (requestedGear != isOn) return;
        bool error = getDta['status'];
        setState(() {
          if (error == true) {
            vehcileList = VehicleModel.fromJson(getDta).data ?? [];

            selectVehicleId =
                vehcileList.isNotEmpty ? vehcileList.first.id : null;
          }
          vehicleLoading = false;
        });
      },
    ).catchError((e) {
      if (requestedGear != isOn) return;
      setState(() {
        vehicleLoading = false;
      });
      Fluttertoast.showToast(msg: e.toString());
    });
  }

  //
  String? name;
  String? id;
  String? email;
  String? mobile;
  String? walletAmount;
  String? imagepath;
  bool isloading = false;

  getuserdata() async {
    setState(() {
      isloading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');

    var param = {
      'user_id': userId.toString(),
    };
    apiBaseHelper.postAPICall(getprofileurl, param).then(
      (getDta) {
        bool error = getDta['status'];
        String msg = getDta['message'];
        if (error == true) {
          setState(() {
            mobile = getDta['data']['mobile'] ?? mobile;
            name = getDta['data']['username'] ?? mobile;
            email = getDta['data']['email'] ?? mobile;
            imagepath = getDta['data']['image_path'] ?? "";
            walletAmount = getDta['data']['wallet_amount'] ?? "";
            id = getDta['data']['city_id'] ?? mobile;

            setState(() {
              isloading = false;
            });
          });
        } else {
          setState(() {
            isloading = false;
          });
        }
      },
    ).catchError((_) {
      setState(() {
        isloading = false;
      });
    });
  }

  String? selectVehicleId;

  String? totalHours,
      totalHoursFormatted,
      nightHours,
      perHourCharge,
      nightChargePerHour,
      baseAmount,
      gstAmount,
      reportingTime,
      adminCommissionAmount,
      adminCommission,
      nightCharge,
      totalAmount;
  ChargeData? chargeList;
  /// Loads the charges for the chosen vehicle and time; false when it failed.
  Future<bool> getCharges() async {
    setState(() {
      isLoading = true;
    });
    String finalDistance = widget.distance.toString();
    if (widget.cabId == '4') {
      try {
        double originalDistance = double.parse(widget.distance ?? '0');
        double doubledDistance = originalDistance * 2;
        finalDistance = doubledDistance.toStringAsFixed(2);
      } catch (e) {
      }
    }
    var param = {
      'from_date': DateFormat('yyyy-MM-dd')
          .format(DateTime.parse(selectedDate.toString())),
      'from_time': timeCtr.text,
      'to_date': DateFormat('yyyy-MM-dd')
          .format(DateTime.parse(selectedEndDate.toString())),
      'to_time': timeEndCtr.text,
      'city_id': widget.cityId.toString(),
      'city_name': widget.pickCity.toString(),
      'distance_km': finalDistance,
      'car_model_id': selectVehicleId.toString(),
      'type': isOn == false ? "Auto" : "Manual",
    };
    try {
      final getDta = await apiBaseHelper.postAPICall(getChargeurl, param);
      if (getDta['status'] != true) {
        Fluttertoast.showToast(msg: getDta['message'].toString());
        return false;
      }
      setState(() {
        chargeList = GetChargeModel.fromJson(getDta).data;
        totalHours = getDta['data']['total_hours'].toString();
        totalHoursFormatted =
            getDta['data']['total_hours_formatted']?.toString();
        gstAmount = getDta['data']['gst_amount'].toString();
        reportingTime = getDta['data']['reporting_time'].toString();
        adminCommissionAmount =
            getDta['data']['admin_commission_amount'].toString();
        adminCommission = getDta['data']['admin_commission'].toString();
        nightHours = getDta['data']['night_hours'].toString();
        perHourCharge = getDta['data']['per_hour_charge'].toString();
        nightChargePerHour =
            getDta['data']['night_charge_per_hour'].toString();
        baseAmount = getDta['data']['base_amount'].toString();
        isOutstation = getDta['data']['is_outstation'];
        perKmCharge = chargeList?.perKmCharge;
        tripType = getDta['data']['trip_type']?.toString() ?? '';
        distanceAmount =
            double.tryParse('${getDta['data']['distance_amount']}') ?? 0;
        distanceKm = chargeList?.distanceKm;
        nightCharge = getDta['data']['night_charge'].toString();
        finalAmt = double.parse(getDta['data']['total_amount'].toString());
        discount = null;
        appliedCode = null;
      });
      return true;
    } catch (_) {
      Fluttertoast.showToast(
          msg: 'Unable to get the charges. Please try again.');
      return false;
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  /// The code whose discount is in [finalAmt]; null without a promo code.
  String? appliedCode;

  List<PromoData> promoList = [];

  void removePromo() {
    setState(() {
      appliedCode = null;
      discount = null;
      finalAmt = double.tryParse('${chargeList?.totalAmount}') ?? finalAmt;
    });
  }

  Future<void> choosePromo() async {
    final promo = await showPromoSheet(context, promoList,
        double.tryParse('${chargeList?.totalAmount}') ?? 0);
    if (promo != null) applyCode(promo.promocode, chargeList?.totalAmount);
  }

  Future<void> getPromoList() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');
    var param = {'user_id': userId.toString()};
    apiBaseHelper.postAPICall(getPromo, param).then(
      (getDta) {
        bool error = getDta['status'];
        if (error == true) {
          setState(() {
            promoList = PromoCodeListModel.fromJson(getDta).data ?? [];
          });
        }
      },
    ).catchError((_) {
      // Booking works without promo codes.
    });
  }

  String? discount;
  double? finalAmt;

  Future<void> applyCode(String? promoCode, amount) async {
    if (isLoading) return;
    setState(() {
      isLoading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var param = {
      'promo_code': promoCode.toString(),
      'user_id': prefs.getString('userId').toString(),
      'final_total': amount.toString()
    };
    apiBaseHelper.postAPICall(applyPromoCode, param).then(
      (getDta) {
        bool error = getDta['status'];
        String msg = getDta['message'].toString();
        if (error == true) {
          setState(() {
            // Used up only when the booking is saved, so it can be removed.
            appliedCode = promoCode;
            discount = getDta['discount'].toString();

            final double total =
                (double.tryParse('${chargeList?.totalAmount}') ?? 0) -
                    (double.tryParse(discount.toString()) ?? 0.0);
            finalAmt = double.parse(total.toStringAsFixed(2));

            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
        Fluttertoast.showToast(msg: msg);
      },
    ).catchError((e) {
      setState(() {
        isLoading = false;
      });
      Fluttertoast.showToast(msg: e.toString());
    });
  }

  int selectedIndex = 0;
  String? dropLat, dropLong, dropLocation;
  bool isOn = true;
  String? lat;
  String? long;
  Position? currentLocation;
  String? currentAddres;

  List<LatLng> polylineCoordinates = [];

  LatLng destination = const LatLng(22.719568, 75.857727);
  bool showCarTypeContainer = true;

  Future<void> getUserCurrentLocation() async {
    LocationPermission permission;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) {
        return Future.error('Location Not Available');
      }
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    lat = position.latitude.toString();
    long = position.longitude.toString();

    List<Placemark> placemark = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
      // localeIdentifier: "en",
    );

    if (mounted) {
      setState(() {
        currentAddres =
            "${placemark[0].street}, ${placemark[0].subLocality}, ${placemark[0].locality}";
        lat = position.latitude.toString();
        long = position.longitude.toString();

      });
    }

    // Move map camera to current location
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

  bool isManual = true;
  DateTime? selectedDate;
  DateTime? selectedEndDate;
  TimeOfDay? selectedTime;
  TimeOfDay? selectedEndTime;
  Duration? selectedDuration;

  Future<void> pickDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      if (selectedEndDate != null && date.isAfter(selectedEndDate!)) {
        Fluttertoast.showToast(msg: 'Start date should be earlier than end date');
      } else {
        setState(() {
          selectedDate = date;
          // Reset times so user fills them fresh
          selectedTime = null;
          selectedEndTime = null;
          timeCtr.clear();
          timeEndCtr.clear();
          totalHours = null;
          totalHoursFormatted = null;
        });
      }
    }
  }

  Future<void> pickEndDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: selectedDate ?? DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      if (selectedDate != null && date.isBefore(selectedDate!)) {
        Fluttertoast.showToast(
            msg: 'End date should be later than start date');
      } else {
        setState(() {
          selectedEndDate = date;
          // Reset end time so user fills it fresh
          selectedEndTime = null;
          timeEndCtr.clear();
          totalHours = null;
          totalHoursFormatted = null;
        });
      }
    }
  }

  String formatDuration(String? totalHours, {bool isOutstationRound = false}) {
    if (totalHours == null || totalHours.isEmpty || totalHours == 'Duration') {
      return '0 hrs 0 mins';
    }

    try {
      double hours = double.parse(totalHours);
      if (isOutstationRound) {
        hours = hours * 2;
      }

      // Separate whole hours and decimal part
      int wholeHours = hours.floor();
      double decimalPart = hours - wholeHours;

      // Convert decimal to minutes (0.60 = 60 minutes, not 100 minutes)
      int minutes = (decimalPart * 60).round();

      // Handle case where minutes >= 60
      if (minutes >= 60) {
        wholeHours += 1;
        minutes = 0;
      }

      return '$wholeHours hrs $minutes mins';
    } catch (e) {
      return '0 hrs 0 mins';
    }
  }

  Future<TimeOfDay?> pickTime(
      BuildContext context, TimeOfDay? initialTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
              // selected AM/PM
              tertiaryContainer: AppColors.primary,
              onTertiaryContainer: Colors.white,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    return picked;
  }

  /// The page can stay open until the chosen start is over.
  bool _startHasPassed() {
    try {
      final start = DateFormat("yyyy-MM-dd hh:mm a").parse(
        "${DateFormat("yyyy-MM-dd").format(selectedDate!)} ${timeCtr.text}",
      );
      return start.isBefore(DateTime.now().subtract(const Duration(minutes: 10)));
    } catch (_) {
      return false; // The server checks it again.
    }
  }

  String formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    // Always 12-hour text: the estimate and the API read it back as "h:mm a",
    // also on phones that are set to the 24-hour clock.
    final format = DateFormat('h:mm a');
    return format.format(dt);
  }

  Future<void> pickDuration() async {
    Duration? duration = await showDialog<Duration>(
      context: context,
      builder: (context) {
        Duration tempDuration = const Duration(hours: 1);
        return AlertDialog(
          title: const Text("Select Duration"),
          content: DropdownButton<int>(
            value: tempDuration.inHours,
            items: List.generate(12, (index) => index + 1)
                .map((hour) => DropdownMenuItem(
                      value: hour,
                      child: Text("$hour hours"),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                tempDuration = Duration(hours: value);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, tempDuration),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
    if (duration != null) {
      setState(() {
        selectedDuration = duration;
      });
    }
  }

  int currentContainer = 0;

  Widget _buildCarTypeContainer() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Centered "Vehicle Type" heading
          const Center(
            child: Text(
              "Vehicle Type",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Horizontal scrollable vehicle cards
          vehicleLoading
              ? SizedBox(
                  height: 120,
                  child: Center(child: LoadingWidget2(context)),
                )
              : vehcileList.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Text(
                      "No Vehicle Available",
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              : SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: vehcileList.length,
                    itemBuilder: (context, index) {
                      final option = vehcileList[index];
                      final isSelected = selectedIndex == index;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                            selectVehicleId = vehcileList[index].id.toString();
                          });
                        },
                        child: Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.grey.shade300,
                              width: isSelected ? 2.5 : 1.0,
                            ),
                            color: Colors.white,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.network(
                                "${option.carImage}",
                                height: 55,
                                width: 75,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.directions_car, size: 40),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                option.carModel ?? '',
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
          const SizedBox(height: 16),
          // GEAR TYPE label
          const Text(
            "GEAR TYPE",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          // Auto / Manual toggle
          GestureDetector(
            onTap: () {
              setState(() {
                isOn = !isOn;
              });
              getVehicle();
            },
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 10),
                    decoration: BoxDecoration(
                      color: !isOn ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      'Auto',
                      style: TextStyle(
                        color: !isOn ? Colors.white : Colors.black54,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 10),
                    decoration: BoxDecoration(
                      color: isOn ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      'Manual',
                      style: TextStyle(
                        color: isOn ? Colors.white : Colors.black54,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Schedule button - full width
          InkWell(
            onTap: () {
              if (selectVehicleId == null) {
                if (!vehicleLoading) {
                  Fluttertoast.showToast(msg: 'Please select a vehicle');
                }
                return;
              }
              setState(() {
                currentContainer = 1;
              });
            },
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.primary,
              ),
              child: const Center(
                child: Text(
                  'Schedule',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextEditingController timeCtr = TextEditingController();
  TextEditingController timeEndCtr = TextEditingController();

  String getCityName(String address) {
    if (address.isEmpty) {
      return '';
    }

    String normalized = address.toLowerCase().trim();


    // Remove all Indian states
    List<String> states = [
      'andhra pradesh',
      'arunachal pradesh',
      'assam',
      'bihar',
      'chhattisgarh',
      'goa',
      'gujarat',
      'haryana',
      'himachal pradesh',
      'jharkhand',
      'karnataka',
      'kerala',
      'madhya pradesh',
      'mp',
      'maharashtra',
      'manipur',
      'meghalaya',
      'mizoram',
      'nagaland',
      'odisha',
      'punjab',
      'rajasthan',
      'sikkim',
      'tamil nadu',
      'telangana',
      'tripura',
      'uttar pradesh',
      'up',
      'uttarakhand',
      'west bengal',
      'wb',
      'india',
      'bharat'
    ];

    for (var state in states) {
      normalized = normalized.replaceAll(state, '');
    }

    // Remove pincodes and numbers
    normalized = normalized.replaceAll(RegExp(r'\b\d{6}\b'), '');
    normalized = normalized.replaceAll(RegExp(r'\d+'), '');

    // Clean commas and spaces
    normalized = normalized.replaceAll(RegExp(r',+'), ',');
    normalized = normalized.replaceAll(RegExp(r'\s+'), ' ');
    normalized = normalized.replaceAll(RegExp(r'^,+|,+$'), '');
    normalized = normalized.trim();


    // Split by comma
    List<String> parts = normalized
        .split(',')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    Map<String, String> metroAreaMapping = {
      'rajarhat': 'kolkata',
      'newtown': 'kolkata',
      'new town': 'kolkata',
      'salt lake': 'kolkata',
      'bidhannagar': 'kolkata',
      'dum dum': 'kolkata',
      'howrah': 'kolkata',
      'park circus': 'kolkata',
      'park street': 'kolkata',
      'ballygunge': 'kolkata',
      'behala': 'kolkata',
      'jadavpur': 'kolkata',
      'tollygunge': 'kolkata',
      'garia': 'kolkata',
      'sealdah': 'kolkata',
      'ultadanga': 'kolkata',
      'beraberi': 'kolkata',
      'tali park': 'kolkata',
      'aa iid': 'kolkata',
      'srcm rd': 'kolkata',
      'andheri': 'mumbai',
      'bandra': 'mumbai',
      'thane': 'mumbai',
      'noida': 'delhi',
      'gurgaon': 'delhi',
      'gurugram': 'delhi',
    };
    for (String part in parts) {
      String cleanPart = part.trim().toLowerCase();
      if (metroAreaMapping.containsKey(cleanPart)) {
        return metroAreaMapping[cleanPart]!;
      }
      for (String key in metroAreaMapping.keys) {
        if (cleanPart.contains(key)) {
          return metroAreaMapping[key]!;
        }
      }
      List<String> majorCities = [
        'kolkata',
        'mumbai',
        'delhi',
        'bangalore',
        'chennai',
        'hyderabad',
        'pune',
        'ahmedabad',
        'indore',
        'bhopal'
      ];
      if (majorCities.contains(cleanPart)) {
        return cleanPart;
      }
    }
    List<String> ignoreWords = [
      'near',
      'road',
      'rd',
      'street',
      'lane',
      'sector',
      'block',
      'phase',
      'colony',
      'nagar',
      'pur',
      'ganj',
      'market',
      'circle',
      'square',
      'station',
      'railway',
      'bus',
      'stand',
      'park',
      'garden',
      'no'
    ];

    List<String> validParts = parts.where((part) {
      String cleanPart = part.trim().toLowerCase();
      if (cleanPart.length < 3) return false;
      for (var ignore in ignoreWords) {
        if (cleanPart == ignore || cleanPart.contains(ignore)) return false;
      }
      return true;
    }).toList();


    if (validParts.isNotEmpty) {
      String result = validParts.last.trim().toLowerCase();
      return result;
    }

    String fallback = parts.isNotEmpty ? parts.first.trim().toLowerCase() : '';
    return fallback;
  }

  Widget _buildScheduleContainer() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.black),
              SizedBox(width: 8),
              Text(
                "Schedule",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const Divider(
            color: Colors.black,
          ),
          Row(
            children: [
              const Icon(Icons.calendar_month_outlined),
              const SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () {
                    pickDate();
                  },
                  child: Text(
                    selectedDate != null
                        ? DateFormat('dd-MM-yyyy').format(selectedDate!)
                        : "Start Date",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.calendar_month_outlined),
              const SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () {
                    pickEndDate();
                  },
                  child: Text(
                    selectedEndDate != null
                        ? DateFormat('dd-MM-yyyy').format(selectedEndDate!)
                        : "End Date",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const Divider(),
          Row(
            children: [
              const Icon(Icons.timer),
              const SizedBox(width: 5),
              Expanded(
                child: InkWell(
                onTap: () async {
                  if (selectedDate == null) {
                    Fluttertoast.showToast(msg: 'Select start date first');
                    return;
                  }
                  TimeOfDay? pickedtime = await pickTime(context, selectedTime);
                  if (!mounted) return;
                  if (pickedtime != null) {
                    final now = DateTime.now();
                    final selectedStartDate = DateTime(
                      selectedDate!.year,
                      selectedDate!.month,
                      selectedDate!.day,
                      pickedtime.hour,
                      pickedtime.minute,
                    );

                    final isToday = DateTime(selectedDate!.year,
                            selectedDate!.month, selectedDate!.day)
                        .isAtSameMomentAs(
                            DateTime(now.year, now.month, now.day));

                    if (isToday && selectedStartDate.isBefore(now)) {
                      Fluttertoast.showToast(msg: 'Cannot select past time');
                      return;
                    }
                    setState(() {
                      selectedTime = pickedtime;
                      timeCtr.text = formatTimeOfDay(pickedtime);
                      if (selectedEndTime != null &&
                          selectedEndDate == selectedDate) {
                        final endDateTime = DateTime(
                          selectedEndDate!.year,
                          selectedEndDate!.month,
                          selectedEndDate!.day,
                          selectedEndTime!.hour,
                          selectedEndTime!.minute,
                        );

                        if (endDateTime.isBefore(selectedStartDate)) {
                          selectedEndTime = null;
                          timeEndCtr.clear();
                        }
                      }
                    });
                  }
                },
                child: Text(
                  selectedTime != null
                      ? "${selectedTime?.format(context)}"
                      : (timeCtr.text != ''
                          ? DateFormat("hh:mm a").format(
                              DateFormat("HH:mm:ss").parse(timeCtr.text))
                          : 'Start Time'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.timer),
              const SizedBox(width: 5),
              Expanded(
                child: InkWell(
                // onTap: () async {
                //   if (selectedTime == null || selectedDate == null) {
                //     Fluttertoast.showToast(
                //         msg: 'Please select start time first');
                //     return;
                //   }
                //
                //   TimeOfDay? pickedtime =
                //       await pickTime(context, selectedEndTime);
                //   if (pickedtime != null) {
                //     if (selectedEndDate == null) {
                //       Fluttertoast.showToast(msg: 'Select end date first');
                //       return;
                //     }
                //
                //     final startDateTime = DateTime(
                //       selectedDate!.year,
                //       selectedDate!.month,
                //       selectedDate!.day,
                //       selectedTime!.hour,
                //       selectedTime!.minute,
                //     );
                //
                //     final endDateTime = DateTime(
                //       selectedEndDate!.year,
                //       selectedEndDate!.month,
                //       selectedEndDate!.day,
                //       pickedtime.hour,
                //       pickedtime.minute,
                //     );
                //
                //     // 🔒 End time must be after start time
                //     if (endDateTime.isBefore(startDateTime)) {
                //       if (selectedDate == selectedEndDate) {
                //         Fluttertoast.showToast(
                //             msg:
                //                 'Please change end date or select a later time');
                //       } else {
                //         Fluttertoast.showToast(
                //             msg: 'End time should be greater than start time');
                //       }
                //       return;
                //     }
                //
                //     // ✅ Valid
                //     setState(() {
                //       selectedEndTime = pickedtime;
                //       timeEndCtr.text = pickedtime.format(context).toString();
                //       getCharges();
                //     });
                //   }
                // },
                onTap: () async {
                  if (selectedTime == null || selectedDate == null) {
                    Fluttertoast.showToast(
                        msg: 'Please select start time first');
                    return;
                  }
                  if (selectedEndDate == null) {
                    Fluttertoast.showToast(msg: 'Select end date first');
                    return;
                  }

                  TimeOfDay? pickedtime =
                      await pickTime(context, selectedEndTime);
                  if (!mounted) return;
                  if (pickedtime != null) {
                    final startDateTime = DateTime(
                      selectedDate!.year,
                      selectedDate!.month,
                      selectedDate!.day,
                      selectedTime!.hour,
                      selectedTime!.minute,
                    );

                    final endDateTime = DateTime(
                      selectedEndDate!.year,
                      selectedEndDate!.month,
                      selectedEndDate!.day,
                      pickedtime.hour,
                      pickedtime.minute,
                    );
                    if (selectedEndDate == selectedDate &&
                        endDateTime.isBefore(startDateTime)) {
                      Fluttertoast.showToast(msg: 'End time should be later than start time');
                      return;
                    }
                    setState(() {
                      selectedEndTime = pickedtime;
                      timeEndCtr.text = formatTimeOfDay(pickedtime);
                    });
                    getCharges();
                  }
                },
                child: Text(
                  selectedEndTime != null
                      ? "${selectedEndTime?.format(context)}"
                      : (timeEndCtr.text != ''
                          ? DateFormat("hh:mm a").format(
                              DateFormat("HH:mm:ss").parse(timeEndCtr.text))
                          : 'End Time'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              ),
            ],
          ),
          const Divider(),
          Row(
            children: [
              const Icon(Icons.timelapse),
              const SizedBox(width: 5),
              InkWell(
                onTap: () {
                  // pickDuration();
                },
                child: Text(
                  formatDuration(totalHours,
                      isOutstationRound: widget.cabId == ''),
                  style: const TextStyle(fontSize: 16),
                ),
                // child: Text(
                //   "${totalHours ?? Duration} Hr.",
                // ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: () async {
              if (isLoading) return;
              if (selectedDate == null ||
                  selectedEndDate == null ||
                  timeCtr.text.isEmpty ||
                  timeEndCtr.text.isEmpty) {
                Fluttertoast.showToast(msg: "Please Pick Date and Time First");
                return;
              }
              try {
                DateTime startDateTime = DateFormat("yyyy-MM-dd hh:mm a").parse(
                  "${DateFormat("yyyy-MM-dd").format(selectedDate!)} ${timeCtr.text}",
                );
                DateTime endDateTime = DateFormat("yyyy-MM-dd hh:mm a").parse(
                  "${DateFormat("yyyy-MM-dd").format(selectedEndDate!)} ${timeEndCtr.text}",
                );
                Duration diff = endDateTime.difference(startDateTime);
                bool isSameCity = false;
                String pickCity = '';
                String dropCity = '';
                Map<String, String> metroAreaMapping = {
                  // Kolkata Metro
                  'rajarhat': 'kolkata',
                  'newtown': 'kolkata',
                  'new town': 'kolkata',
                  'salt lake': 'kolkata',
                  'bidhannagar': 'kolkata',
                  'dum dum': 'kolkata',
                  'howrah': 'kolkata',
                  'park circus': 'kolkata',
                  'park street': 'kolkata',
                  'ballygunge': 'kolkata',
                  'behala': 'kolkata',
                  'jadavpur': 'kolkata',
                  'tollygunge': 'kolkata',
                  'garia': 'kolkata',
                  'sealdah': 'kolkata',
                  'ultadanga': 'kolkata',
                  'beraberi': 'kolkata',
                  'tali park': 'kolkata',
                  'aa iid': 'kolkata',
                  'narendranagar': 'kolkata',
                  'narayanpur': 'kolkata',
                  'gopalpur': 'kolkata',
                  'andheri': 'mumbai',
                  'bandra': 'mumbai',
                  'borivali': 'mumbai',
                  'thane': 'mumbai',
                  'navi mumbai': 'mumbai',
                  'noida': 'delhi',
                  'gurgaon': 'delhi',
                  'gurugram': 'delhi',
                  'faridabad': 'delhi',
                  'ghaziabad': 'delhi',
                };
                String normalizeCityName(String cityName) {
                  String normalized = cityName.trim().toLowerCase();

                  if (metroAreaMapping.containsKey(normalized)) {
                    return metroAreaMapping[normalized]!;
                  }
                  for (String key in metroAreaMapping.keys) {
                    if (normalized.contains(key)) {
                      return metroAreaMapping[key]!;
                    }
                  }
                  return normalized;
                }

                if (widget.pickCity != null &&
                    widget.dropCity != null &&
                    widget.pickCity!.isNotEmpty &&
                    widget.dropCity!.isNotEmpty) {
                  pickCity = normalizeCityName(widget.pickCity!);
                  dropCity = normalizeCityName(widget.dropCity!);
                  isSameCity = pickCity == dropCity;
                }
                // Priority 2: Extract from addresses
                else if (widget.pickAddress != null &&
                    widget.dropAddress != null &&
                    widget.pickAddress!.isNotEmpty &&
                    widget.dropAddress!.isNotEmpty) {

                  pickCity = getCityName(widget.pickAddress!);
                  dropCity = getCityName(widget.dropAddress!);


                  isSameCity = pickCity == dropCity;
                } else {
                }


                int minHours = isSameCity ? 3 : 5;


                if (diff.inHours < minHours) {
                  Fluttertoast.showToast(
                    msg: isSameCity
                        ? "Same city booking requires at least 3 hours."
                        : "Different city booking requires at least 5 hours.",
                  );
                  return;
                }

                if (!await getCharges()) return;
                setState(() {
                  currentContainer = 2;
                });
              } catch (e) {
                Fluttertoast.showToast(msg: "Invalid time format");
              }
            },
            child: Container(
              width: double.infinity,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColors.primary,
              ),
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Get Estimate',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool isBefore(TimeOfDay t1, TimeOfDay t2) {
    return t1.hour < t2.hour || (t1.hour == t2.hour && t1.minute < t2.minute);
  }

  bool isSameDate(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  String _paymentMethod = 'Cash';

  Widget _buildConfirmContainer() {
    double adminFee =
        double.tryParse(chargeList?.adminCommissionAmount?.toString() ?? '0') ??
            0;

    double gst = double.tryParse(chargeList?.gstAmount?.toString() ?? '0') ?? 0;

    double totalAdminCharge = adminFee + gst;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: Responsive.isSmallPhone(context)
            ? Responsive.height(context) * 0.48
            : Responsive.height(context) * 0.52,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Cab Image and Name
            Row(
              children: [
                Image.network(
                  chargeList?.cars?.carImagePath ?? '',
                  height: 50,
                  width: 50,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.car_rental),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${chargeList?.cars?.carModel ?? ''} - ${chargeList?.type ?? ''}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // _buildInfoRow('From Date/Time:',
            //     '${chargeList?.fromDate ?? ''} ${chargeList?.fromTime ?? ''}'),
            // const SizedBox(height: 10),
            // _buildInfoRow('To Date/Time:',
            //     '${chargeList?.toDate ?? ''} ${chargeList?.toTime ?? ''}'),
            _buildInfoRow(
              'From Date/Time:',
              '${formatDate(chargeList?.fromDate)} ${chargeList?.fromTime ?? ''}',
            ),

            SizedBox(height: 10),

            _buildInfoRow(
              'To Date/Time:',
              '${formatDate(chargeList?.toDate)} ${chargeList?.toTime ?? ''}',
            ),
            const SizedBox(height: 10),
            promoList.isNotEmpty
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_offer_outlined,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            appliedCode == null
                                ? 'Have a promo code?'
                                : '$appliedCode applied',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        TextButton(
                          // A paid booking is repeated unchanged.
                          onPressed: isLoading || transactionId != null
                              ? null
                              : appliedCode == null
                                  ? choosePromo
                                  : removePromo,
                          child: Text(
                              appliedCode == null ? 'View offers' : 'Remove'),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),

            const Divider(),

            // 1. Total Hours
            if (chargeList?.totalHours != null &&
                chargeList!.totalHours.toString().isNotEmpty &&
                chargeList!.totalHours != 0)
              buildChargeRow(
                  'Total Hours',
                  formatDuration(chargeList?.totalHours.toString(),
                      isOutstationRound: widget.cabId == '4')),

            // 2. Distance Charges (per_km_charge * distance_km) = distance_amount
            if (chargeList?.distanceAmount != null &&
                chargeList!.distanceAmount != 0)
              buildChargeRow(
                'Distance Charges (₹${chargeList?.perKmCharge ?? 0}/km × ${chargeList?.distanceKm ?? 0}km)',
                '₹ ${(chargeList!.distanceAmount is double ? chargeList!.distanceAmount.toStringAsFixed(2) : chargeList!.distanceAmount)}',
              ),

            // 3. Day Charge (per_hour_charge * day_hours) = day_amount
            if (chargeList?.dayAmount != null &&
                chargeList!.dayAmount.toString().isNotEmpty &&
                chargeList!.dayAmount != 0)
              buildChargeRow(
                'Day Charge (₹${chargeList?.perHourCharge ?? 0}/hr × ${chargeList?.dayHours ?? 0} hrs)',
                '₹ ${chargeList?.dayAmount ?? 0}',
              ),

            // 4. Night Charge (night_charge_per_hour * night_hours) = night_charge
            if (chargeList?.nightCharge != null && chargeList!.nightCharge != 0)
              buildChargeRow(
                'Night Charge (₹${chargeList?.nightChargePerHour ?? 0}/hr × ${chargeList?.nightHours ?? 0} hrs)',
                '₹ ${chargeList?.nightCharge ?? 0}',
              ),

            // 5. Base Charge: the sum of lines 2 to 4, shown only without them
            if (showBaseCharge(
                base: chargeList?.baseAmount,
                distance: chargeList?.distanceAmount,
                day: chargeList?.dayAmount,
                night: chargeList?.nightCharge))
              buildChargeRow(
                  'Base Charge', '₹ ${chargeList?.baseAmount ?? ''}'),

            // 6. Platform Charge (admin_commission_amount + gst_amount)
            if (chargeList?.adminCommissionAmount != null &&
                chargeList!.adminCommissionAmount != 0)
              buildChargeRow(
                'Platform Charge',
                '₹ ${((double.tryParse(chargeList?.adminCommissionAmount?.toString() ?? '0') ?? 0) + (double.tryParse(chargeList?.gstAmount?.toString() ?? '0') ?? 0)).toStringAsFixed(2)}',
              ),

            if (discount != null && discount.toString().isNotEmpty)
              buildChargeRow('PromoCode', '- ₹ ${discount.toString()}'),

            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  '₹ ${(finalAmt ?? 0).toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildPaymentMethodSection(),

            const SizedBox(height: 12),
            // No driver is chosen yet at this point, a driver accepts later
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade800),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      size: 20, color: Colors.brown.shade800),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Please note: some drivers are marked '
                      '"$documentsPendingText". If such a driver accepts your '
                      'ride, you will see this label in your booking details.',
                      style:
                          TextStyle(fontSize: 13, color: Colors.brown.shade800),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                minimumSize: const Size(double.infinity, 48),
              ),
              onPressed: () {
                if (isLoading || finalAmt == null) return;
                if (transactionId != null) {
                  // Already paid online but the booking request failed: only
                  // the booking is repeated, not the payment.
                  _paymentMethod = 'Razorpay';
                  confirmbooking();
                  return;
                }
                if (_startHasPassed()) {
                  Fluttertoast.showToast(
                    msg: 'The start time has passed. Please choose a new time.',
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                  );
                  return;
                }
                if (_paymentMethod == 'Wallet') {
                  final double balance =
                      double.tryParse(walletAmount ?? '0') ?? 0;
                  final double total = finalAmt ?? 0;
                  if (balance < total) {
                    Fluttertoast.showToast(
                      msg: 'Insufficient Wallet Balance',
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                    );
                    return;
                  }
                  confirmbooking();
                } else if (_paymentMethod == 'Cash') {
                  confirmbooking();
                } else {
                  payOnline();
                }
              },
              child: CustomButton(
                textt: !isLoading ? _confirmButtonLabel() : "Please Wait ...",
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _confirmButtonLabel() {
    if (transactionId != null) return 'Confirm Booking';
    switch (_paymentMethod) {
      case 'Razorpay':
        return 'Pay ₹ ${(finalAmt ?? 0).toStringAsFixed(2)}';
      case 'Wallet':
        return 'Pay with Wallet';
      default:
        return 'Confirm Booking';
    }
  }

  Widget _buildPaymentMethodSection() {
    final double balance = double.tryParse(walletAmount ?? '0') ?? 0;
    final double total = finalAmt ?? 0;
    final bool insufficientWallet =
        _paymentMethod == 'Wallet' && balance < total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.payment_rounded,
                color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              'Payment Method',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: Responsive.fontSize(context, 15),
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildPaymentOption(
          value: 'Cash',
          title: 'Cash',
          subtitle: 'Pay driver after the ride',
          icon: Icons.payments_outlined,
        ),
        const SizedBox(height: 8),
        _buildPaymentOption(
          value: 'Razorpay',
          title: 'Online Payment',
          subtitle: 'UPI, Card & Net Banking',
          icon: Icons.credit_card_rounded,
        ),
        const SizedBox(height: 8),
        _buildPaymentOption(
          value: 'Wallet',
          title: 'Wallet',
          subtitle: 'Available balance: ₹ ${walletAmount ?? '0'}',
          icon: Icons.account_balance_wallet_outlined,
        ),
        if (_paymentMethod == 'Wallet') ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: insufficientWallet
                  ? AppColors.error.withOpacity(0.08)
                  : AppColors.success.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: insufficientWallet
                    ? AppColors.error.withOpacity(0.35)
                    : AppColors.success.withOpacity(0.35),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  insufficientWallet
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline_rounded,
                  color:
                      insufficientWallet ? AppColors.error : AppColors.success,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    insufficientWallet
                        ? 'Insufficient balance. Add ₹ ${(total - balance).toStringAsFixed(2)} more.'
                        : '₹ ${total.toStringAsFixed(2)} will be deducted from wallet.',
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 12),
                      fontWeight: FontWeight.w600,
                      color: insufficientWallet
                          ? AppColors.error
                          : AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final bool isSelected = _paymentMethod == value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _paymentMethod = value),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withOpacity(0.07)
                : AppColors.whiteTemp,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.onSurfaceMuted.withOpacity(0.22),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.14)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.onSurfaceMuted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 14),
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 12),
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.onSurfaceMuted.withOpacity(0.5),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildChargeRow(String title, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Text(
              amount,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  String formatDate(String? date) {
    if (date == null || date.isEmpty) return "";
    try {
      DateTime dt = DateTime.parse(date);
      return "${dt.day.toString().padLeft(2, '0')}-"
          "${dt.month.toString().padLeft(2, '0')}-"
          "${dt.year}";
    } catch (e) {
      return date;
    }
  }

  final Completer<GoogleMapController> _controller = Completer();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          centerTitle: true,
          elevation: 1,
          title: const Text(
            "Choose Vehicle",
            style: TextStyle(
              fontWeight: FontWeight.w100,
              color: Colors.white,
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          actionsIconTheme: const IconThemeData(color: Colors.white),
          actions: [
            InkWell(
              onTap: () {
                _showEmergencyDialog(context);
              },
              child: Padding(
                padding: const EdgeInsets.only(right: 15, top: 10, bottom: 10),
                child: Image.asset(
                  'assets/images/sosmain.png',
                  height: 35,
                  width: 35,
                ),
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height / 1.4,
              width: MediaQuery.of(context).size.width,
              child: lat == null
                  ? Center(child: LoadingWidget2(context))
                  : GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(double.parse(lat!), double.parse(long!)),
                        zoom: 13.5,
                      ),
                      markers: {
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
                          color: AppColors.mapRoute,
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
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: Responsive.isSmallPhone(context)
                      ? Responsive.height(context) * 0.48
                      : Responsive.height(context) * 0.55,
                ),
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.whiteTemp,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    (currentContainer == 0)
                        ? _buildCarTypeContainer()
                        : (currentContainer == 1)
                            ? _buildScheduleContainer()
                            : _buildConfirmContainer()
                  ],
                ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<SosModel?> fetchEmergencyNumbers() async {
    try {
      var request = http.Request(
        'POST',
        Uri.parse('${baseUrl1}Sos/getEmergency_numbers'),
      );

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String responseBody = await response.stream.bytesToString();

        Map<String, dynamic> jsonData = json.decode(responseBody);
        return SosModel.fromJson(jsonData);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

// Method to make phone call
  Future<void> makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );

    try {
      if (!await launchUrl(launchUri)) {
        Fluttertoast.showToast(
          msg: 'Could not launch $phoneNumber',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error opening dialer',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  void _showEmergencyDialog(BuildContext context) async {
    // Show loading dialog first
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        );
      },
    );

    // Fetch emergency numbers
    SosModel? sosModel = await fetchEmergencyNumbers();
    if (!context.mounted) return;

    // Close loading dialog
    Navigator.pop(context);

    // Show emergency numbers dialog
    if (sosModel != null && sosModel.data != null) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.red.shade50, Colors.white],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    children: [
                      Icon(
                        Icons.emergency,
                        color: Colors.red,
                        size: 30,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Emergency Numbers',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  const SosAlertButton(),

                  SizedBox(height: 15),

                  // Police Number
                  if ((sosModel.data!.policeNumber ?? '').isNotEmpty)
                    _buildEmergencyCard(
                      context,
                      'Police',
                      sosModel.data!.policeNumber!,
                      Icons.local_police,
                      Colors.blue,
                    ),

                  SizedBox(height: 15),

                  // Ambulance Number
                  if ((sosModel.data!.ambulanceNumber ?? '').isNotEmpty)
                    _buildEmergencyCard(
                      context,
                      'Ambulance',
                      sosModel.data!.ambulanceNumber!,
                      Icons.local_hospital,
                      Colors.red,
                    ),

                  SizedBox(height: 15),

                  // Fire Number
                  if ((sosModel.data!.fireNumber ?? '').isNotEmpty)
                    _buildEmergencyCard(
                      context,
                      'Fire',
                      sosModel.data!.fireNumber!,
                      Icons.local_fire_department,
                      Colors.orange,
                    ),

                  SizedBox(height: 20),

                  // Close Button
                  // TextButton(
                  //   onPressed: () {
                  //     Navigator.pop(context);
                  //   },
                  //   child: Text(
                  //     'Close',
                  //     style: TextStyle(
                  //       color: Colors.grey.shade700,
                  //       fontSize: 16,
                  //     ),
                  //   ),
                  // ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Colors.white, // text white karo for contrast
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      // Show error dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Emergency'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                    'Unable to fetch emergency numbers. Call your local emergency number, or send an alert.'),
                SizedBox(height: 15),
                SosAlertButton(),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  Widget _buildEmergencyCard(
    BuildContext context,
    String title,
    String number,
    IconData icon,
    Color color,
  ) {
    return InkWell(
      onTap: () {
        makePhoneCall(number);
      },
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            SizedBox(width: 15),

            // Title and Number
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    number,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),

            // Call Icon
            Icon(
              Icons.phone,
              color: color,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
