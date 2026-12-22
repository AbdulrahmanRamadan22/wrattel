import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/auth/data/models/change_password_request.dart';
import 'package:wrattel/features/auth/data/repos/auth_repo.dart';

import '../../../../core/cache/shared_pref.dart';
import '../../../../core/cache/shared_pref_keys.dart';
import '../../../../core/networking/api_error_model.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/services/fcm_service.dart';
import '../data/models/complete_register_request.dart';
import '../data/models/login_request.dart';
import '../data/models/reset_password_request.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _authRepo;

  AuthCubit(this._authRepo) : super(const AuthInitial());

  // ── Flow State ─────────────────────────────────────────────────────────────
  String? email;
  String? otp;

  void clearFlowData() {
    email = null;
    otp = null;
  }

  // ── Register ───────────────────────────────────────────────────────────────

  static const int otpResendCooldownSeconds = 60;

  int getRemainingOtpCooldownSeconds(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    final storedEmail =
        SharedPrefHelper.getData(key: SharedPrefKeys.otpCooldownEmail)
            ?.toString();
    final availableAtMillis = SharedPrefHelper.getData(
      key: SharedPrefKeys.otpResendAvailableAt,
    );

    if (storedEmail != normalizedEmail || availableAtMillis is! int) {
      return 0;
    }

    final diffMillis =
        availableAtMillis - DateTime.now().millisecondsSinceEpoch;
    if (diffMillis <= 0) return 0;
    return (diffMillis / 1000).ceil();
  }

  Future<void> _saveOtpCooldown(String email, int seconds) async {
    final safeSeconds = seconds > 0 ? seconds : otpResendCooldownSeconds;
    final availableAt = DateTime.now()
        .add(Duration(seconds: safeSeconds))
        .millisecondsSinceEpoch;
    await SharedPrefHelper.saveData(
      key: SharedPrefKeys.otpCooldownEmail,
      value: email.trim().toLowerCase(),
    );
    await SharedPrefHelper.saveData(
      key: SharedPrefKeys.otpResendAvailableAt,
      value: availableAt,
    );
  }

  Future<void> _clearOtpCooldown() async {
    await SharedPrefHelper.removeData(key: SharedPrefKeys.otpCooldownEmail);
    await SharedPrefHelper.removeData(key: SharedPrefKeys.otpResendAvailableAt);
  }

  Future<String> getSavedRegistrationEmail() =>
      _authRepo.getSavedRegistrationEmail();

  /// Step 1: Check saved registration token for resume, otherwise send OTP
  Future<void> startRegistrationWithEmail(String email) async {
    final normalizedEmail = email.trim();
    this.email = normalizedEmail;
    if (isClosed) return;

    final savedToken = await _authRepo.getSavedRegistrationToken();
    final savedEmail = await _authRepo.getSavedRegistrationEmail();

    if (savedToken.isNotEmpty &&
        (savedEmail.isEmpty ||
            savedEmail.toLowerCase() == normalizedEmail.toLowerCase())) {
      emit(const ResumeRegistrationLoading());
      final result = await _authRepo.resumeRegistration(
        email: normalizedEmail,
        registrationToken: savedToken,
      );
      if (isClosed) return;

      switch (result) {
        case Success():
          final res = result.data;
          if (res.status && (res.data?.canResume ?? false)) {
            emit(ResumeRegistrationSuccess(res));
            return;
          }
          await _authRepo.clearRegistrationToken();
          await sendOtp(normalizedEmail);
          return;
        case Failure():
          final err = result.error;
          final shouldFallbackToOtp = err.status == '400' ||
              err.status == '401' ||
              err.status == '403' ||
              err.status == '404' ||
              err.status == '422' ||
              err.status == 'false';
          if (shouldFallbackToOtp) {
            await _authRepo.clearRegistrationToken();
            await sendOtp(normalizedEmail);
            return;
          }
          emit(ResumeRegistrationFailure(err));
          return;
      }
    }

    await sendOtp(normalizedEmail);
  }

  /// Step 1 / Resend: Send OTP to email (respecting cooldown)
  Future<void> sendOtp(String email) async {
    final normalizedEmail = email.trim();
    this.email = normalizedEmail;
    if (isClosed) return;

    final remaining = getRemainingOtpCooldownSeconds(normalizedEmail);
    if (remaining > 0) {
      emit(SendOtpCooldownActive(remaining));
      return;
    }

    emit(const SendOtpLoading());
    final result = await _authRepo.sendOtp(normalizedEmail);
    if (isClosed) return;
    switch (result) {
      case Success():
        if (result.data.status) {
          await _saveOtpCooldown(normalizedEmail, otpResendCooldownSeconds);
          emit(SendOtpSuccess(result.data));
        } else {
          final remainingSec = result.data.remainingSeconds;
          if (remainingSec != null && remainingSec > 0) {
            await _saveOtpCooldown(normalizedEmail, remainingSec);
          }
          emit(
            SendOtpFailure(
              ApiErrorModel(
                status: remainingSec != null ? '429' : null,
                message: result.data.message,
              ),
              remainingSeconds: remainingSec,
            ),
          );
        }
      case Failure():
        if (result.error.status == '429') {
          await _saveOtpCooldown(normalizedEmail, otpResendCooldownSeconds);
        }
        emit(SendOtpFailure(result.error));
    }
  }

  /// Verify OTP code
  Future<void> verifyOtp({required String email, required String otp}) async {
    final normalizedEmail = email.trim();
    this.email = normalizedEmail;
    this.otp = otp;
    if (isClosed) return;
    emit(const VerifyOtpLoading());
    final result = await _authRepo.verifyOtp(email: normalizedEmail, otp: otp);
    if (isClosed) return;
    switch (result) {
      case Success():
        if (result.data.status) {
          emit(VerifyOtpSuccess(result.data));
        } else {
          emit(VerifyOtpFailure(ApiErrorModel(message: result.data.message)));
        }
      case Failure():
        emit(VerifyOtpFailure(result.error));
    }
  }

  /// Fetch all countries for dropdown
  Future<void> getCountries() async {
    if (isClosed) return;
    emit(const GetCountriesLoading());
    final result = await _authRepo.getCountries();
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(GetCountriesSuccess(result.data));
      case Failure():
        emit(GetCountriesFailure(result.error));
    }
  }

  /// Complete registration with full profile data
  Future<void> completeRegister(CompleteRegisterRequest request) async {
    if (isClosed) return;
    emit(const CompleteRegisterLoading());
    final result = await _authRepo.completeRegister(request);
    if (isClosed) return;
    switch (result) {
      case Success():
        await _authRepo.clearRegistrationToken();
        await _clearOtpCooldown();
        await _authRepo.saveUserSession(
          token: result.data.data.token,
          name: result.data.data.user.name,
          photo: result.data.data.profile.profilePhotoUrl ?? '',
          gender: result.data.data.profile.gender,
          userId: result.data.data.user.id,
        );
        unawaited(FcmService.instance.registerDeviceToken(force: true));
        clearFlowData();
        emit(CompleteRegisterSuccess(result.data));
      case Failure():
        emit(CompleteRegisterFailure(result.error));
    }
  }

  // ── Login ──────────────────────────────────────────────────────────────────

  /// Login with email and password
  Future<void> login(LoginRequest request) async {
    if (isClosed) return;
    emit(const LoginLoading());
    final result = await _authRepo.login(request);
    if (isClosed) return;
    switch (result) {
      case Success():
        await _authRepo.saveUserSession(
          token: result.data.data.token,
          name: result.data.data.user.name,
          photo: result.data.data.profile.profilePhotoUrl ?? '',
          gender: result.data.data.profile.gender,
          userId: result.data.data.user.id,
        );
        unawaited(FcmService.instance.registerDeviceToken(force: true));
        clearFlowData();
        emit(LoginSuccess(result.data));
      case Failure():
        emit(LoginFailure(result.error));
    }
  }

  // ── Forgot Password ────────────────────────────────────────────────────────

  /// Send OTP to email for password reset
  Future<void> forgotPassword(String email) async {
    this.email = email;
    if (isClosed) return;
    emit(const ForgotPasswordLoading());
    final result = await _authRepo.forgotPassword(email);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(ForgotPasswordSuccess(result.data));
      case Failure():
        emit(ForgotPasswordFailure(result.error));
    }
  }

  /// Verify OTP code for password reset
  Future<void> checkForgotPasswordOtp({
    required String email,
    required String otp,
  }) async {
    this.email = email;
    this.otp = otp;
    if (isClosed) return;
    emit(const CheckForgotPasswordOtpLoading());
    final result = await _authRepo.checkForgotPasswordOtp(
      email: email,
      otp: otp,
    );
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(CheckForgotPasswordOtpSuccess(result.data));
      case Failure():
        emit(CheckForgotPasswordOtpFailure(result.error));
    }
  }

  /// Reset password with new credentials
  Future<void> resetPassword(ResetPasswordRequest request) async {
    if (isClosed) return;
    emit(const ResetPasswordLoading());
    final result = await _authRepo.resetPassword(request);
    if (isClosed) return;
    switch (result) {
      case Success():
        clearFlowData();
        emit(ResetPasswordSuccess(result.data));
      case Failure():
        emit(ResetPasswordFailure(result.error));
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  /// Logout and clear local session
  Future<void> logout() async {
    if (isClosed) return;
    emit(const LogoutLoading());
    final result = await _authRepo.logout();
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(const LogoutSuccess());
      case Failure():
        emit(LogoutFailure(result.error));
    }
  }

  /// Change current user password
  Future<void> changePassword(ChangePasswordRequest request) async {
    if (isClosed) return;
    emit(const ChangePasswordLoading());
    final result = await _authRepo.changePassword(request);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(ChangePasswordSuccess(result.data.message));
      case Failure():
        emit(ChangePasswordFailure(result.error));
    }
  }

  /// Delete current user account
  Future<void> deleteAccount() async {
    if (isClosed) return;
    emit(const DeleteAccountLoading());
    final result = await _authRepo.deleteAccount();
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(const DeleteAccountSuccess());
      case Failure():
        emit(DeleteAccountFailure(result.error));
    }
  }
}
