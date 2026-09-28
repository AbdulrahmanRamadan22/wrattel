import 'package:wrattel/core/networking/api_error_model.dart';
import 'package:wrattel/features/Followers/data/models/add_follower_response.dart';
import 'package:wrattel/features/Followers/data/models/followers_response.dart';

sealed class FollowerState {
  const FollowerState();
}

// ── Initial ────────────────────────────────────────────────────────────────
final class FollowerInitial extends FollowerState {
  const FollowerInitial();
}

// ── Get Followers ──────────────────────────────────────────────────────────
final class GetFollowersLoading extends FollowerState {
  const GetFollowersLoading();
}

final class GetFollowersSuccess extends FollowerState {
  final FollowersResponse response;
  const GetFollowersSuccess(this.response);
}

final class GetFollowersFailure extends FollowerState {
  final ApiErrorModel error;
  const GetFollowersFailure(this.error);
}

// ── Add Follower ───────────────────────────────────────────────────────────
final class AddFollowerLoading extends FollowerState {
  const AddFollowerLoading();
}

final class AddFollowerSuccess extends FollowerState {
  final AddFollowerResponse response;
  const AddFollowerSuccess(this.response);
}

final class AddFollowerFailure extends FollowerState {
  final ApiErrorModel error;
  const AddFollowerFailure(this.error);
}

// ── Send OTP ───────────────────────────────────────────────────────────────
final class SendFollowerOtpLoading extends FollowerState {
  const SendFollowerOtpLoading();
}

final class SendFollowerOtpSuccess extends FollowerState {
  final dynamic response; // Can be updated to specific response model if available
  const SendFollowerOtpSuccess(this.response);
}

final class SendFollowerOtpFailure extends FollowerState {
  final ApiErrorModel error;
  const SendFollowerOtpFailure(this.error);
}

// ── Check OTP ──────────────────────────────────────────────────────────────
final class CheckFollowerOtpLoading extends FollowerState {
  const CheckFollowerOtpLoading();
}

final class CheckFollowerOtpSuccess extends FollowerState {
  final dynamic response;
  const CheckFollowerOtpSuccess(this.response);
}

final class CheckFollowerOtpFailure extends FollowerState {
  final ApiErrorModel error;
  const CheckFollowerOtpFailure(this.error);
}

// ── Delete Follower ────────────────────────────────────────────────────────
final class DeleteFollowerLoading extends FollowerState {
  const DeleteFollowerLoading();
}

final class DeleteFollowerSuccess extends FollowerState {
  const DeleteFollowerSuccess();
}

final class DeleteFollowerFailure extends FollowerState {
  final ApiErrorModel error;
  const DeleteFollowerFailure(this.error);
}

// ── Update Follower ────────────────────────────────────────────────────────
final class UpdateFollowerLoading extends FollowerState {
  const UpdateFollowerLoading();
}

final class UpdateFollowerSuccess extends FollowerState {
  final dynamic response;
  const UpdateFollowerSuccess([this.response]);
}

final class UpdateFollowerFailure extends FollowerState {
  final ApiErrorModel error;
  const UpdateFollowerFailure(this.error);
}
