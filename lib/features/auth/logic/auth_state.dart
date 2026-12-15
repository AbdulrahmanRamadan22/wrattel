import 'package:wrattel/features/auth/data/models/complete_register_response.dart';
import 'package:wrattel/features/auth/data/models/countries_response.dart';
import 'package:wrattel/features/auth/data/models/forgot_password_response.dart';
import 'package:wrattel/features/auth/data/models/login_response.dart';
import 'package:wrattel/features/auth/data/models/reset_password_response.dart';
import 'package:wrattel/features/auth/data/models/resume_registration_response.dart';
import 'package:wrattel/features/auth/data/models/verify_otp_response.dart';

import '../../../../core/networking/api_error_model.dart';
import '../data/models/send_otp_response.dart';


sealed class AuthState {
  const AuthState();
}

// ── Initial ────────────────────────────────────────────────────────────────
final class AuthInitial extends AuthState {
  const AuthInitial();
}

// ── Send OTP ───────────────────────────────────────────────────────────────
final class SendOtpLoading extends AuthState {
  const SendOtpLoading();
}
final class SendOtpSuccess extends AuthState {
  final SendOtpResponse response;
  const SendOtpSuccess(this.response);
}
final class SendOtpFailure extends AuthState {
  final ApiErrorModel error;
  final int? remainingSeconds;
  const SendOtpFailure(this.error, {this.remainingSeconds});
}
final class SendOtpCooldownActive extends AuthState {
  final int remainingSeconds;
  const SendOtpCooldownActive(this.remainingSeconds);
}

// ── Resume Registration ────────────────────────────────────────────────────
final class ResumeRegistrationLoading extends AuthState {
  const ResumeRegistrationLoading();
}
final class ResumeRegistrationSuccess extends AuthState {
  final ResumeRegistrationResponse response;
  const ResumeRegistrationSuccess(this.response);
}
final class ResumeRegistrationFailure extends AuthState {
  final ApiErrorModel error;
  const ResumeRegistrationFailure(this.error);
}

// ── Verify OTP ─────────────────────────────────────────────────────────────
final class VerifyOtpLoading extends AuthState {
  const VerifyOtpLoading();
}
final class VerifyOtpSuccess extends AuthState {
  final VerifyOtpResponse response;
  const VerifyOtpSuccess(this.response);
}
final class VerifyOtpFailure extends AuthState {
  final ApiErrorModel error;
  const VerifyOtpFailure(this.error);
}

// ── Get Countries ──────────────────────────────────────────────────────────
final class GetCountriesLoading extends AuthState {
  const GetCountriesLoading();
}
final class GetCountriesSuccess extends AuthState {
  final List<CountryModel> countries;
  const GetCountriesSuccess(this.countries);
}
final class GetCountriesFailure extends AuthState {
  final ApiErrorModel error;
  const GetCountriesFailure(this.error);
}

// ── Complete Register ──────────────────────────────────────────────────────
final class CompleteRegisterLoading extends AuthState {
  const CompleteRegisterLoading();
}
final class CompleteRegisterSuccess extends AuthState {
  final CompleteRegisterResponse response;
  const CompleteRegisterSuccess(this.response);
}
final class CompleteRegisterFailure extends AuthState {
  final ApiErrorModel error;
  const CompleteRegisterFailure(this.error);
}

// ── Register ───────────────────────────────────────────────────────────────
// final class RegisterLoading extends AuthState {
//   const RegisterLoading();
// }
// final class RegisterSuccess extends AuthState {
//   final RegisterResponse response;
//   const RegisterSuccess(this.response);
// }
// final class RegisterFailure extends AuthState {
//   final ApiErrorModel error;
//   const RegisterFailure(this.error);
// }

// ── Login ──────────────────────────────────────────────────────────────────
final class LoginLoading extends AuthState {
  const LoginLoading();
}
final class LoginSuccess extends AuthState {
  final LoginResponse response;
  const LoginSuccess(this.response);
}
final class LoginFailure extends AuthState {
  final ApiErrorModel error;
  const LoginFailure(this.error);
}

// ── Forgot Password ────────────────────────────────────────────────────────
final class ForgotPasswordLoading extends AuthState {
  const ForgotPasswordLoading();
}
final class ForgotPasswordSuccess extends AuthState {
  final ForgotPasswordResponse response;
  const ForgotPasswordSuccess(this.response);
}
final class ForgotPasswordFailure extends AuthState {
  final ApiErrorModel error;
  const ForgotPasswordFailure(this.error);
}

// ── Check Forgot Password OTP ────────────────────────────────────────
final class CheckForgotPasswordOtpLoading extends AuthState {
  const CheckForgotPasswordOtpLoading();
}
final class CheckForgotPasswordOtpSuccess extends AuthState {
  final VerifyOtpResponse response;
  const CheckForgotPasswordOtpSuccess(this.response);
}
final class CheckForgotPasswordOtpFailure extends AuthState {
  final ApiErrorModel error;
  const CheckForgotPasswordOtpFailure(this.error);
}

// ── Reset Password ─────────────────────────────────────────────────────────
final class ResetPasswordLoading extends AuthState {
  const ResetPasswordLoading();
}
final class ResetPasswordSuccess extends AuthState {
  final ResetPasswordResponse response;
  const ResetPasswordSuccess(this.response);
}
final class ResetPasswordFailure extends AuthState {
  final ApiErrorModel error;
  const ResetPasswordFailure(this.error);
}

// ── Logout ─────────────────────────────────────────────────────────────────
final class LogoutLoading extends AuthState {
  const LogoutLoading();
}
final class LogoutSuccess extends AuthState {
  const LogoutSuccess();
}
final class LogoutFailure extends AuthState {
  final ApiErrorModel error;
  const LogoutFailure(this.error);
}

// ── Change Password ────────────────────────────────────────────────────────
final class ChangePasswordLoading extends AuthState {
  const ChangePasswordLoading();
}
final class ChangePasswordSuccess extends AuthState {
  final String message;
  const ChangePasswordSuccess(this.message);
}
final class ChangePasswordFailure extends AuthState {
  final ApiErrorModel error;
  const ChangePasswordFailure(this.error);
}

// ── Delete Account ──────────────────────────────────────────────────────────
final class DeleteAccountLoading extends AuthState {
  const DeleteAccountLoading();
}
final class DeleteAccountSuccess extends AuthState {
  const DeleteAccountSuccess();
}
final class DeleteAccountFailure extends AuthState {
  final ApiErrorModel error;
  const DeleteAccountFailure(this.error);
}