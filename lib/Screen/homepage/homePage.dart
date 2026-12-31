import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:map_location_picker/map_location_picker.dart';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:eco_rider_user/Vehicl/SelectVehicle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../splash/IntroScreen.dart';
import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiConstants.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/validators.dart';
import '../../Helper/auth_session.dart';
import '../../Helper/extension.dart';
import '../../Helper/image_helper.dart';
import '../../Helper/rating_prompt.dart';
import '../../Helper/responsive.dart';
import '../../Helper/loadingwidget.dart';
import '../../Model/CabTypeModel.dart';
import '../../Model/allBookingModel.dart';
import '../../Model/sos_model.dart';
import '../Mybooking/mybookingScreen.dart';
import '../auth/loginScreen.dart';
import '../faq/faqScreen.dart';
import '../notification/notification.dart';
import '../privecy/privecy.dart';
import '../profile/updateProfile.dart';
import '../refer/ReferListScreen.dart';
import '../refer/referScreen.dart';
import '../support/ChatScreen.dart';
import '../support/customerSupport.dart';
import '../termcondition/termCondition.dart';
import '../tranjection/PaymentTransaction.dart';
import '../tranjection/WalletTransactionScreen.dart';
import '../../Widget/sos_alert.dart';
import '../../Widget/widgets.dart';

class HomeScr extends StatefulWidget {
  BookingDataModel? model;
  HomeScr({Key? key, this.model}) : super(key: key);

  @override
  State<HomeScr> createState() => _HomeScrState();
}

class _HomeScrState extends State<HomeScr> with SafeSetState {
  int selectedIndex = 0;
  BookingDataModel? model;

  final List<RideOption> rideOptions = [
    RideOption('InCity Round', Icons.directions_car),
    RideOption('InCity One-Way', Icons.directions_car_outlined),
    RideOption('Multi Outstation', Icons.local_taxi),
    RideOption('Outstation', Icons.airport_shuttle),
  ];

  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      new GlobalKey<RefreshIndicatorState>();

  Future<Null> _refresh() {
    return callApi();
  }

  Future<Null> callApi() async {
    getTripType();
  }

  Set<Marker> _driverMarkers = {};
  Timer? _driverUpdateTimer;
  BitmapDescriptor? _driverMarkerIcon;
  Future<void> _initializeDriverIcon() async {
    try {
      _driverMarkerIcon = await ecoRiderMapMarkerIcon();
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> getNearbyDrivers() async {
    try {
      var request = http.Request(
        'POST',
        Uri.parse('${baseUrl}view_map'),
      );

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseBody = await response.stream.bytesToString();
        var data = json.decode(responseBody);

        if (data["status"] == true && data["data"] != null) {
          List drivers = data["data"];
          Set<Marker> newMarkers = {};

          for (var driver in drivers) {
            double? lat = double.tryParse(driver["latitude"]?.toString() ??
                driver["lat"]?.toString() ??
                "0");
            double? lng = double.tryParse(driver["longitude"]?.toString() ??
                driver["lng"]?.toString() ??
                "0");

            if (lat != null && lng != null && lat != 0 && lng != 0) {
              final markerIcon =
                  _driverMarkerIcon ?? await ecoRiderMapMarkerIcon();

              newMarkers.add(
                Marker(
                  markerId: MarkerId("driver_${driver["id"]}"),
                  position: LatLng(lat, lng),
                  icon: markerIcon,
                  visible: true,
                  anchor: const Offset(0.5, 0.5),
                  zIndex: 2,
                  infoWindow: InfoWindow(
                    title: driver["user_name"] ??
                        driver["name"] ??
                        driver["driver_name"] ??
                        "Driver",
                    // The map shows a single line here
                    snippet: documentsPending(driver["is_verified"])
                        ? documentsPendingText
                        : "Vehicle: ${driver["car_no"] ?? driver["vehicle_no"] ?? 'N/A'}\nType: ${driver["car_type"] ?? 'N/A'}",
                  ),
                ),
              );
            }
          }

          if (mounted) {
            setState(() {
              _driverMarkers = {};
              _driverMarkers = newMarkers;
            });
          }

        } else {
          // No driver available any more: remove the old markers.
          setState(() {
            _driverMarkers = {};
          });
        }
      }
    } catch (_) {
      // Tried again by the timer.
    }
  }

  void _startDriverLocationUpdates() {
    _driverUpdateTimer?.cancel();
    _driverUpdateTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      getNearbyDrivers();
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          // Back closes the open menu first
          if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
            _scaffoldKey.currentState?.closeDrawer();
            return false;
          }
          // Exit confirmation dialog
          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Exit App'),
              content: const Text('Do you want to exit?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('No'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child:
                      const Text('Yes', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
          return shouldExit ?? false;
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
            // white clock and battery icons on the dark bar
            value: SystemUiOverlayStyle.light,
            child: SafeArea(
            child: Scaffold(
                key: _scaffoldKey,
                appBar: AppBar(
                  backgroundColor: AppColors.primary,
                  centerTitle: true,
                  elevation: 1,
                  title: const Text(
                    "Home",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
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
                        padding: const EdgeInsets.only(
                            right: 15, top: 10, bottom: 10),
                        child: Image.asset(
                          'assets/images/sosmain.png',
                          height: 35,
                          width: 35,
                        ),
                      ),
                    ),
                  ],
                ),
                drawer: Drawer(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      UserAccountsDrawerHeader(
                        accountName: Text(
                          name ?? mobile ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 18),
                        ),
                        accountEmail: Text(
                          email ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 15),
                        ),
                        currentAccountPicture: buildAvatar(imagepath),
                        decoration:
                            const BoxDecoration(color: AppColors.primary),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const UpdateProfile(),
                            ),
                          );
                        },
                        child: tabProfile(context, "Profile"),
                      ),
                      InkWell(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MyblookingScr(),
                                ));
                          },
                          child: tabProfile(context, "My Booking")),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationScr(),
                            ),
                          );
                        },
                        child: tabProfile(context, "Notifications"),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SupportScr(),
                            ),
                          );
                        },
                        child: tabProfile(context, 'Customer Support'),
                      ),

                      // InkWell(
                      //   onTap: () async {
                      //     final SharedPreferences prefs =
                      //         await SharedPreferences.getInstance();
                      //     userId = prefs.getString('userId');
                      //     Navigator.push(
                      //         context,
                      //         MaterialPageRoute(
                      //           builder: (context) => ChatScreen(
                      //             userId: userId.toString(),
                      //             userType: 'user',
                      //             contactId: '',
                      //             contactName: name.toString(),
                      //             contactEmail: email.toString(),
                      //           ),
                      //         ));
                      //   },
                      //   child: tabProfile(context, 'Customer Chat'),
                      // ),
                      // Complete Navigation Code with Proper ContactId Retrieval

                      // InkWell(
                      //   onTap: () async {
                      //     final SharedPreferences prefs =
                      //         await SharedPreferences.getInstance();
                      //     String? userId = prefs.getString('userId');
                      //
                      //     String contactKey =
                      //         'contact_id_${widget.model?.uneaqueId?.toString() ?? ''}';
                      //
                      //     String? savedContactId = prefs.getString(contactKey);
                      //
                      //     print('Opening chat with contactKey: $contactKey');
                      //     print('Retrieved contactId: $savedContactId');
                      //
                      //     await Navigator.push(
                      //       context,
                      //       MaterialPageRoute(
                      //         builder: (context) => ChatScreen(
                      //           userId: userId.toString(),
                      //           userType: 'user',
                      //           contactId: savedContactId,
                      //           contactName: name.toString(),
                      //           contactEmail: email.toString(),
                      //           // bookingId: widget.model!.uneaqueId.toString(),
                      //           bookingId:
                      //               widget.model?.uneaqueId?.toString() ?? "0",
                      //           driverId: '',
                      //         ),
                      //       ),
                      //     );
                      //   },
                      //   child: tabProfile(context, 'Customer Chat'),
                      // ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PaymentTransaction(),
                            ),
                          );
                        },
                        child: tabProfile(context, "Payment"),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const WalletTransactionScreen(),
                            ),
                          );
                        },
                        child: tabProfile(context, "Wallet"),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReferEarn(),
                            ),
                          );
                        },
                        child: tabProfile(context, "Refer & Earn"),
                      ),
                      // InkWell(
                      //   onTap: () {
                      //     Navigator.push(
                      //       context,
                      //       MaterialPageRoute(
                      //         builder: (context) => ReferListScreen(),
                      //       ),
                      //     );
                      //   },
                      //   child: tabProfile(context, "Referral History"),
                      // ),
                      // InkWell(
                      //     onTap: () {
                      //       Navigator.push(
                      //           context,
                      //           MaterialPageRoute(
                      //             builder: (context) =>
                      //                 Tranjection(walletBalance: walletAmount),
                      //           ));
                      //     },
                      //     child: tabProfile(context, "Wallet")),
                      // InkWell(
                      //     onTap: () {
                      //       Navigator.push(
                      //           context,
                      //           MaterialPageRoute(
                      //             builder: (context) => const MyblookingScr(),
                      //           ));
                      //     },
                      //     child: tabProfile(context, "My Booking")),
                      // InkWell(
                      //     onTap: () {
                      //       Navigator.push(
                      //           context,
                      //           MaterialPageRoute(
                      //             builder: (context) => const ChangePasswordinHome(),
                      //           ));
                      //     },
                      //     child: tabProfile(context, "Change Password")),
                      InkWell(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const PrivecyScr(),
                                ));
                          },
                          child: tabProfile(context, 'Privacy Policy')),
                      InkWell(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const TermsConditionScrr(),
                                ));
                          },
                          child: tabProfile(context, 'Terms & Conditions')),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FaqsScrr(),
                            ),
                          );
                        },
                        child: tabProfile(context, 'FAQs'),
                      ),
                      // InkWell(
                      //   onTap: () {
                      //     Navigator.push(
                      //       context,
                      //       MaterialPageRoute(
                      //         builder: (context) => const SupportScr(),
                      //       ),
                      //     );
                      //   },
                      //   child: tabProfile(context, 'Customer Support'),
                      // ),
                      // InkWell(
                      //   onTap: () {
                      //     Navigator.push(
                      //       context,
                      //       MaterialPageRoute(
                      //         builder: (context) => ChatScreen(),
                      //       ),
                      //     );
                      //   },
                      //   child: tabProfile(context, 'Chat Screen'),
                      // ),
                      InkWell(
                        onTap: () {
                          showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: const Text("Confirm Logout"),
                                  content:
                                      const Text("Are you sure you want to logout?"),
                                  actions: <Widget>[
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary),
                                      child: const Text(
                                        "YES",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      onPressed: () async {
                                        await sessionremove();
                                        Navigator.pop(context); // Dialog close
                                        Navigator.pushAndRemoveUntil(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  LoginPage()),
                                          (route) => false,
                                        );
                                      },
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary),
                                      child: const Text(
                                        "NO",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                  ],
                                );
                              });
                        },
                        child: tabProfile(context, "Logout"),
                      ),
                    ],
                  ),
                ),
                body: RefreshIndicator(
                    key: _refreshIndicatorKey,
                    onRefresh: () async {
                      await _refresh();
                    },
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height,
                      ),
                      child: Stack(
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height / 1.2,
                            child: lat == null
                                ? Center(child: LoadingWidget2(context))
                                : SizedBox(
                                    height: MediaQuery.of(context).size.height /
                                        1.2,
                                    child: lat == null
                                        ? Center(child: LoadingWidget2(context))
                                        : GoogleMap(
                                            initialCameraPosition:
                                                CameraPosition(
                                              target: LatLng(
                                                double.parse(lat ?? ""),
                                                double.parse(long ?? ""),
                                                // double.parse(lat ?? "22.719568"),
                                                // double.parse(long ?? "75.857727"),
                                              ),
                                              zoom: 13.5,
                                            ),
                                            // Keep the map controls clear of the
                                            // address card and trip type panel.
                                            padding: const EdgeInsets.only(
                                                top: 150, bottom: 290),
                                            markers: {
                                              if (currentLocation != null)
                                              Marker(
                                                visible: true,
                                                draggable: false,
                                                icon: BitmapDescriptor
                                                    .defaultMarkerWithHue(
                                                        BitmapDescriptor
                                                            .hueGreen),
                                                markerId: const MarkerId(
                                                    "currentLocation"),
                                                position: LatLng(
                                                  double.parse(lat ?? ""),
                                                  double.parse(long ?? ""),
                                                ),
                                                infoWindow: const InfoWindow(
                                                  title: "You are here",
                                                  snippet:
                                                      "Your current location",
                                                ),
                                              ),
                                              ..._driverMarkers,
                                              if (dropLocation != null &&
                                                  dropLat != null &&
                                                  dropLong != null)
                                                Marker(
                                                  markerId: const MarkerId(
                                                      "destination"),
                                                  position: LatLng(
                                                    double.parse(dropLat!),
                                                    double.parse(dropLong!),
                                                  ),
                                                  icon: BitmapDescriptor
                                                      .defaultMarkerWithHue(
                                                          BitmapDescriptor
                                                              .hueRed),
                                                  infoWindow: InfoWindow(
                                                    title: "Drop Location",
                                                    snippet: dropLocation,
                                                  ),
                                                ),
                                            },
                                            polylines: {
                                              Polyline(
                                                visible: polylineCoordinates
                                                    .isNotEmpty,
                                                jointType: JointType.mitered,
                                                polylineId:
                                                    const PolylineId("route"),
                                                points: polylineCoordinates,
                                                color: AppColors.mapRoute,
                                                width: 6,
                                              ),
                                            },
                                            onMapCreated: (mapController) {
                                              if (!_controller.isCompleted) {
                                                _controller
                                                    .complete(mapController);
                                              }
                                            },
                                            myLocationButtonEnabled:
                                                true, // Current location button
                                            zoomControlsEnabled:
                                                true, // Zoom buttons
                                            mapType: MapType.normal,
                                            compassEnabled: true,
                                            rotateGesturesEnabled: true,
                                            scrollGesturesEnabled: true,
                                            tiltGesturesEnabled: true,
                                            zoomGesturesEnabled: true,
                                          ),
                                  ),
                          ),
                          Positioned(
                            top: 8,
                            left: Responsive.hPadding(context) * 0.5,
                            right: Responsive.hPadding(context) * 0.5,
                            child: Container(
                              padding: EdgeInsets.all(
                                  Responsive.isSmallPhone(context) ? 8 : 10),
                              decoration: BoxDecoration(
                                color: AppColors.whiteTemp.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: const [
                                  BoxShadow(
                                      color: AppColors.cardShadow,
                                      blurRadius: 4),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "From",
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              _buildThemedMapLocationPicker(
                                            MapLocationPickerConfig(
                                              apiKey: _googleMapsApiKey,
                                              initialPosition: LatLng(
                                                pickupLat != null
                                                    ? double.parse(pickupLat!)
                                                    : 22.719568,
                                                pickupLong != null
                                                    ? double.parse(pickupLong!)
                                                    : 75.857727,
                                              ),
                                              // useCurrentLocation: true,
                                              onNext: (result) async {
                                                if (result != null) {
                                                  try {
                                                    currentAddres = result
                                                        .formattedAddress
                                                        .toString();
                                                    pickupLat = result
                                                        .geometry!.location.lat
                                                        .toString();
                                                    pickupLong = result
                                                        .geometry!.location.lng
                                                        .toString();

                                                    List<Placemark> place =
                                                        await placemarkFromCoordinates(
                                                      result.geometry!.location
                                                          .lat,
                                                      result.geometry!.location
                                                          .lng,
                                                    );

                                                    pickCity =
                                                        place.first.locality ??
                                                            '';

                                                    setState(() {});
                                                    if (mounted)
                                                      Navigator.of(context)
                                                          .pop();
                                                  } catch (e) {
                                                    Fluttertoast.showToast(
                                                        msg:
                                                            "Unable to use this location. Please try again.");
                                                  }
                                                }
                                              },
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(Icons.location_on_outlined,
                                            color: AppColors.pickup),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            currentAddres != null &&
                                                    currentAddres!.isNotEmpty
                                                ? currentAddres!
                                                : "Select pickup location...",
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  const Text(
                                    "Where to go",
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                _buildThemedMapLocationPicker(
                                                  MapLocationPickerConfig(
                                                    apiKey: _googleMapsApiKey,
                                                    initialPosition: LatLng(
                                                        22.719568, 75.857727),
                                                    onNext: (result) async {
                                                      if (result != null) {
                                                        final String? newCity;
                                                        try {
                                                          final location = result
                                                              .geometry!
                                                              .location;
                                                          final place =
                                                              await placemarkFromCoordinates(
                                                                  location.lat,
                                                                  location.lng);
                                                          newCity = place
                                                              .first.locality;
                                                        } catch (_) {
                                                          Fluttertoast.showToast(
                                                              msg:
                                                                  "Unable to use this location. Please try again.");
                                                          return;
                                                        }
                                                        if ((cabId == '3' ||
                                                                cabId == '4') &&
                                                            _isSameCity(pickCity,
                                                                newCity)) {
                                                          Fluttertoast.showToast(
                                                              msg:
                                                                  "In ${cabList[selectedIndex].type} Pickup and Drop City can't be same");
                                                        } else {
                                                          dropLocation = result
                                                              .formattedAddress
                                                              .toString();
                                                          dropLat = result
                                                              .geometry!
                                                              .location
                                                              .lat
                                                              .toString();
                                                          dropLong = result
                                                              .geometry!
                                                              .location
                                                              .lng
                                                              .toString();

                                                          dropCity = newCity;

                                                          setState(() {});
                                                          if (mounted)
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                        }
                                                      }
                                                    },
                                                  ),
                                                )),
                                      );
                                    },
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          color: AppColors.drop,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            dropLocation != null
                                                ? "$dropLocation"
                                                : "Drop Location",
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              constraints: BoxConstraints(
                                maxHeight:
                                    MediaQuery.of(context).size.height * 0.5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(20),
                                  topRight: Radius.circular(20),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, -3),
                                  ),
                                ],
                              ),
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    // Title
                                    const Text(
                                      'Choose trip type',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // In The City Section
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(
                                              left: 0, bottom: 8),
                                          child: Text(
                                            'In The City',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: _buildTripTypeButton(
                                                  title: cabList.isNotEmpty &&
                                                          cabList.length > 0
                                                      ? cabList[0]
                                                          .type
                                                          .toString()
                                                      : 'One Way trip',
                                                  isSelected:
                                                      selectedIndex == 0,
                                                  onTap: () {
                                                    if (cabList.isNotEmpty) {
                                                      _handleCabSelection(0);
                                                    }
                                                  },
                                                ),
                                              ),
                                              const SizedBox(width: 15),
                                              Expanded(
                                                child: _buildTripTypeButton(
                                                  title: cabList.isNotEmpty &&
                                                          cabList.length > 1
                                                      ? cabList[1]
                                                          .type
                                                          .toString()
                                                      : 'Round Trip',
                                                  isSelected:
                                                      selectedIndex == 1,
                                                  onTap: () {
                                                    if (cabList.length > 1) {
                                                      _handleCabSelection(1);
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 16),

                                    // Outstation Section
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(
                                              left: 0, bottom: 8),
                                          child: Text(
                                            'Outstation',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: _buildTripTypeButton(
                                                  title: cabList.isNotEmpty &&
                                                          cabList.length > 2
                                                      ? cabList[2]
                                                          .type
                                                          .toString()
                                                      : 'One Way trip',
                                                  isSelected:
                                                      selectedIndex == 2,
                                                  onTap: () {
                                                    if (cabList.length > 2) {
                                                      _handleCabSelection(2);
                                                    }
                                                  },
                                                ),
                                              ),
                                              const SizedBox(width: 15),
                                              Expanded(
                                                child: _buildTripTypeButton(
                                                  title: cabList.isNotEmpty &&
                                                          cabList.length > 3
                                                      ? cabList[3]
                                                          .type
                                                          .toString()
                                                      : 'Round Trip',
                                                  isSelected:
                                                      selectedIndex == 3,
                                                  onTap: () {
                                                    if (cabList.length > 3) {
                                                      _handleCabSelection(3);
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 20),

                                    // Continue Button
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 0),
                                      child: InkWell(
                                        onTap: () async {
                                          if (isLoading) return;
                                          if (cabId == null || cabId!.isEmpty) {
                                            Fluttertoast.showToast(
                                              msg: "Please select a cab option",
                                              backgroundColor: Colors.black87,
                                              textColor: Colors.white,
                                            );
                                            return;
                                          }
                                          if (pickupLat == null ||
                                              pickupLong == null ||
                                              Validators.clean(currentAddres).isEmpty) {
                                            Fluttertoast.showToast(
                                              msg:
                                                  "Please select pickup location",
                                              backgroundColor: Colors.black87,
                                              textColor: Colors.white,
                                            );
                                            return;
                                          }
                                          if (Validators.clean(dropLocation)
                                              .isEmpty) {
                                            Fluttertoast.showToast(
                                              msg: "Please enter drop location",
                                              backgroundColor: Colors.black87,
                                              textColor: Colors.white,
                                            );
                                            return;
                                          }
                                          if ((cabId == '1' || cabId == '2') &&
                                              pickCity != dropCity) {
                                            Fluttertoast.showToast(
                                              msg:
                                                  "For In-City trips, pickup and drop must be in the same city. Please change the location.",
                                              backgroundColor: Colors.orange,
                                              textColor: Colors.white,
                                              toastLength: Toast.LENGTH_LONG,
                                            );
                                            return;
                                          }

                                          // Validation 4: Outstation trips - Different city honi chahiye
                                          if ((cabId == '3' || cabId == '4') &&
                                              _isSameCity(pickCity, dropCity)) {
                                            Fluttertoast.showToast(
                                              msg:
                                                  "For Outstation trips, pickup and drop must be in different cities",
                                              backgroundColor: Colors.orange,
                                              textColor: Colors.white,
                                              toastLength: Toast.LENGTH_LONG,
                                            );
                                            return;
                                          }
                                          if (pickupLat != null &&
                                              pickupLong != null &&
                                              dropLat != null &&
                                              dropLong != null) {
                                            setState(() => isLoading = true);
                                            try {
                                              distance =
                                                  await calculateDistance(
                                                double.parse(pickupLat!),
                                                double.parse(pickupLong!),
                                                double.parse(dropLat!),
                                                double.parse(dropLong!),
                                              );
                                            } catch (e) {
                                              distance = "0";
                                            }
                                            setState(() => isLoading = false);
                                          }
                                          if (!mounted) return;
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  SelectVehicle(
                                                cabId: cabId.toString(),
                                                dropAddress: dropLocation!,
                                                pickAddress:
                                                    currentAddres ?? '',
                                                dropLat:
                                                    dropLat?.toString() ?? '',
                                                dropLng:
                                                    dropLong?.toString() ?? '',
                                                pickupLat: pickupLat,
                                                pickupLong: pickupLong,
                                                pickCity: pickCity,
                                                dropCity: dropCity,
                                                distance: distance ?? '0',
                                                cityId: id,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Container(
                                          width: double.infinity,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(25),
                                            color: AppColors.primary,
                                          ),
                                          child: Center(
                                            child: isLoading
                                                ? const SizedBox(
                                                    height: 22,
                                                    width: 22,
                                                    child:
                                                        CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2.5,
                                                    ),
                                                  )
                                                : const Text(
                                                    'Continue',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ))))));
  }

  Widget _buildTripTypeButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: Responsive.isSmallPhone(context) ? 44 : 50,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.whiteTemp,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              title.trim().replaceAll(RegExp(r'\s+'), ' '),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // An unknown city (address lookup gave none) never counts as the same city.
  bool _isSameCity(String? a, String? b) =>
      a != null && a.isNotEmpty && a == b;

  void _handleCabSelection(int index) {
    if (index >= cabList.length) return;

    // Logic: Outstation trips (ID 3 or 4) can't have same pickup and drop city
    if ((cabList[index].id.toString() == '3' ||
            cabList[index].id.toString() == '4') &&
        _isSameCity(pickCity, dropCity)) {
      Fluttertoast.showToast(
        msg: "In ${cabList[index].type} Pickup and Drop City can't be same",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } else {
      setState(() {
        selectedIndex = index;
        cabId = cabList[index].id.toString();
      });
    }
  }

  String formatDuration(String totalHours) {
    if (totalHours == null || totalHours.isEmpty) return '0 hrs 0 mins';

    try {
      double hours = double.parse(totalHours);
      int wholeHours = hours.floor();
      int minutes = ((hours - wholeHours) * 60).round();

      return '$wholeHours hrs $minutes mins';
    } catch (e) {
      return '0 hrs 0 mins';
    }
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

// Method to show emergency dialog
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
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Colors.white, // 👈 Text color
                        fontSize: 16,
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

// Widget to build emergency card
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

  String? cabId;

  Widget tabProfile(BuildContext context, String tabName) {
    return Container(
      height: 50,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const SizedBox(
          width: 15,
        ),
        Text(
          tabName,
          style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: AppColors.tabtextColor,
              fontSize: 15),
        ),
        const Spacer(),
        const Icon(
          Icons.arrow_forward_ios,
          color: Colors.black,
          size: 16,
        ),
        const SizedBox(
          width: 5,
        ),
      ]),
    );
  }

  TextEditingController pickupLocationcontroller = TextEditingController();
  TextEditingController droplocationcontroller = TextEditingController();

  // Future<void> sessionremove() async {
  //   final SharedPreferences prefs = await SharedPreferences.getInstance();
  //
  //   prefs.remove("userId");
  // }
  Future<void> sessionremove() async {
    await AuthSession.logout();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("userId");
    await prefs.clear();
    // Whoever signs out knows the app: do not show the introduction again
    await prefs.setBool(introSeenKey, true);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _initializeDriverIcon().then((_) {
      if (!mounted) return;
      getNearbyDrivers();
      _startDriverLocationUpdates();
    });
    getUserCurrentLocation();
    getuserdata();
    getTripType();
    _ratingPrompt.start();
  }

  late final RatingPrompt _ratingPrompt = RatingPrompt(context);

  @override
  void dispose() {
    _ratingPrompt.stop();
    _driverUpdateTimer?.cancel();
    super.dispose();
  }

  String? name;
  String? userId;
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
            imagepath = getDta['data']['user_image'] ??
                getDta['data']['image_path'] ??
                "";
            walletAmount = getDta['data']['wallet_amount'] ?? "";
            id = getDta['data']['city_id'] ?? "";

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

  List<CabData> cabList = [];

  getTripType() async {
    setState(() {
      isloading = true;
    });
    apiBaseHelper.getAPICall(getCabTypeurl).then(
      (getDta) {
        bool error = getDta['status'];
        if (error == true) {
          setState(() {
            cabList = CabTypeModel.fromJson(getDta).needHelp ?? [];
            if (cabList.isNotEmpty) {
              selectedIndex = 0;
              cabId = cabList[0].id.toString();
            }
            isloading = false;
          });
        } else {
          setState(() {
            isloading = false;
          });
        }
      },
    ).catchError((e) {
      setState(() {
        isloading = false;
      });
      Fluttertoast.showToast(msg: e.toString());
    });
  }

  deleteAccount() async {
    setState(() {
      isloading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');
    var param = {
      'user_id': userId.toString(),
    };
    apiBaseHelper.postAPICall(deleteAccounturl, param).then(
      (getDta) {
        bool error = getDta['status'];
        String msg = getDta['message'];
        if (error == true) {
          setState(() {
            isloading = false;
          });
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => LoginPage()));
          sessionremove();
        } else {
          setState(() {
            isloading = false;
          });
        }
      },
    );
  }

  bool isLoading = false;

  String? dropLat,
      dropLong,
      dropLocation,
      pickupLat,
      pickupLong,
      pickCity,
      distance,
      dropCity;

  Future<String> calculateDistance(
      double startLat, double startLng, double endLat, double endLng) async {
    try {
      final String url = "https://maps.googleapis.com/maps/api/directions/json"
          "?origin=$startLat,$startLng"
          "&destination=$endLat,$endLng"
          "&key=AIzaSyBWG0ZCi63QT7H6rDeP7FUTxP12GHhwrZM";

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["status"] == "OK" &&
            data["routes"] != null &&
            data["routes"].isNotEmpty) {
          // distance value is in meters
          int distanceInMeters =
              data["routes"][0]["legs"][0]["distance"]["value"];
          double distanceInKm = distanceInMeters / 1000;
          return distanceInKm.toStringAsFixed(2);
        }
      }
    } catch (_) {
      // Straight-line distance below is used instead.
    }

    // Fallback to straight-line distance
    double distanceInMeters = Geolocator.distanceBetween(
      startLat,
      startLng,
      endLat,
      endLng,
    );
    double distanceInKm = distanceInMeters / 1000;
    return distanceInKm.toStringAsFixed(2);
  }

  Position? currentLocation;
  String? currentAddres;
  String? lat;
  String? long;

  Future<void> getUserCurrentLocation() async {
    final Position position;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 20));
    } catch (_) {
      // Permission refused, location switched off or no signal: show the map
      // at the default place, the pickup can still be chosen by hand.
      if (!mounted) return;
      setState(() {
        lat = destination.latitude.toString();
        long = destination.longitude.toString();
      });
      Fluttertoast.showToast(
          msg:
              "Unable to get your location. Please select the pickup location.");
      return;
    }
    if (!mounted) return;

    // The user may already have chosen a pickup point meanwhile.
    final bool setPickup = pickupLat == null;
    setState(() {
      currentLocation = position;
      lat = position.latitude.toString();
      long = position.longitude.toString();
      destination = LatLng(position.latitude, position.longitude);
      if (setPickup) {
        pickupLat = lat;
        pickupLong = long;
      }
    });
    if (!setPickup) return;

    List<Placemark> placemark = [];
    try {
      placemark = await placemarkFromCoordinates(
          position.latitude, position.longitude);
    } catch (_) {}
    if (placemark.isEmpty || pickupLat != lat || pickupLong != long) return;
    // localeIdentifier: "en"),
    if (mounted) {
      setState(() {
        currentAddres = [
          placemark[0].street,
          placemark[0].subLocality,
          placemark[0].locality
        ].where((part) => part != null && part.isNotEmpty).join(', ');
        pickCity = placemark[0].locality;
      });
    }
  }

  final Completer<GoogleMapController> _controller = Completer();
  List<LatLng> polylineCoordinates = [];
  static LatLng destination =
      LatLng(double.parse("22.719568"), double.parse("75.857727"));

  static const String _googleMapsApiKey =
      "AIzaSyBWG0ZCi63QT7H6rDeP7FUTxP12GHhwrZM";

  Widget _buildThemedMapLocationPicker(MapLocationPickerConfig config) {
    final themedConfig = config.copyWith(
      floatingControlsColor: AppColors.primary,
      floatingControlsIconColor: Colors.white,
    );

    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
              onPrimary: Colors.white,
            ),
      ),
      child: CupertinoTheme(
        data: CupertinoTheme.of(context).copyWith(
          primaryColor: AppColors.primary,
        ),
        child: MapLocationPicker(config: themedConfig),
      ),
    );
  }

  String _getCabTypeMessage(int index) {
    if (index >= cabList.length || cabList.isEmpty) return '';

    final cabType = cabList[index].type?.toString() ?? '';
    final cabId = cabList[index].id?.toString() ?? '';

    // Check by ID first (more reliable)
    switch (cabId) {
      case '1': // InCity Round
        return 'For One-Way rides, users pay extra for the driver’s return.';
      case '2': // InCity One-Way
        return 'For One-Way rides, users pay extra for the driver’s return.';
      case '3': // Multi Outstation
        return 'For Round Trips, users cover the driver’s stay and food.';
      case '4': // Outstation
        return 'For Round Trips, users cover the driver’s stay and food.';
      default:
        // Fallback to type name checking
        if (cabType.toLowerCase().contains('in') &&
            (cabType.toLowerCase().contains('city') ||
                cabType.toLowerCase().contains('the city'))) {
          return 'For One-Way rides, users pay extra for the driver’s return.';
        } else if (cabType.toLowerCase().contains('outstation') &&
            cabType.toLowerCase().contains('one')) {
          return 'For One-Way rides, users pay extra for the driver’s return.';
        } else if (cabType.toLowerCase().contains('round') ||
            cabType.toLowerCase().contains('multi')) {
          return 'For Round Trips, users cover the driver’s stay and food.';
        }
        return '';
    }
  }
}

class RideOption {
  final String title;
  final IconData icon;

  RideOption(this.title, this.icon);
}
