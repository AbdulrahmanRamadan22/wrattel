import 'package:wrattel/core/config/env_config.dart';

class ApiConstant {
  ApiConstant._();

  // ── Base ───────────────────────────────────────────────────────────────────
  static const String apiBaseUrl = EnvConfig.apiBaseUrl;
  static const String storageBaseUrl = 'https://wartil.com/storage/';
  static const String appVersion = 'v1/app-version';

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String sendOtp = 'student/register/send-otp';
  static const String verifyOtp = 'student/register/check-otp';
  static const String resumeRegistration = 'student/register/resume';
  static const String login = 'student/login';

  static const String forgotPassword = 'student/forgot-password/send-otp';
  static const String checkForgotPasswordOtp = 'student/forgot-password/check-otp';
  static const String resetPassword = 'student/forgot-password/reset';

  static const String completeRegister = 'student/register/complete';
  static const String countries = 'student/countries';
  static const String logout = 'student/logout';

  // ── Account ────────────────────────────────────────────────────────────────
  static const String changePassword = 'student/change-password';
  static const String deleteAccount  = 'account';

  static const String packages  = 'student/packages';
  static const String availableSessions  = 'student/sessions/available-sessions';
  static const String joinSession  = 'student/sessions/{id}/join';
  static const String leaveSession  = 'student/sessions/{id}/leave';
  static const String sessionHistory  = 'student/sessions/history';
  static const String ads = 'student/ads';
  static const String tracks = 'student/tracks';
  static const String teachers = 'student/teachers';
  static const String trackTeachers = 'student/tracks/{id}/teachers';
  static const String teacherProfile = 'student/teachers/{id}';
  static const String toggleFavorite = 'student/favorites/toggle';
  static const String getFavorites = 'student/favorites';
  static const String userPackages = 'student/user-packages';
  static const String myUpcomingBookings = 'student/my-bookings/upcoming';
  static const String myBookingHistory = 'student/my-bookings/history';
  static const String teacherAvailableSlots = 'student/{id}/available-slots';
  static const String bookSlot = 'student/book-slot';
  static const String joinScheduledCall = 'student/bookings/join';
  static const String leaveScheduledCall = 'student/bookings/leave';
  static const String startCall = 'student/call/start';
  static const String endCall = 'student/call/{id}/end';
   static const String featuredTeachers = 'student/featured';
  static const String profile = 'student/profile';
  static const String updateProfile = 'student/profile/update';
  static const String wallet = 'student/wallet';
  static const String transactions = '/student/wallet/transactions';
  static const String applyCoupon = 'student/package/{id}/coupon';
  static const String buyPackage = 'student/package/buy/xpay';
  static const String buyGift = 'gifts/buy';
  static const String rateTeacher = 'student/rate-teacher';
  static const String cancelBooking = 'student/cancel-booking';
  static const String contactSettings = 'student/contact-settings';
  static const String calls = 'student/calls';
  static const String registerDevice = 'v1/devices/register';
  static const String unregisterDevice = 'v1/devices/unregister';
  static const String notifications = 'v1/notifications';
  static const String markAsRead = 'v1/notifications/{id}/read';
  static const String markAllAsRead = 'v1/notifications/read-all';

  // ── Followers ──────────────────────────────────────────────────────────────
  static const String addFollower = 'student/dependents';
  static const String getFollowers = 'student/dependents';
  static const String updateFollower = 'student/dependents/{id}';
  static const String deleteFollower = 'student/dependents/{id}';
  static const String sendFollowerOtp = 'student/dependents/send-otp';
  static const String checkFollowerOtp = 'student/dependents/check-otp';
  static const String deleteNotification = 'notifications/delete';
  static const String deleteAllNotifications = 'notifications/delete-all';

  // ── Reports ───────────────────────────────────────────────────────────────
  static const String callReport = 'student/reports/call/{id}';
  static const String bookingReport = 'student/reports/booking/{id}';
}
