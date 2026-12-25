import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:wrattel/core/models/app_version_response.dart';
import 'package:wrattel/features/auth/data/models/change_password_request.dart';
import 'package:wrattel/features/auth/data/models/change_password_response.dart';
import 'package:wrattel/features/auth/data/models/verify_otp_request.dart';
import 'package:wrattel/features/auth/data/models/verify_otp_response.dart';
import '../../features/auth/data/models/complete_register_response.dart';
import '../../features/auth/data/models/resume_registration_request.dart';
import '../../features/auth/data/models/resume_registration_response.dart';
import '../../features/auth/data/models/countries_response.dart';
import '../../features/auth/data/models/forgot_password_request.dart';
import '../../features/auth/data/models/forgot_password_response.dart';
import '../../features/auth/data/models/login_request.dart';
import '../../features/auth/data/models/login_response.dart';
import '../../features/auth/data/models/reset_password_request.dart';
import '../../features/auth/data/models/reset_password_response.dart';
import '../../features/auth/data/models/send_otp_request.dart';
import '../../features/auth/data/models/send_otp_response.dart';
import '../../features/home/data/models/available_sessions_response.dart';
import '../../features/home/data/models/join_session_response.dart';
import '../../features/home/data/models/leave_session_response.dart';
import '../../features/quran_recitation/data/models/session_history_response.dart';
import '../../features/home/data/models/ads_response.dart';
import '../../features/home/data/models/tracks_response.dart';
import '../../features/teacher/data/models/teachers_response.dart';
import '../../features/teacher/data/models/teacher_profile_response.dart';
import '../../features/teacher/data/models/favorites_response.dart';
import '../../features/packages/data/models/package_plan.dart';
import '../../features/booking/data/models/booking_response.dart';
import '../../features/booking/data/models/teacher_availability_response.dart';
import '../../features/booking/data/models/book_slot_response.dart';
import '../../features/booking/data/models/join_call_response.dart';
import '../../features/teacher/data/models/start_call_response.dart';
import '../../features/teacher/data/models/end_call_response.dart';
import 'package:wrattel/features/profile/data/models/profile_response.dart';
import 'package:wrattel/features/profile/data/models/profile_update_response.dart';
import 'package:wrattel/features/mybalance/data/models/wallet_response.dart';
import 'package:wrattel/features/mybalance/data/models/transactions_response.dart';
import '../../features/packages/data/models/coupon_response.dart';
import '../../features/packages/data/models/buy_package_response.dart';
import '../../features/packages/data/models/buy_package_request.dart';
import '../../features/gifting/data/models/buy_gift_request.dart';
import '../../features/gifting/data/models/buy_gift_response.dart';
import '../../features/teacher/data/models/rate_teacher_request.dart';
import '../../features/teacher/data/models/rate_teacher_response.dart';
import '../../features/layout/data/models/contact_settings_response.dart';
import '../../features/my_sessions/data/models/sessions_log_response.dart';
import '../../features/notifications/data/models/device_token_request.dart';
import '../../features/notifications/data/models/notifications_response.dart';
import '../../features/Followers/data/models/add_follower_response.dart';
import '../../features/Followers/data/models/followers_response.dart';
import '../../features/reports/data/models/call_report_response.dart';
import 'api_constants.dart';

part 'api_services.g.dart';

@RestApi(baseUrl: ApiConstant.apiBaseUrl)
abstract class ApiServices {
  factory ApiServices(Dio dio, {String baseUrl}) = _ApiServices;

  // ── App Version ────────────────────────────────────────────────────────────

  /// Check minimum/latest app version (public endpoint, no auth header)
  @GET(ApiConstant.appVersion)
  Future<AppVersionResponse> checkAppVersion(
    @Query('app_type') String appType,
    @Query('platform') String platform,
    @Query('current_build') int currentBuild,
    @Query('current_version') String currentVersion,
  );

  // ── Packages ──────────────────────────────────────────────────────────────

  /// Get list of packages with pagination
  @GET(ApiConstant.packages)
  Future<PackagesResponse> getPackages(
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  // ── Sessions ──────────────────────────────────────────────────────────────
  
  /// Get available sessions
  @GET(ApiConstant.availableSessions)
  Future<AvailableSessionsResponse> getAvailableSessions();

  /// Join a session
  @POST(ApiConstant.joinSession)
  Future<JoinSessionResponse> joinSession(@Path("id") int id);

  /// Leave a session
  @POST(ApiConstant.leaveSession)
  Future<LeaveSessionResponse> leaveSession(@Path("id") int id);

  /// Get session history
  @GET(ApiConstant.sessionHistory)
  Future<SessionHistoryResponse> getSessionHistory(
    @Query('page') int page,
  );

  /// Get active ads
  @GET(ApiConstant.ads)
  Future<AdsResponse> getAds(
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  /// Get educational tracks
  @GET(ApiConstant.tracks)
  Future<TracksResponse> getTracks(
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  /// Get teachers with pagination and filters
  @GET(ApiConstant.teachers)
  Future<TeachersResponse> getTeachers(
    @Query('page') int page,
    @Query('per_page') int perPage,
    @Query('search') String? name,
    @Query('nationality') String? nationality,
    @Query('language') String? language,
    @Query('status') String? status,
    @Query('riwaya') String? riwaya,
    @Query('specialty_id') int? specialtyId,
    @Query('rating') double? rating,
  );
  
  /// Get teachers for a specific track with pagination and filters
  @GET(ApiConstant.trackTeachers)
  Future<TeachersResponse> getTrackTeachers(
    @Path("id") int trackId,
    @Query('page') int page,
    @Query('per_page') int perPage,
    @Query('search') String? name,
    @Query('nationality') String? nationality,
    @Query('language') String? language,
    @Query('status') String? status,
    @Query('riwaya') String? riwaya,
    @Query('rating') double? rating,
  );

  /// Get teacher profile by ID
  @GET(ApiConstant.teacherProfile)
  Future<TeacherProfileResponse> getTeacherProfile(
    @Path("id") int id,
  );

  // ── Auth ───────────────────────────────────────────────────────────────────

  /// Send OTP to email for registration verification
  @POST(ApiConstant.sendOtp)
  Future<SendOtpResponse> sendOtp(@Body() SendOtpRequest request);

  /// Login with email and password
  @POST(ApiConstant.login)
  Future<LoginResponse> login(@Body() LoginRequest request);

  /// Verify OTP code for registration
  @POST(ApiConstant.verifyOtp)
  Future<VerifyOtpResponse> verifyOtp(@Body() VerifyOtpRequest request);

  /// Resume registration with saved registration token
  @POST(ApiConstant.resumeRegistration)
  Future<ResumeRegistrationResponse> resumeRegistration(
    @Body() ResumeRegistrationRequest request,
  );

  /// Get list of countries with pagination
  @GET(ApiConstant.countries)
  Future<CountriesResponse> getCountries(
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  );

  /// Complete registration with multipart/form-data
  /// Complete registration
  @POST(ApiConstant.completeRegister)
  @MultiPart()
  Future<CompleteRegisterResponse> completeRegister(@Body() FormData formData);

  // ── Forgot Password ─────────────────────────────────────────────────────────

  /// Send OTP to email for password reset
  @POST(ApiConstant.forgotPassword)
  Future<ForgotPasswordResponse> forgotPassword(@Body() ForgotPasswordRequest request);

  /// Verify OTP code for password reset
  @POST(ApiConstant.checkForgotPasswordOtp)
  Future<VerifyOtpResponse> checkForgotPasswordOtp(@Body() VerifyOtpRequest request);

  /// Reset password with new credentials
  @POST(ApiConstant.resetPassword)
  Future<ResetPasswordResponse> resetPassword(@Body() ResetPasswordRequest request);

  /// Logout current user (invalidates token on server)
  @POST(ApiConstant.logout)
  Future<void> logout();

  /// Change current user password
  @POST(ApiConstant.changePassword)
  Future<ChangePasswordResponse> changePassword(@Body() ChangePasswordRequest request);

  /// Delete current user account
  @DELETE(ApiConstant.deleteAccount)
  Future<void> deleteAccount();

  // ── Favorites ─────────────────────────────────────────────────────────────

  /// Toggle favorite status for a teacher
  @POST(ApiConstant.toggleFavorite)
  @FormUrlEncoded()
  Future<FavoriteToggleResponse> toggleFavorite(
    @Field("teacher_id") int teacherId,
  );

  /// Get list of favorite teachers
  @GET(ApiConstant.getFavorites)
  Future<FavoritesResponse> getFavorites(
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  /// Get student's upcoming bookings
  @GET(ApiConstant.myUpcomingBookings)
  Future<BookingUpcomingResponse> getUpcomingBookings(
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  /// Get student's booking history
  @GET(ApiConstant.myBookingHistory)
  Future<BookingHistoryResponse> getBookingHistory(
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  /// Get teacher's available slots
  @GET(ApiConstant.teacherAvailableSlots)
  Future<TeacherAvailabilityResponse> getTeacherAvailableSlots(
    @Path("id") int id,
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  /// Book a slot
  @POST(ApiConstant.bookSlot)
  @FormUrlEncoded()
  Future<BookSlotResponse> bookSlot(
    @Field("slot_id") int slotId,
  );

  /// Join a scheduled call
  @POST(ApiConstant.joinScheduledCall)
  @FormUrlEncoded()
  Future<JoinCallResponse> joinScheduledCall(
    @Field("call_session_id") int callSessionId,
  );

  /// Leave a scheduled call
  @POST(ApiConstant.leaveScheduledCall)
  @FormUrlEncoded()
  Future<JoinCallResponse> leaveScheduledCall(
    @Field("call_session_id") int callSessionId,
  );

  /// Start a direct call to a teacher
  @POST(ApiConstant.startCall)
  @FormUrlEncoded()
  Future<StartCallResponse> startCall(
    @Field("teacher_id") int teacherId,
  );

  /// End a direct call
  @POST(ApiConstant.endCall)
  Future<EndCallResponse> endCall(
    @Path("id") int callId,
  );

  /// Get featured teachers
  @GET(ApiConstant.featuredTeachers)
  Future<TeachersResponse> getFeaturedTeachers();

  /// Get student profile
  @GET(ApiConstant.profile)
  Future<ProfileResponse> getProfile();

  /// Update student profile
  @POST(ApiConstant.updateProfile)
  @MultiPart()
  Future<ProfileUpdateResponse> updateProfile(@Body() FormData formData);

  /// Get wallet details
  @GET(ApiConstant.wallet)
  Future<WalletResponse> getWallet();

  /// Get transaction history
  @GET(ApiConstant.transactions)
  Future<TransactionsResponse> getTransactions();

  /// Apply a coupon to a package
  @POST(ApiConstant.applyCoupon)
  @FormUrlEncoded()
  Future<CouponResponse> applyCoupon(
    @Path("id") int packageId,
    @Field("coupon") String coupon,
  );

  /// Buy a package
  @POST(ApiConstant.buyPackage)
  Future<BuyPackageResponse> buyPackage(@Body() BuyPackageRequest request);

  /// Buy a gift package
  @POST(ApiConstant.buyGift)
  Future<BuyGiftResponse> buyGift(@Body() BuyGiftRequest request);

  /// Rate a teacher
  @POST(ApiConstant.rateTeacher)
  Future<RateTeacherResponse> rateTeacher(@Body() RateTeacherRequest request);

  /// Cancel a booking
  @POST(ApiConstant.cancelBooking)
  Future<BookSlotResponse> cancelBooking(
    @Query("slot_id") int slotId,
  );

  /// Get contact settings (email, phone)
  @GET(ApiConstant.contactSettings)
  Future<ContactSettingsResponse> getContactSettings();

  /// Get unified student sessions log
  @GET(ApiConstant.sessionsLog)
  Future<SessionsLogResponse> getSessionsLog(
    @Query('type') String type,
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  @POST(ApiConstant.registerDevice)
  Future<void> registerDevice(@Body() RegisterDeviceRequest request);

  @POST(ApiConstant.unregisterDevice)
  Future<void> unregisterDevice(@Body() UnregisterDeviceRequest request);

  @GET(ApiConstant.notifications)
  Future<NotificationsResponse> getNotifications(
    @Query('page') int page,
    @Query('per_page') int perPage,
    @Query('unread_only') int unreadOnly,
  );

  @POST(ApiConstant.markAsRead)
  Future<MarkAsReadResponse> markAsRead(@Path('id') String id);

  @POST(ApiConstant.markAllAsRead)
  Future<MarkAsReadResponse> markAllAsRead();

  // ── Followers ─────────────────────────────────────────────────────────────

  /// Get followers (dependents)
  @GET(ApiConstant.getFollowers)
  Future<FollowersResponse> getFollowers();

  /// Add a new follower (sub-account) for the authenticated student
  @POST(ApiConstant.addFollower)
  @MultiPart()
  Future<AddFollowerResponse> addFollower(@Body() FormData formData);

  /// Send OTP to confirm follower email
  @POST(ApiConstant.sendFollowerOtp)
  Future<SendOtpResponse> sendFollowerOtp(@Body() SendOtpRequest request);

  /// Check OTP for follower
  @POST(ApiConstant.checkFollowerOtp)
  Future<VerifyOtpResponse> checkFollowerOtp(@Body() VerifyOtpRequest request);

  /// Update follower (dependent) by ID
  @POST(ApiConstant.updateFollower)
  @MultiPart()
  Future<dynamic> updateFollower(
    @Path('id') int id,
    @Body() FormData formData,
  );

  /// Delete (unfollow) a dependent by ID
  @DELETE(ApiConstant.deleteFollower)
  Future<void> deleteFollower(@Path('id') int id);
  @POST(ApiConstant.deleteNotification)
  Future<DeleteNotificationResponse> deleteNotification(
    @Body() Map<String, dynamic> body,
  );

  @POST(ApiConstant.deleteAllNotifications)
  Future<DeleteNotificationResponse> deleteAllNotifications();

  /// Get call session report
  @GET(ApiConstant.callReport)
  Future<CallReportResponse> getCallReport(@Path('id') int callId);

  /// Get booking report
  @GET(ApiConstant.bookingReport)
  Future<CallReportResponse> getBookingReport(@Path('id') int bookingId);
}
