import 'package:wrattel/features/packages/data/models/user_packages_response.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import 'package:wrattel/features/booking/data/models/booking_response.dart';
import '../../../../core/networking/api_error_model.dart';
import '../data/models/ads_response.dart';
import '../data/models/tracks_response.dart';
import '../../teacher/data/models/start_call_response.dart';
import '../../teacher/data/models/end_call_response.dart';

sealed class HomeState {
  const HomeState();
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

// ── Ads ─────────────────────────────────────────────────────────────────────
final class GetAdsLoading extends HomeState {
  const GetAdsLoading();
}

final class GetAdsSuccess extends HomeState {
  final List<AdModel> ads;
  const GetAdsSuccess(this.ads);
}

final class GetAdsFailure extends HomeState {
  final ApiErrorModel error;
  const GetAdsFailure(this.error);
}

// ── Tracks ──────────────────────────────────────────────────────────────────
final class GetTracksLoading extends HomeState {
  const GetTracksLoading();
}

final class GetTracksSuccess extends HomeState {
  final List<TrackModel> tracks;
  const GetTracksSuccess(this.tracks);
}

final class GetTracksFailure extends HomeState {
  final ApiErrorModel error;
  const GetTracksFailure(this.error);
}
// ── User Packages & Balance ──────────────────────────────────────────────────
final class GetUserPackagesLoading extends HomeState {
  const GetUserPackagesLoading();
}

final class GetUserPackagesSuccess extends HomeState {
  final UserPackagesResponse response;
  const GetUserPackagesSuccess(this.response);
}

final class GetUserPackagesFailure extends HomeState {
  final ApiErrorModel error;
  const GetUserPackagesFailure(this.error);
}

// ── Private Call ────────────────────────────────────────────────────────────
final class StartCallLoading extends HomeState {
  const StartCallLoading();
}

final class StartCallSuccess extends HomeState {
  final StartCallResponse response;
  final int? teacherId;
  final String? teacherName;
  final String? teacherPhoto;
  final bool isVideo;
  const StartCallSuccess({
    required this.response,
    this.teacherId,
    this.teacherName,
    this.teacherPhoto,
    this.isVideo = false,
  });
}

final class StartCallFailure extends HomeState {
  final ApiErrorModel error;
  const StartCallFailure(this.error);
}

final class EndCallLoading extends HomeState {
  const EndCallLoading();
}

final class EndCallSuccess extends HomeState {
  final EndCallResponse response;
  const EndCallSuccess(this.response);
}

final class EndCallFailure extends HomeState {
  final ApiErrorModel error;
  const EndCallFailure(this.error);
}

// ── Featured Teachers ───────────────────────────────────────────────────────────
final class GetFeaturedTeachersLoading extends HomeState {
  const GetFeaturedTeachersLoading();
}

final class GetFeaturedTeachersSuccess extends HomeState {
  final List<TeacherModelPublic> teachers;
  const GetFeaturedTeachersSuccess(this.teachers);
}

final class GetFeaturedTeachersFailure extends HomeState {
  final ApiErrorModel error;
  const GetFeaturedTeachersFailure(this.error);
}

// ── Next Session ─────────────────────────────────────────────────────────────
final class GetNextSessionSuccess extends HomeState {
  final BookingModel? nextSession;
  const GetNextSessionSuccess(this.nextSession);
}
