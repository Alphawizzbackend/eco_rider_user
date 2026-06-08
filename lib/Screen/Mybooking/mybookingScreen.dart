import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/image_helper.dart';
import '../../Helper/responsive.dart';
import '../../Widget/responsive_layout.dart';
import '../../Helper/loadingwidget.dart';
import '../../Model/allBookingModel.dart';
import '../auth/custumScreen.dart';
import '../homepage/homePage.dart';
import 'BookinDetails.dart';

class MyblookingScr extends StatefulWidget {
  const MyblookingScr({Key? key}) : super(key: key);

  @override
  State<MyblookingScr> createState() => _MyblookingScrState();
}

class _MyblookingScrState extends State<MyblookingScr>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  double rating = 4.0;
  TextEditingController desCon = TextEditingController();
  TabController? _tabController;
  bool isLoading = false;
  List<BookingDataModel> upcomingBookingList = [];
  List<BookingDataModel> pastBookingList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addObserver(this);
    notificationListen();
    getBooking();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh when user comes back to app (e.g. after driver accepts in driver app)
    if (state == AppLifecycleState.resumed && mounted) {
      getBooking();
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      DateTime date = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  Future<void> rateDriver(String? driverId, bookingId) async {
    setState(() {
      isLoading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');
    var param = {
      "driver_id": driverId,
      "comments": desCon.text == "" ? "No Comments" : desCon.text,
      "booking_id": bookingId,
      "rating": rating.toString(),
      "user_id": userId.toString(),
    };
    print('kkkhllllllllllllllllllll_____${param}______');
    apiBaseHelper.postAPICall(addReview, param).then(
      (getDta) {
        bool error = getDta['status'];
        String msg = getDta['message'];
        if (error == true) {
          setState(() {
            isLoading = false;
            Navigator.push(
                context, MaterialPageRoute(builder: (context) => HomeScr()));
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
      },
    );
  }

  Widget _buildBookingCard(BookingDataModel booking) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Card(
        elevation: 2,
        color: Colors.white,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.receipt_long, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Booking ID: ${booking.uneaqueId}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _getStatusColor(
                          booking.status, booking.acceptReject ?? '0',
                          cancelRide: booking.cancelRide),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getStatusText(
                          booking.status, booking.acceptReject ?? '0',
                          cancelRide: booking.cancelRide),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trip Type : ${booking.tripType}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Estimated Fare : ₹${booking.amount}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // OTP Display (only for non-complete bookings)
                      if (booking.status != "complete")
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: AppColors.primary, width: 1.5),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'OTP',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                '${booking.startOtp}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.blackTemp,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  // Pickup Location
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.location_on,
                            color: Colors.green, size: 16),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pickup',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${booking.pickupAddress}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Drop Location
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.location_on,
                            color: Colors.red, size: 16),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Drop',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${booking.dropAddress}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today,
                              size: 14, color: AppColors.onSurfaceMuted),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${_formatDate(booking.pickupDate)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.onSurface),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.access_time,
                              size: 14, color: AppColors.onSurfaceMuted),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${booking.pickupTime ?? ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.onSurface),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.timer,
                              size: 14, color: AppColors.onSurfaceMuted),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${booking.duration}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.onSurface),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Car Details and Payment
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: buildNetworkImage(
                          booking.carImage,
                          height: 50,
                          width: 70,
                          fit: BoxFit.contain,
                          borderRadius: BorderRadius.circular(8),
                          errorWidget: Container(
                            height: 50,
                            width: 70,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.directions_car,
                                color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${booking.carModel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                              ),
                            ),
                            Text(
                              '${booking.manualType}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.mapRoute.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.payment,
                                  size: 14, color: AppColors.mapRoute),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${booking.paymentMedia}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.mapRoute,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.whiteTemp,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingDetails(model: booking),
                    ),
                  );
                },
                label: const Text(
                  'View Details',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (booking.status == "complete" && booking.ratingGiven == false)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          title: const Text("Rate Your Driver"),
                          content: Container(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Divider(),
                                const SizedBox(height: 10),
                                RatingBar(
                                  initialRating: rating,
                                  direction: Axis.horizontal,
                                  allowHalfRating: true,
                                  itemCount: 5,
                                  itemSize: 36,
                                  ratingWidget: RatingWidget(
                                    full: const Icon(Icons.star,
                                        color: Colors.orange),
                                    half: const Icon(Icons.star_half_rounded,
                                        color: Colors.grey),
                                    empty: const Icon(Icons.star_border_rounded,
                                        color: Colors.black),
                                  ),
                                  onRatingUpdate: (rating1) {
                                    setState(() {
                                      rating = rating1;
                                    });
                                  },
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: desCon,
                                  decoration: InputDecoration(
                                    hintText: 'Write Comment',
                                    hintStyle: const TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w500),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                InkWell(
                                  onTap: () {
                                    rateDriver(
                                      booking.driverId.toString(),
                                      booking.uneaqueId.toString(),
                                    );
                                    Navigator.pop(context);
                                  },
                                  child: Container(
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(25.0)),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primary
                                              .withOpacity(0.5),
                                          offset: const Offset(1.1, 1.1),
                                          blurRadius: 10.0,
                                        ),
                                      ],
                                    ),
                                    child: const Center(
                                      child: Text(
                                        "Submit Rating",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  label: const Text(
                    'Rate Driver',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: !isLoading && _tabController != null
            ? Stack(
                children: [
                  customdwithoutBackScr(context, "My Booking"),
                  ResponsiveFillCard(
                    type: OverlayCardType.bookingManagement,
                    scrollable: false,
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        // Tab Bar with better styling
                        Container(
                          height: 45,
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TabBar(
                            controller: _tabController!,
                            indicator: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: AppColors.primary,
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelColor: Colors.white,
                            unselectedLabelColor: Colors.grey.shade700,
                            labelStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            unselectedLabelStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            dividerColor: Colors.transparent,
                            tabs: const [
                              Tab(text: 'Today Rides'),
                              Tab(text: 'Past Rides'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),
                        // Tab Bar View
                        Expanded(
                          child: RefreshIndicator(
                            color: AppColors.blackTemp,
                            onRefresh: () async {
                              getBooking();
                            },
                            child: TabBarView(
                              controller: _tabController!,
                              children: [
                                // Upcoming Bookings Tab
                                upcomingBookingList.isEmpty
                                    ? const Center(
                                        child: Text(
                                          'No Today Bookings',
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20),
                                        child: ListView.builder(
                                          itemCount: upcomingBookingList.length,
                                          itemBuilder: (context, index) {
                                            return _buildBookingCard(
                                                upcomingBookingList[index]);
                                          },
                                        ),
                                      ),
                                // Past Bookings Tab
                                pastBookingList.isEmpty
                                    ? const Center(
                                        child: Text(
                                          'No Past Bookings',
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20),
                                        child: ListView.builder(
                                          itemCount: pastBookingList.length,
                                          itemBuilder: (context, index) {
                                            return _buildBookingCard(
                                                pastBookingList[index]);
                                          },
                                        ),
                                      ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Container(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                child: Center(
                  child: LoadingWidget2(context),
                ),
              ),
      ),
    );
  }

  Color _getStatusColor(String? status, String acceptReject,
      {String? cancelRide}) {
    final s = (status ?? '').toLowerCase().trim();
    if (s == 'processing') {
      if (acceptReject == '1') return Colors.blue; // driver accepted
      if (acceptReject == '6') return Colors.teal; // ride started
      if (acceptReject == '2') return Colors.deepOrange; // driver rejected
      return Colors.orange; // pending
    }
    if (s == 'accepted') return Colors.teal; // ride started
    if (s == 'complete') return Colors.green; // completed
    if (s == 'cancelled') {
      if (cancelRide == '1' || acceptReject == '2')
        return Colors.deepOrange; // rejected by driver
      return Colors.red; // cancelled by user
    }
    return Colors.grey;
  }

  String _getStatusText(String? status, String acceptReject,
      {String? cancelRide}) {
    final s = (status ?? '').toLowerCase().trim();
    if (s == 'processing') {
      if (acceptReject == '1') return 'Accepted';
      if (acceptReject == '6') return 'Started';
      if (acceptReject == '2') return 'Rejected';
      return 'Processing';
    }
    if (s == 'accepted') return 'Started';
    if (s == 'complete') return 'Completed';
    if (s == 'cancelled') {
      if (cancelRide == '1' || acceptReject == '2') return 'Rejected';
      return 'Cancelled';
    }
    return 'Processing';
  }

  Future<void> getBooking() async {
    setState(() {
      isLoading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');

    var param = {
      'user_id': userId.toString(),
    };
    print('Upcomingbooking___________${param}______');

    apiBaseHelper.postAPICall(getbookingurl, param).then(
      (getDta) {
        bool error = getDta['status'];
        String msg = getDta['message'];
        if (error == true) {
          setState(() {
            BookingModel bookingModel = BookingModel.fromJson(getDta);
            upcomingBookingList = bookingModel.data?.upcomingbooking ?? [];
            pastBookingList = bookingModel.data?.pastbooking ?? [];
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
      },
    );
  }

  notificationListen() async {
    FirebaseMessaging.onMessage.listen(
      (event) {
        print('____________________dsdsadsd');
        getBooking();
      },
    );
  }
}
