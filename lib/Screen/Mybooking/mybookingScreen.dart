import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/customeTost.dart';
import '../../Helper/extension.dart';
import '../../Helper/image_helper.dart';
import '../../Helper/rating_prompt.dart';
import '../../Helper/ride_state.dart';
import '../../Helper/responsive.dart';
import '../../Widget/rate_driver_dialog.dart';
import '../../Widget/responsive_layout.dart';
import '../../Helper/loadingwidget.dart';
import '../../Model/allBookingModel.dart';
import '../auth/custumScreen.dart';
import 'BookinDetails.dart';

class MyblookingScr extends StatefulWidget {
  const MyblookingScr({Key? key}) : super(key: key);

  @override
  State<MyblookingScr> createState() => _MyblookingScrState();
}

class _MyblookingScrState extends State<MyblookingScr>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver, SafeSetState {
  TabController? _tabController;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  bool isLoading = false;
  List<BookingDataModel> upcomingBookingList = [];
  List<BookingDataModel> pastBookingList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addObserver(this);
    notificationListen();
    RatingPrompt.saved.addListener(getBooking);
    getBooking();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    RatingPrompt.saved.removeListener(getBooking);
    _tabController?.dispose();
    _messageSubscription?.cancel();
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

  Future<void> _rateDriver(BookingDataModel booking) async {
    final saved = await showRateDriverDialog(
      context,
      bookingId: '${booking.uneaqueId}',
      driverId: '${booking.driverId}',
      driverName: booking.driverName,
      driverImage: booking.driverImage,
    );
    // Reload, so the booking no longer offers "Rate Driver".
    if (saved) getBooking();
  }

  RideState _ride(BookingDataModel booking) =>
      RideState(booking.status, booking.acceptReject,
          cancelRide: booking.cancelRide);

  bool _isClosed(BookingDataModel booking) => _ride(booking).isClosed;

  // Scrollable, so that pull to refresh also works on an empty list.
  Widget _emptyMessage(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: Responsive.height(context) * 0.25),
        Center(
          child: Text(
            message,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ],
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
                      'Booking ID: ${booking.uneaqueId ?? ''}',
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
                      color: _ride(booking).color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _ride(booking).text,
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
                              'Trip Type : ${(booking.tripType ?? '').trim().replaceAll(RegExp(r'\s+'), ' ')}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Estimated Fare : ₹${booking.amount ?? '0'}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // OTP Display (only for non-complete bookings)
                      if (!_isClosed(booking) &&
                          (booking.startOtp ?? '').isNotEmpty)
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
                              booking.pickupAddress ?? '',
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
                              booking.dropAddress ?? '',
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
                              booking.duration ?? '',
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
                              booking.carModel ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                              ),
                            ),
                            Text(
                              booking.manualType ?? '',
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
                                  booking.paymentMedia ?? '',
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
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingDetails(model: booking),
                    ),
                  );
                  // It may have been cancelled or rated there.
                  getBooking();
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
            if (_ride(booking).canRate && booking.ratingGiven == false)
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
                  onPressed: () => _rateDriver(booking),
                  icon: const Icon(Icons.star_rounded, color: Colors.white),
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
                  customdwithoutBackScr(context, "My Booking",
                      showBack: true),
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
                            labelPadding: EdgeInsets.zero,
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
                              Tab(text: 'Upcoming Rides'),
                              Tab(text: 'Past Rides'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),
                        // Tab Bar View
                        Expanded(
                          child: RefreshIndicator(
                            color: AppColors.blackTemp,
                            // The booking lists sit inside the TabBarView.
                            notificationPredicate: (notification) =>
                                notification.depth == 1,
                            onRefresh: () async {
                              getBooking();
                            },
                            child: TabBarView(
                              controller: _tabController!,
                              children: [
                                // Upcoming Bookings Tab
                                upcomingBookingList.isEmpty
                                    ? _emptyMessage('No Upcoming Bookings')
                                    : Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20),
                                        child: ListView.builder(
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          itemCount: upcomingBookingList.length,
                                          itemBuilder: (context, index) {
                                            return _buildBookingCard(
                                                upcomingBookingList[index]);
                                          },
                                        ),
                                      ),
                                // Past Bookings Tab
                                pastBookingList.isEmpty
                                    ? _emptyMessage('No Past Bookings')
                                    : Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20),
                                        child: ListView.builder(
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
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

  Future<void> getBooking() async {
    setState(() {
      isLoading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');

    var param = {
      'user_id': userId.toString(),
    };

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
    ).catchError((e) {
      customSnackbar(context, e.toString());
      setState(() {
        isLoading = false;
      });
    });
  }

  notificationListen() async {
    _messageSubscription = FirebaseMessaging.onMessage.listen(
      (event) {
        getBooking();
      },
    );
  }
}
