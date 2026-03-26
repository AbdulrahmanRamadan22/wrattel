import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/auth/data/models/change_password_request.dart';
import 'package:wrattel/features/auth/data/repos/auth_repo.dart';

import '../../../../core/networking/api_result.dart';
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

  /// Step 1: Send OTP to email
  Future<void> sendOtp(String email) async {
    this.email = email;
    if (isClosed) return;
    emit(const SendOtpLoading());
    final result = await _authRepo.sendOtp(email);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(SendOtpSuccess(result.data));
      case Failure():
        emit(SendOtpFailure(result.error));
    }
  }

  /// Verify OTP code
  Future<void> verifyOtp({required String email, required String otp}) async {
    this.email = email;
    this.otp = otp;
    if (isClosed) return;
    emit(const VerifyOtpLoading());
    final result = await _authRepo.verifyOtp(email: email, otp: otp);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(VerifyOtpSuccess(result.data));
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
        await _authRepo.saveUserSession(
          token: result.data.data.token,
          name: result.data.data.user.name,
          photo: result.data.data.profile.profilePhotoUrl ?? '',
          gender: result.data.data.profile.gender,
          userId: result.data.data.user.id,
        );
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
