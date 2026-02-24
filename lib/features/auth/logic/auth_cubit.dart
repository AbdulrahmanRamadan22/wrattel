import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/auth/data/repos/auth_repo.dart';


import '../../../../core/networking/api_result.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _authRepo;

  AuthCubit(this._authRepo) : super(const AuthInitial());

  // ── Register ───────────────────────────────────────────────────────────────

  /// Step 1: Send OTP to email
  Future<void> sendOtp(String email) async {
    emit(const SendOtpLoading());
    final result = await _authRepo.sendOtp(email);
    switch (result) {
      case Success():
        emit(SendOtpSuccess(result.data));
      case Failure():
        emit(SendOtpFailure(result.error));
    }
  }

  // /// Step 2: Complete registration
  // Future<void> register(RegisterRequest request) async {
  //   emit(const RegisterLoading());
  //   final result = await _authRepo.register(request);
  //   switch (result) {
  //     case Success():
  //       emit(RegisterSuccess(result.data));
  //     case Failure():
  //       emit(RegisterFailure(result.error));
  //   }
  // }

  // // ── Login ──────────────────────────────────────────────────────────────────

  // /// Login with email and password
  // Future<void> login(LoginRequest request) async {
  //   emit(const LoginLoading());
  //   final result = await _authRepo.login(request);
  //   switch (result) {
  //     case Success():
  //       emit(LoginSuccess(result.data));
  //     case Failure():
  //       emit(LoginFailure(result.error));
  //   }
  // }

  // // ── Forgot Password ────────────────────────────────────────────────────────

  // /// Send OTP to email for password reset
  // Future<void> forgotPassword(String email) async {
  //   emit(const ForgotPasswordLoading());
  //   final result = await _authRepo.forgotPassword(email);
  //   switch (result) {
  //     case Success():
  //       emit(ForgotPasswordSuccess(result.data));
  //     case Failure():
  //       emit(ForgotPasswordFailure(result.error));
  //   }
  // }

  // /// Reset password with new password
  // Future<void> resetPassword(ResetPasswordRequest request) async {
  //   emit(const ResetPasswordLoading());
  //   final result = await _authRepo.resetPassword(request);
  //   switch (result) {
  //     case Success():
  //       emit(ResetPasswordSuccess(result.data));
  //     case Failure():
  //       emit(ResetPasswordFailure(result.error));
  //   }
  // }
}