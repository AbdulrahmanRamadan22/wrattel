import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/home/data/models/available_sessions_response.dart';
import 'package:wrattel/features/home/data/models/ads_response.dart';
import 'package:wrattel/features/home/data/models/tracks_response.dart';
import 'package:wrattel/features/packages/data/models/user_packages_response.dart';
import 'package:wrattel/features/teacher/data/models/start_call_response.dart';
import 'package:wrattel/features/teacher/data/models/end_call_response.dart';
import '../../../../core/networking/api_result.dart';
import '../data/repo/home_repo.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepo _homeRepo;

  HomeCubit(this._homeRepo) : super(const HomeInitial());

  int? lastJoinedSessionId;
  List<SessionModel> sessions = [];
  List<AdModel> ads = [];
  List<TrackModel> tracks = [];
  PackageSummary? packageSummary;
  bool isHomeDataLoaded = false;

  Future<void> initHomeData() async {
    if (isClosed) return;
    emit(const GetAvailableSessionsLoading()); // Using one of the loading states as a general one or a specific HomeLoading

    final results = await Future.wait([
      _homeRepo.getAvailableSessions(),
      _homeRepo.getAds(1, 5),
      _homeRepo.getTracks(1, 10),
      _homeRepo.getUserPackages(1, 5),
    ]);

    if (isClosed) return;

    final sessionsResult = results[0] as ApiResult<AvailableSessionsResponse>;
    final adsResult = results[1] as ApiResult<AdsResponse>;
    final tracksResult = results[2] as ApiResult<TracksResponse>;
    final packagesResult = results[3] as ApiResult<UserPackagesResponse>;

    // Process all results
    if (sessionsResult is Success<AvailableSessionsResponse>) {
      sessions = sessionsResult.data.data?.data ?? [];
    }
    if (adsResult is Success<AdsResponse>) {
      ads = adsResult.data.data?.data ?? [];
    }
    if (tracksResult is Success<TracksResponse>) {
      tracks = tracksResult.data.data?.data ?? [];
    }
    if (packagesResult is Success<UserPackagesResponse>) {
      packageSummary = packagesResult.data.summary;
    }

    isHomeDataLoaded = true;
    emit(GetAvailableSessionsSuccess(sessions)); // Or a new consolidated success state if needed, but this works for now to trigger UI
  }

  Future<void> getAvailableSessions() async {
    if (isClosed) return;
    emit(const GetAvailableSessionsLoading());
    
    final result = await _homeRepo.getAvailableSessions();
    
    if (isClosed) return;
    
    switch (result) {
      case Success(data: final response):
        sessions = response.data?.data ?? [];
        emit(GetAvailableSessionsSuccess(sessions));
      case Failure(error: final error):
        emit(GetAvailableSessionsFailure(error));
    }
  }

  Future<void> joinSession(int id) async {
    lastJoinedSessionId = id;
    if (isClosed) return;
    emit(const JoinSessionLoading());

    final result = await _homeRepo.joinSession(id);

    if (isClosed) return;

    switch (result) {
      case Success(data: final response):
        emit(JoinSessionSuccess(response, sessions));
      case Failure(error: final error):
        emit(JoinSessionFailure(error));
    }
  }

  Future<void> leaveSession(int id) async {
    if (isClosed) return;
    emit(const LeaveSessionLoading());

    final result = await _homeRepo.leaveSession(id);

    if (isClosed) return;

    switch (result) {
      case Success(data: final response):
        emit(LeaveSessionSuccess(response, sessions));
        // Refresh sessions to show latest state on home
        getAvailableSessions();
      case Failure(error: final error):
        emit(LeaveSessionFailure(error));
    }
  }

  Future<void> getAds({int page = 1, int perPage = 5}) async {
    if (isClosed) return;
    emit(const GetAdsLoading());
    
    final result = await _homeRepo.getAds(page, perPage);
    
    if (isClosed) return;
    
    switch (result) {
      case Success(data: final response):
        ads = response.data?.data ?? [];
        emit(GetAdsSuccess(ads));
      case Failure(error: final error):
        emit(GetAdsFailure(error));
    }
  }

  Future<void> getTracks({int page = 1, int perPage = 10}) async {
    if (isClosed) return;
    emit(const GetTracksLoading());
    
    final result = await _homeRepo.getTracks(page, perPage);
    
    if (isClosed) return;
    
    switch (result) {
      case Success(data: final response):
        tracks = response.data?.data ?? [];
        emit(GetTracksSuccess(tracks));
      case Failure(error: final error):
        emit(GetTracksFailure(error));
    }
  }

  Future<void> getUserPackages({int page = 1, int perPage = 5}) async {
    if (isClosed) return;
    emit(const GetUserPackagesLoading());
    
    final result = await _homeRepo.getUserPackages(page, perPage);
    
    if (isClosed) return;
    
    switch (result) {
      case Success(data: final response):
        packageSummary = response.summary;
        emit(GetUserPackagesSuccess(response));
      case Failure(error: final error):
        emit(GetUserPackagesFailure(error));
    }
  }

  Future<void> startCall({
    required int teacherId,
    String? teacherName,
    String? teacherPhoto,
    bool isVideo = false,
  }) async {
    if (isClosed) return;
    emit(const StartCallLoading());

    final result = await _homeRepo.startCall(teacherId);

    if (isClosed) return;

    switch (result) {
      case Success(data: final response):
        emit(StartCallSuccess(
          response: response,
          teacherName: teacherName,
          teacherPhoto: teacherPhoto,
          isVideo: isVideo,
        ));
      case Failure(error: final error):
        emit(StartCallFailure(error));
    }
  }

  Future<void> endCall(int callId) async {
    if (isClosed) return;
    emit(const EndCallLoading());

    final result = await _homeRepo.endCall(callId);

    if (isClosed) return;

    switch (result) {
      case Success(data: final response):
        emit(EndCallSuccess(response));
      case Failure(error: final error):
        emit(EndCallFailure(error));
    }
  }
}
