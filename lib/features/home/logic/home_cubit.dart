import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/home/data/models/available_sessions_response.dart';
import 'package:wrattel/features/home/data/models/ads_response.dart';
import 'package:wrattel/features/home/data/models/tracks_response.dart';
import 'package:wrattel/features/packages/data/models/user_packages_response.dart';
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
}
