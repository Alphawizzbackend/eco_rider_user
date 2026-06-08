import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:map_location_picker/map_location_picker.dart';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:eco_rider_user/Vehicl/SelectVehicle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiConstants.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/image_helper.dart';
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

class HomeScr extends StatefulWidget {
  BookingDataModel? model;
  HomeScr({Key? key, this.model}) : super(key: key);

  @override
  State<HomeScr> createState() => _HomeScrState();
}

class _HomeScrState extends State<HomeScr> {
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
      _driverMarkerIcon = await carMapMarkerIcon();
      if (mounted) setState(() {});
      print(" Car marker loaded successfully");
    } catch (e) {
      print(" Error loading car marker: $e");
    }
  }

  Future<void> getNearbyDrivers() async {
    try {
      var headers = {
        'Cookie': 'ci_session=e4d2aa2c13a696882c8a6b0f27337b2c27619758',
      };

      var request = http.Request(
        'POST',
        Uri.parse('${baseUrl}view_map'),
      );

      request.headers.addAll(headers);
      var response = await request.send();

      if (response.statusCode == 200) {
        var responseBody = await response.stream.bytesToString();
        var data = json.decode(responseBody);

        print("Driver API Response: $responseBody");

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
              final markerIcon = _driverMarkerIcon ?? await carMapMarkerIcon();

              newMarkers.add(
                Marker(
                  markerId: MarkerId("driver_${driver["id"]}"),
                  position: LatLng(lat, lng),
                  icon: markerIcon,
                  visible: true,
                  anchor: const Offset(0.5, 0.5),
                  zIndex: 2,
                  infoWindow: InfoWindow(
                    title: driver["name"] ?? driver["driver_name"] ?? "Driver",
                    snippet:
                        "Vehicle: ${driver["car_no"] ?? driver["vehicle_no"] ?? 'N/A'}\nType: ${driver["car_type"] ?? 'N/A'}",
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

          print(" Added ${newMarkers.length} driver markers on map");
        }
      } else {
        print("Driver API Error: ${response.reasonPhrase}");
      }
    } catch (e) {
      print(" Error fetching nearby drivers: $e");
    }
  }

  void _startDriverLocationUpdates() {
    _driverUpdateTimer?.cancel();
    _driverUpdateTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      getNearbyDrivers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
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
        child: SafeArea(
            child: Scaffold(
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
                          name ?? "$mobile" ?? '',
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
                        currentAccountPicture: CircleAvatar(
                          backgroundImage: NetworkImage(
                            imagepath.toString() ?? "",
                          ),
                        ),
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
                          child: tabProfile(context, 'Term & Conditions')),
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
                                      const Text("Are you sure to Logout?"),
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
                                            markers: {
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
                                              _controller
                                                  .complete(mapController);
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
                                    "From......",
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
                                                    print(
                                                        "Error updating pickup location: $e");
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
                                            color: AppColors.drop),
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
                                    "Where to go....",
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
                                                        if (cabId == '4' &&
                                                            pickCity ==
                                                                dropCity) {
                                                          Fluttertoast.showToast(
                                                              msg:
                                                                  "In ${cabList.last.type} Pickup and Drop City can't be same");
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

                                                          List<Placemark>
                                                              place =
                                                              await placemarkFromCoordinates(
                                                                  result
                                                                      .geometry!
                                                                      .location
                                                                      .lat,
                                                                  result
                                                                      .geometry!
                                                                      .location
                                                                      .lng);

                                                          dropCity = place
                                                              .first.locality;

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
                                          color: AppColors.pickup,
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
                          // Positioned(
                          //   bottom: 0,
                          //   left: 0,
                          //   right: 0,
                          //   child: Container(
                          //     color: Colors.white,
                          //     padding: const EdgeInsets.symmetric(
                          //         vertical: 10, horizontal: 10),
                          //     child: Column(
                          //       children: [
                          //         Wrap(
                          //           alignment: WrapAlignment.spaceBetween,
                          //           spacing: 20,
                          //           runSpacing: 20,
                          //           children:
                          //               List.generate(cabList.length, (index) {
                          //             final option = cabList[index];
                          //             final isSelected = selectedIndex == index;
                          //             return GestureDetector(
                          //               onTap: () {
                          //                 print("=== CAB CLICKED ===");
                          //                 print("Index: $index");
                          //                 print("Cab ID: ${cabList[index].id}");
                          //                 print(
                          //                     "Cab Type: ${cabList[index].type}");
                          //                 print("Pick City: $pickCity");
                          //                 print("Drop City: $dropCity");
                          //
                          //                 if ((cabList[index].id.toString() ==
                          //                             '3' ||
                          //                         cabList[index]
                          //                                 .id
                          //                                 .toString() ==
                          //                             '4') &&
                          //                     pickCity == dropCity) {
                          //                   Fluttertoast.showToast(
                          //                       msg:
                          //                           "In ${option.type} Pickup and Drop City can't be same");
                          //                 } else {
                          //                   setState(() {
                          //                     selectedIndex = index;
                          //                     cabId =
                          //                         cabList[index].id.toString();
                          //                     print(
                          //                         "Selected Index: $selectedIndex");
                          //                     print(
                          //                         "Message: ${_getCabTypeMessage(selectedIndex)}");
                          //                   });
                          //                 }
                          //               },
                          //               child: Column(
                          //                 children: [
                          //                   CircleAvatar(
                          //                     radius: 25,
                          //                     backgroundColor: isSelected
                          //                         ? Colors.green
                          //                         : Colors.grey[300],
                          //                     child: ClipOval(
                          //                       child: Image.network(
                          //                         "${option.image}",
                          //                         width: 50,
                          //                         height: 50,
                          //                         fit: BoxFit.cover,
                          //                       ),
                          //                     ),
                          //                   ),
                          //                   const SizedBox(height: 5),
                          //                   SizedBox(
                          //                     width: 60,
                          //                     child: Text(
                          //                       option.type.toString(),
                          //                       textAlign: TextAlign.center,
                          //                       style: TextStyle(
                          //                         fontSize: 10,
                          //                         color: isSelected
                          //                             ? Colors.green
                          //                             : Colors.black,
                          //                         fontWeight: isSelected
                          //                             ? FontWeight.bold
                          //                             : FontWeight.normal,
                          //                       ),
                          //                     ),
                          //                   ),
                          //                 ],
                          //               ),
                          //             );
                          //           }),
                          //         ),
                          //         const SizedBox(
                          //           height: 10,
                          //         ),
                          //         Container(
                          //           padding: const EdgeInsets.symmetric(
                          //               horizontal: 15, vertical: 10),
                          //           margin: const EdgeInsets.only(bottom: 10),
                          //           decoration: BoxDecoration(
                          //             color: AppColors.primary.withOpacity(0.5),
                          //             borderRadius: BorderRadius.circular(8),
                          //             border: Border.all(
                          //                 color: Colors.orange.shade50),
                          //           ),
                          //           child: Row(
                          //             children: [
                          //               Icon(Icons.info_outline,
                          //                   color: Colors.black, size: 20),
                          //               const SizedBox(width: 8),
                          //               Expanded(
                          //                 child: Text(
                          //                   cabList.isNotEmpty
                          //                       ? _getCabTypeMessage(
                          //                           selectedIndex)
                          //                       : 'Loading cab types...',
                          //                   style: const TextStyle(
                          //                     fontSize: 12,
                          //                     color: Colors.black,
                          //                     fontWeight: FontWeight.w500,
                          //                   ),
                          //                 ),
                          //               ),
                          //             ],
                          //           ),
                          //         ),
                          //         InkWell(
                          //           onTap: () async {
                          //             if (cabId == null || cabId!.isEmpty) {
                          //               Fluttertoast.showToast(
                          //                 msg: "Please select a cab option",
                          //                 backgroundColor: Colors.black87,
                          //                 textColor: Colors.white,
                          //               );
                          //               return;
                          //             }
                          //             if (dropLocation == null ||
                          //                 dropLocation!.isEmpty) {
                          //               Fluttertoast.showToast(
                          //                 msg: "Please enter drop location",
                          //                 backgroundColor: Colors.black87,
                          //                 textColor: Colors.white,
                          //               );
                          //               return;
                          //             }
                          //             if (pickupLat != null &&
                          //                 pickupLong != null &&
                          //                 dropLat != null &&
                          //                 dropLong != null) {
                          //               try {
                          //                 distance = await calculateDistance(
                          //                   double.parse(pickupLat!),
                          //                   double.parse(pickupLong!),
                          //                   double.parse(dropLat!),
                          //                   double.parse(dropLong!),
                          //                 );
                          //                 if (cabId == '4') {
                          //                   double originalDistance =
                          //                       double.parse(distance!);
                          //                   double doubledDistance =
                          //                       originalDistance * 2;
                          //                   distance = doubledDistance
                          //                       .toStringAsFixed(2);
                          //                   print(
                          //                       "🔄 Outstation Round Trip - Distance Doubled: $distance km");
                          //                 }
                          //
                          //                 print("Final Distance: $distance km");
                          //               } catch (e) {
                          //                 print(
                          //                     "Error calculating distance: $e");
                          //                 distance = "0";
                          //               }
                          //             }
                          //             Navigator.push(
                          //               context,
                          //               MaterialPageRoute(
                          //                 builder: (context) => SelectVehicle(
                          //                   cabId: cabId.toString(),
                          //                   dropAddress: dropLocation!,
                          //                   pickAddress: currentAddres ?? '',
                          //                   dropLat: dropLat?.toString() ?? '',
                          //                   dropLng: dropLong?.toString() ?? '',
                          //                   pickupLat: pickupLat,
                          //                   pickupLong: pickupLong,
                          //                   pickCity: pickCity,
                          //                   dropCity: dropCity,
                          //                   distance: distance ?? '0',
                          //                   cityId: id,
                          //                 ),
                          //               ),
                          //             );
                          //           },
                          //           child: Container(
                          //             width: 320,
                          //             height: 50,
                          //             decoration: BoxDecoration(
                          //               borderRadius: BorderRadius.circular(14),
                          //               color: AppColors.primary,
                          //             ),
                          //             child: const Center(
                          //               child: Text(
                          //                 'Continue',
                          //                 style: TextStyle(
                          //                   color: Colors.white,
                          //                   fontWeight: FontWeight.bold,
                          //                 ),
                          //               ),
                          //             ),
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // )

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
                                          if (cabId == null || cabId!.isEmpty) {
                                            Fluttertoast.showToast(
                                              msg: "Please select a cab option",
                                              backgroundColor: Colors.black87,
                                              textColor: Colors.white,
                                            );
                                            return;
                                          }
                                          if (dropLocation == null ||
                                              dropLocation!.isEmpty) {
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
                                                  "For In-City trips, pickup and drop must be in same city Please change location",
                                              backgroundColor: Colors.orange,
                                              textColor: Colors.white,
                                              toastLength: Toast.LENGTH_LONG,
                                            );
                                            return;
                                          }

                                          // Validation 4: Outstation trips - Different city honi chahiye
                                          if ((cabId == '3' || cabId == '4') &&
                                              pickCity == dropCity) {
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
                                            try {
                                              distance =
                                                  await calculateDistance(
                                                double.parse(pickupLat!),
                                                double.parse(pickupLong!),
                                                double.parse(dropLat!),
                                                double.parse(dropLong!),
                                              );

                                              print(
                                                  "Final Distance: $distance km");
                                            } catch (e) {
                                              print(
                                                  "Error calculating distance: $e");
                                              distance = "0";
                                            }
                                          }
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
                                          child: const Center(
                                            child: Text(
                                              'Continue',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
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

                          // Positioned(
                          //   bottom: 0,
                          //   left: 0,
                          //   right: 0,
                          //   child: Container(
                          //     constraints: BoxConstraints(
                          //       maxHeight: MediaQuery.of(context).size.height *
                          //           0.5, // Max 50% height
                          //     ),
                          //     decoration: BoxDecoration(
                          //       color: Colors.white,
                          //       borderRadius: const BorderRadius.only(
                          //         topLeft: Radius.circular(20),
                          //         topRight: Radius.circular(20),
                          //       ),
                          //       boxShadow: [
                          //         BoxShadow(
                          //           color: Colors.black.withOpacity(0.1),
                          //           blurRadius: 10,
                          //           offset: const Offset(0, -3),
                          //         ),
                          //       ],
                          //     ),
                          //     child: SingleChildScrollView(
                          //       padding: const EdgeInsets.symmetric(
                          //           vertical: 5, horizontal: 5),
                          //       child: Column(
                          //         children: [
                          //           // Title
                          //           const Text(
                          //             'Choose trip type',
                          //             style: TextStyle(
                          //               fontSize: 18,
                          //               fontWeight: FontWeight.bold,
                          //               color: Colors.black87,
                          //             ),
                          //           ),
                          //           const SizedBox(height: 10),
                          //
                          //           // In The City Section
                          //           Column(
                          //             crossAxisAlignment:
                          //                 CrossAxisAlignment.start,
                          //             children: [
                          //               const Padding(
                          //                 padding: EdgeInsets.only(
                          //                     left: 4, bottom: 8),
                          //                 child: Text(
                          //                   'In The City',
                          //                   style: TextStyle(
                          //                     fontSize: 14,
                          //                     fontWeight: FontWeight.w600,
                          //                     color: Colors.black87,
                          //                   ),
                          //                 ),
                          //               ),
                          //               Row(
                          //                 children: [
                          //                   Expanded(
                          //                     child: _buildTripTypeButton(
                          //                       title: cabList.isNotEmpty &&
                          //                               cabList.length > 0
                          //                           ? cabList[0].type.toString()
                          //                           : 'One Way trip',
                          //                       image: cabList.isNotEmpty &&
                          //                               cabList.length > 0
                          //                           ? cabList[0]
                          //                               .image
                          //                               .toString()
                          //                           : null,
                          //                       isSelected: selectedIndex == 0,
                          //                       onTap: () {
                          //                         if (cabList.isNotEmpty) {
                          //                           _handleCabSelection(0);
                          //                         }
                          //                       },
                          //                     ),
                          //                   ),
                          //                   const SizedBox(width: 12),
                          //                   Expanded(
                          //                     child: _buildTripTypeButton(
                          //                       title: cabList.isNotEmpty &&
                          //                               cabList.length > 1
                          //                           ? cabList[1].type.toString()
                          //                           : 'Round Trip',
                          //                       image: cabList.isNotEmpty &&
                          //                               cabList.length > 1
                          //                           ? cabList[1]
                          //                               .image
                          //                               .toString()
                          //                           : null,
                          //                       isSelected: selectedIndex == 1,
                          //                       onTap: () {
                          //                         if (cabList.length > 1) {
                          //                           _handleCabSelection(1);
                          //                         }
                          //                       },
                          //                     ),
                          //                   ),
                          //                 ],
                          //               ),
                          //             ],
                          //           ),
                          //
                          //           const SizedBox(height: 10),
                          //
                          //           // Outstation Section
                          //           Column(
                          //             crossAxisAlignment:
                          //                 CrossAxisAlignment.start,
                          //             children: [
                          //               const Padding(
                          //                 padding: EdgeInsets.only(
                          //                     left: 4, bottom: 8),
                          //                 child: Text(
                          //                   'Outstation',
                          //                   style: TextStyle(
                          //                     fontSize: 14,
                          //                     fontWeight: FontWeight.w600,
                          //                     color: Colors.black87,
                          //                   ),
                          //                 ),
                          //               ),
                          //               Row(
                          //                 children: [
                          //                   Expanded(
                          //                     child: _buildTripTypeButton(
                          //                       title: cabList.isNotEmpty &&
                          //                               cabList.length > 2
                          //                           ? cabList[2].type.toString()
                          //                           : 'One Way trip',
                          //                       image: cabList.isNotEmpty &&
                          //                               cabList.length > 2
                          //                           ? cabList[2]
                          //                               .image
                          //                               .toString()
                          //                           : null,
                          //                       isSelected: selectedIndex == 2,
                          //                       onTap: () {
                          //                         if (cabList.length > 2) {
                          //                           _handleCabSelection(2);
                          //                         }
                          //                       },
                          //                     ),
                          //                   ),
                          //                   const SizedBox(width: 10),
                          //                   Expanded(
                          //                     child: _buildTripTypeButton(
                          //                       title: cabList.isNotEmpty &&
                          //                               cabList.length > 3
                          //                           ? cabList[3].type.toString()
                          //                           : 'Round Trip',
                          //                       image: cabList.isNotEmpty &&
                          //                               cabList.length > 3
                          //                           ? cabList[3]
                          //                               .image
                          //                               .toString()
                          //                           : null,
                          //                       isSelected: selectedIndex == 3,
                          //                       onTap: () {
                          //                         if (cabList.length > 3) {
                          //                           _handleCabSelection(3);
                          //                         }
                          //                       },
                          //                     ),
                          //                   ),
                          //                 ],
                          //               ),
                          //             ],
                          //           ),
                          //
                          //           const SizedBox(height: 10),
                          //
                          //           // Info Container (smaller)
                          //           if (cabList.isNotEmpty &&
                          //               selectedIndex >= 0)
                          //             Container(
                          //               padding: const EdgeInsets.symmetric(
                          //                   horizontal: 12, vertical: 8),
                          //               margin:
                          //                   const EdgeInsets.only(bottom: 12),
                          //               decoration: BoxDecoration(
                          //                 color: AppColors.primary
                          //                     .withOpacity(0.1),
                          //                 borderRadius:
                          //                     BorderRadius.circular(8),
                          //                 border: Border.all(
                          //                     color: AppColors.primary
                          //                         .withOpacity(0.3)),
                          //               ),
                          //               child: Row(
                          //                 children: [
                          //                   Icon(Icons.info_outline,
                          //                       color: Colors.black87,
                          //                       size: 18),
                          //                   const SizedBox(width: 6),
                          //                   Expanded(
                          //                     child: Text(
                          //                       _getCabTypeMessage(
                          //                           selectedIndex),
                          //                       style: const TextStyle(
                          //                         fontSize: 11,
                          //                         color: Colors.black87,
                          //                         fontWeight: FontWeight.w500,
                          //                       ),
                          //                     ),
                          //                   ),
                          //                 ],
                          //               ),
                          //             ),
                          //
                          //           // Continue Button
                          //           InkWell(
                          //             onTap: () async {
                          //               if (cabId == null || cabId!.isEmpty) {
                          //                 Fluttertoast.showToast(
                          //                   msg: "Please select a cab option",
                          //                   backgroundColor: Colors.black87,
                          //                   textColor: Colors.white,
                          //                 );
                          //                 return;
                          //               }
                          //               if (dropLocation == null ||
                          //                   dropLocation!.isEmpty) {
                          //                 Fluttertoast.showToast(
                          //                   msg: "Please enter drop location",
                          //                   backgroundColor: Colors.black87,
                          //                   textColor: Colors.white,
                          //                 );
                          //                 return;
                          //               }
                          //               if (pickupLat != null &&
                          //                   pickupLong != null &&
                          //                   dropLat != null &&
                          //                   dropLong != null) {
                          //                 try {
                          //                   distance = await calculateDistance(
                          //                     double.parse(pickupLat!),
                          //                     double.parse(pickupLong!),
                          //                     double.parse(dropLat!),
                          //                     double.parse(dropLong!),
                          //                   );
                          //                   if (cabId == '4') {
                          //                     double originalDistance =
                          //                         double.parse(distance!);
                          //                     double doubledDistance =
                          //                         originalDistance * 2;
                          //                     distance = doubledDistance
                          //                         .toStringAsFixed(2);
                          //                   }
                          //                 } catch (e) {
                          //                   distance = "0";
                          //                 }
                          //               }
                          //               Navigator.push(
                          //                 context,
                          //                 MaterialPageRoute(
                          //                   builder: (context) => SelectVehicle(
                          //                     cabId: cabId.toString(),
                          //                     dropAddress: dropLocation!,
                          //                     pickAddress: currentAddres ?? '',
                          //                     dropLat:
                          //                         dropLat?.toString() ?? '',
                          //                     dropLng:
                          //                         dropLong?.toString() ?? '',
                          //                     pickupLat: pickupLat,
                          //                     pickupLong: pickupLong,
                          //                     pickCity: pickCity,
                          //                     dropCity: dropCity,
                          //                     distance: distance ?? '0',
                          //                     cityId: id,
                          //                   ),
                          //                 ),
                          //               );
                          //             },
                          //             child: Container(
                          //               width: double.infinity,
                          //               height: 48,
                          //               decoration: BoxDecoration(
                          //                 borderRadius:
                          //                     BorderRadius.circular(25),
                          //                 color: AppColors.primary,
                          //               ),
                          //               child: const Center(
                          //                 child: Text(
                          //                   'Continue',
                          //                   style: TextStyle(
                          //                     color: Colors.white,
                          //                     fontWeight: FontWeight.bold,
                          //                     fontSize: 16,
                          //                   ),
                          //                 ),
                          //               ),
                          //             ),
                          //           ),
                          //         ],
                          //       ),
                          //     ),
                          //   ),
                          // )
                        ],
                      ),
                    )))));
  }

  // Widget _buildTripTypeButton({
  //   required String title,
  //   String? image,
  //   required bool isSelected,
  //   required VoidCallback onTap,
  // }) {
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Container(
  //       height: 60, // Reduced height
  //       decoration: BoxDecoration(
  //         color: isSelected ? AppColors.primary : Colors.white,
  //         borderRadius: BorderRadius.circular(8),
  //         border: Border.all(
  //           color: isSelected ? AppColors.primary : Colors.grey.shade300,
  //           width: 1.5,
  //         ),
  //       ),
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           if (image != null)
  //             ClipOval(
  //               child: Image.network(
  //                 image,
  //                 width: 30,
  //                 height: 30,
  //                 fit: BoxFit.cover,
  //                 errorBuilder: (context, error, stackTrace) {
  //                   return Icon(
  //                     Icons.directions_car,
  //                     size: 30,
  //                     color: isSelected ? Colors.white : Colors.grey,
  //                   );
  //                 },
  //               ),
  //             ),
  //           const SizedBox(height: 4),
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 4),
  //             child: Text(
  //               title,
  //               textAlign: TextAlign.center,
  //               maxLines: 2,
  //               overflow: TextOverflow.ellipsis,
  //               style: TextStyle(
  //                 fontSize: 10,
  //                 fontWeight: isSelected ? FontWeight.bold : FontWeight.w800,
  //                 color: isSelected ? Colors.white : Colors.black87,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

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
              title,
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

  void _handleCabSelection(int index) {
    if (index >= cabList.length) return;

    print("=== CAB CLICKED ===");
    print("Index: $index");
    print("Cab ID: ${cabList[index].id}");
    print("Cab Type: ${cabList[index].type}");
    print("Pick City: $pickCity");
    print("Drop City: $dropCity");

    // Logic: Outstation trips (ID 3 or 4) can't have same pickup and drop city
    if ((cabList[index].id.toString() == '3' ||
            cabList[index].id.toString() == '4') &&
        pickCity == dropCity) {
      Fluttertoast.showToast(
        msg: "In ${cabList[index].type} Pickup and Drop City can't be same",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } else {
      setState(() {
        selectedIndex = index;
        cabId = cabList[index].id.toString();
        print("Selected Cab ID: $cabId");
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
      print('Error parsing duration: $e');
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
        print(responseBody);

        Map<String, dynamic> jsonData = json.decode(responseBody);
        return SosModel.fromJson(jsonData);
      } else {
        print(response.reasonPhrase);
        return null;
      }
    } catch (e) {
      print('Error: $e');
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
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        Fluttertoast.showToast(
          msg: 'Could not launch $phoneNumber',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      print('Error launching dialer: $e');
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
                      Text(
                        'Emergency Numbers',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade900,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  // Police Number
                  if (sosModel.data!.policeNumber != null)
                    _buildEmergencyCard(
                      context,
                      'Police',
                      sosModel.data!.policeNumber!,
                      Icons.local_police,
                      Colors.blue,
                    ),

                  SizedBox(height: 15),

                  // Ambulance Number
                  if (sosModel.data!.ambulanceNumber != null)
                    _buildEmergencyCard(
                      context,
                      'Ambulance',
                      sosModel.data!.ambulanceNumber!,
                      Icons.local_hospital,
                      Colors.red,
                    ),

                  SizedBox(height: 15),

                  // Fire Number
                  if (sosModel.data!.fireNumber != null)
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
            title: Text('Error'),
            content:
                Text('Unable to fetch emergency numbers. Please try again.'),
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
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("userId");
    await prefs.clear();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _initializeDriverIcon().then((_) {
      getNearbyDrivers();
      _startDriverLocationUpdates();
    });
    getUserCurrentLocation();
    getuserdata();
    getTripType();
  }

  @override
  void dispose() {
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
    print("herer data ${param}");
    apiBaseHelper.postAPICall(getprofileurl, param).then(
      (getDta) {
        bool error = getDta['status'];
        String msg = getDta['message'];
        if (error == true) {
          setState(() {
            name = getDta['data']['username'] ?? mobile;
            email = getDta['data']['email'] ?? mobile;
            mobile = getDta['data']['mobile'] ?? mobile;
            imagepath = getDta['data']['image_path'] ?? "";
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
    );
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
    );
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

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["status"] == "OK" &&
            data["routes"] != null &&
            data["routes"].isNotEmpty) {
          // distance value is in meters
          int distanceInMeters =
              data["routes"][0]["legs"][0]["distance"]["value"];
          double distanceInKm = distanceInMeters / 1000;
          print("🗺️ Route distance: ${distanceInKm.toStringAsFixed(2)} km");
          return distanceInKm.toStringAsFixed(2);
        }
      }
    } catch (e) {
      print("Error fetching route distance: $e");
    }

    // Fallback to straight-line distance
    double distanceInMeters = Geolocator.distanceBetween(
      startLat,
      startLng,
      endLat,
      endLng,
    );
    double distanceInKm = distanceInMeters / 1000;
    print(
        "📍 Fallback straight-line distance: ${distanceInKm.toStringAsFixed(2)} km");
    return distanceInKm.toStringAsFixed(2);
  }

  Position? currentLocation;
  String? currentAddres;
  String? lat;
  String? long;

  Future<void> getUserCurrentLocation() async {
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      print("checking permission here $permission");
      if (permission == LocationPermission.deniedForever) {
        return Future.error('Location Not Available');
      }
    }
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    lat = position.latitude.toString();
    long = position.longitude.toString();

    pickupLat = position.latitude.toString();
    pickupLong = position.longitude.toString();

    List<Placemark> placemark = await placemarkFromCoordinates(
      double.parse(lat!),
      double.parse(long!),
    );
    // localeIdentifier: "en"),
    if (mounted) {
      setState(() {
        currentAddres =
            "${placemark[0].street}, ${placemark[0].subLocality}, ${placemark[0].locality}";
        pickCity = placemark[0].locality;

        lat = position.latitude.toString();
        long = position.longitude.toString();
        destination = LatLng(double.parse(lat ?? ""), double.parse(long ?? ""));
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

    print("Selected Cab Type: $cabType, Cab ID: $cabId");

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
