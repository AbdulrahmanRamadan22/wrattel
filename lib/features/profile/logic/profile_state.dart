import 'package:wrattel/features/profile/data/models/profile_response.dart';
import '../../home/data/models/tracks_response.dart';
import '../../../../core/networking/api_error_model.dart';

sealed class ProfileState {
  const ProfileState();
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileSuccess extends ProfileState {
  final ProfileData profile;
  const ProfileSuccess(this.profile);
}

final class ProfileFailure extends ProfileState {
  final ApiErrorModel error;
  const ProfileFailure(this.error);
}

final class UpdateProfileLoading extends ProfileState {
  const UpdateProfileLoading();
}

final class UpdateProfileSuccess extends ProfileState {
  final ProfileData profile;
  const UpdateProfileSuccess(this.profile);
}

final class UpdateProfileFailure extends ProfileState {
  final ApiErrorModel error;
  const UpdateProfileFailure(this.error);
}

final class GetTracksLoading extends ProfileState {
  const GetTracksLoading();
}

final class GetTracksSuccess extends ProfileState {
  final List<TrackModel> tracks;
  const GetTracksSuccess(this.tracks);
}

final class GetTracksFailure extends ProfileState {
  final ApiErrorModel error;
  const GetTracksFailure(this.error);
}

final class NotificationsState extends ProfileState {
  final bool isEnabled;
  const NotificationsState(this.isEnabled);
}
