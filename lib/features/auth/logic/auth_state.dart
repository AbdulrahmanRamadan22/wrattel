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
  const SendOtpFailure(this.error);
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

// // ── Login ──────────────────────────────────────────────────────────────────
// final class LoginLoading extends AuthState {
//   const LoginLoading();
// }
// final class LoginSuccess extends AuthState {
//   final LoginResponse response;
//   const LoginSuccess(this.response);
// }
// final class LoginFailure extends AuthState {
//   final ApiErrorModel error;
//   const LoginFailure(this.error);
// }

// // ── Forgot Password ────────────────────────────────────────────────────────
// final class ForgotPasswordLoading extends AuthState {
//   const ForgotPasswordLoading();
// }
// final class ForgotPasswordSuccess extends AuthState {
//   final ForgotPasswordResponse response;
//   const ForgotPasswordSuccess(this.response);
// }
// final class ForgotPasswordFailure extends AuthState {
//   final ApiErrorModel error;
//   const ForgotPasswordFailure(this.error);
// }

// // ── Reset Password ─────────────────────────────────────────────────────────
// final class ResetPasswordLoading extends AuthState {
//   const ResetPasswordLoading();
// }
// final class ResetPasswordSuccess extends AuthState {
//   final ResetPasswordResponse response;
//   const ResetPasswordSuccess(this.response);
// }
// final class ResetPasswordFailure extends AuthState {
//   final ApiErrorModel error;
//   const ResetPasswordFailure(this.error);
// }