import 'apiConstants.dart';

final Uri registrationurl = Uri.parse('${baseUrl}registration');
final Uri loginurl = Uri.parse('${baseUrl}login');
final Uri mobileCheck = Uri.parse('${baseUrl}check_mobile');
final Uri verifieurl = Uri.parse('${baseUrl}otp_varify');
final Uri verifySignupOtpUrl = Uri.parse('${baseUrl}verify_signup_otp');
final Uri forgotSendOtpUrl = Uri.parse('${baseUrl}forgot_password_send_otp');
final Uri forgotVerifyOtpUrl =
    Uri.parse('${baseUrl}forgot_password_verify_otp');
final Uri logoutUrl = Uri.parse('${baseUrl}logout_customer');
final Uri createpasswordurl = Uri.parse('${baseUrl}apiForgotPassword');
final Uri getvehicletypeurl = Uri.parse('${baseUrl}apiGetVehicleList');
final Uri bookindurl = Uri.parse('${baseUrl}apiAddBookingVehicle');
final Uri createBookingOrderUrl =
    Uri.parse('${baseUrl}create_booking_order');
final Uri paymneturl = Uri.parse('${baseUrl}getTransaction');
final Uri getprivecyurl = Uri.parse('${baseUrl}apiprivacy_policy');
final Uri gettermcondionurl = Uri.parse('${baseUrl}apiterms_and_conditions');
final Uri getprofileurl = Uri.parse('${baseUrl}get_profile');
final Uri getCabTypeurl = Uri.parse('${baseUrl}trip_type');
final Uri getVehicleurl = Uri.parse('${baseUrl}get_vehicle');
final Uri getChargeurl = Uri.parse('${baseUrl}get_charges');
final Uri getPromo = Uri.parse('${baseUrl2}get_promo_code');
final Uri applyPromoCode = Uri.parse('${baseUrl2}apply_promo_code');
final Uri cancelReason = Uri.parse('${baseUrl2}cancel_ride_reason');
final Uri deleteAccounturl = Uri.parse('${baseUrl}delete_user');
final Uri getCusmerSupporturl = Uri.parse('${baseUrl}apiCustomerSupport');
final Uri getget_faqsurl = Uri.parse('${baseUrl}apifaqs');
final Uri getbookingurl = Uri.parse('${baseUrl}apiUserGetAllBooking');
final Uri cancelBooking = Uri.parse('${baseUrl2}cancel_booking');
final Uri addReview = Uri.parse('${baseUrl2}AddReviews');
final Uri userUpdateurl = Uri.parse('${baseUrl}update_userprofile');
final Uri getDriverUrl = Uri.parse('${baseUrl}apiUserGetacceptBooking');
final Uri changepasswordInHomeurl = Uri.parse('${baseUrl}changePassword');
final Uri getTranjectionHistory =
    Uri.parse('${baseUrl1}Payment/user_get_widrwwal');
final Uri getpaymentCharges = Uri.parse('${baseUrl}get_settings');
final Uri GetWallecturl = Uri.parse('${baseUrl}transaction_list');
const String getWalletBaseUrl = '${baseUrl1}Users/getWallet/';
