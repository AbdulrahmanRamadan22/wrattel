import 'package:flutter_bloc/flutter_bloc.dart';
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

  List<AdModel> ads = [];
  List<TrackModel> tracks = [];
  PackageSummary? packageSummary;
  bool isHomeDataLoaded = false;
  bool _isHomeDataLoading = false;

  Future<void> initHomeData() async {
    if (isClosed || isHomeDataLoaded || _isHomeDataLoading) return;
    
    _isHomeDataLoading = true;
    emit(const GetAdsLoading()); // Changed from GetAvailableSessionsLoading

    try {
      final results = await Future.wait([
        _homeRepo.getAds(1, 5),
        _homeRepo.getTracks(1, 10),
        _homeRepo.getUserPackages(1, 5),
      ]);

      if (isClosed) return;

      final adsResult = results[0] as ApiResult<AdsResponse>;
      final tracksResult = results[1] as ApiResult<TracksResponse>;
      final packagesResult = results[2] as ApiResult<UserPackagesResponse>;

      // Process all results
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
      emit(GetAdsSuccess(ads)); // Trigger UI update with ads success
    } finally {
      _isHomeDataLoading = false;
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
