import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/home/data/models/ads_response.dart';
import 'package:wrattel/features/home/data/models/tracks_response.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import 'package:wrattel/features/booking/data/models/booking_response.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_error_handler.dart';
import '../../packages/data/models/user_packages_response.dart';
import '../data/repo/home_repo.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepo _homeRepo;

  HomeCubit(this._homeRepo) : super(const HomeInitial());

  List<AdModel> ads = [];
  List<TrackModel> tracks = [];

  /// Full unfiltered list from the API — kept to allow re-filtering
  final List<TeacherModelPublic> _allFeaturedTeachersMaster = [];

  /// The currently-visible filtered list (what the UI consumes)
  List<TeacherModelPublic> featuredTeachers = [];

  /// The track the current student is enrolled in.
  /// When set, only teachers who teach this track are shown.
  String? _studentTrack;

  /// Called from FollowerCubit listener once followers are loaded.
  void setStudentTrack(String? trackName) {
    _studentTrack = trackName;
    _applyFeaturedTrackFilter();
  }

  /// Filters _allFeaturedTeachersMaster by _studentTrack and updates [featuredTeachers].
  void _applyFeaturedTrackFilter() {
    if (_studentTrack == null || _studentTrack!.isEmpty) {
      featuredTeachers = List.from(_allFeaturedTeachersMaster);
    } else {
      final trackLower = _studentTrack!.toLowerCase();
      featuredTeachers = _allFeaturedTeachersMaster.where((t) {
        final teacherSpecialties = t.specialties ?? [];
        if (teacherSpecialties.isEmpty) return false;
        return teacherSpecialties.any(
          (specialty) => (specialty.name?.toLowerCase() ?? '').contains(trackLower) ||
                   trackLower.contains(specialty.name?.toLowerCase() ?? ''),
        );
      }).toList();
    }
    if (!isClosed) emit(GetFeaturedTeachersSuccess(featuredTeachers));
  }

  PackageSummary? packageSummary;
  BookingModel? nextSession;
  bool isHomeDataLoaded = false;
  bool _isHomeDataLoading = false;

  Future<void> initHomeData() async {
    if (isClosed || isHomeDataLoaded || _isHomeDataLoading) return;
    
    _isHomeDataLoading = true;
    emit(const GetAdsLoading()); // Changed from GetAvailableSessionsLoading

    try {
      // 1. Fetch Primary Data (Ads & Tracks) first to reduce simultaneous server hits
      final primaryResults = await Future.wait([
        _homeRepo.getAds(1, 5),
        _homeRepo.getTracks(1, 10),
      ]);

      if (isClosed) return;

      final adsResult = primaryResults[0] as ApiResult<AdsResponse>;
      final tracksResult = primaryResults[1] as ApiResult<TracksResponse>;

      if (adsResult is Success<AdsResponse>) {
        ads = adsResult.data.data?.data ?? [];
      }
      if (tracksResult is Success<TracksResponse>) {
        tracks = tracksResult.data.data?.data ?? [];
      }
      emit(GetAdsSuccess(ads));

      // 2. Fetch Secondary Data (Packages, Featured Teachers, Upcoming Bookings)
      final secondaryResults = await Future.wait([
        _homeRepo.getUserPackages(1, 5),
        _homeRepo.getFeaturedTeachers(),
        _homeRepo.getUpcomingBookings(1, 5),
      ]);

      if (isClosed) return;

      final packagesResult = secondaryResults[0] as ApiResult<UserPackagesResponse>;
      final featuredResult = secondaryResults[1] as ApiResult<TeachersResponse>;
      final bookingsResult = secondaryResults[2] as ApiResult<BookingUpcomingResponse>;

      if (packagesResult is Success<UserPackagesResponse>) {
        packageSummary = packagesResult.data.summary;
      }
      if (featuredResult is Success<TeachersResponse>) {
        _allFeaturedTeachersMaster.clear();
        _allFeaturedTeachersMaster.addAll(featuredResult.data.data?.teachers ?? []);
        _applyFeaturedTrackFilter();
      }
      if (bookingsResult is Success<BookingUpcomingResponse>) {
        _processNextSession(bookingsResult.data.data?.data ?? []);
      }

      isHomeDataLoaded = true;
      if (packagesResult is Success<UserPackagesResponse>) {
        emit(GetUserPackagesSuccess(packagesResult.data));
      } else {
        emit(GetAdsSuccess(ads));
      }
    } catch (e) {
      isHomeDataLoaded = true;
      emit(GetAdsFailure(ApiErrorHandler.handle(e)));
    } finally {
      _isHomeDataLoading = false;
    }
  }

  Future<void> getFeaturedTeachers() async {
    if (isClosed) return;
    emit(const GetFeaturedTeachersLoading());
    
    final result = await _homeRepo.getFeaturedTeachers();
    
    if (isClosed) return;
    
    switch (result) {
      case Success(data: final response):
        _allFeaturedTeachersMaster.clear();
        _allFeaturedTeachersMaster.addAll(response.data?.teachers ?? []);
        _applyFeaturedTrackFilter();
      case Failure(error: final error):
        emit(GetFeaturedTeachersFailure(error));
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
          teacherId: teacherId,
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

  void updateTeacherStatus(int teacherId, bool isOnline) {
    // 1. Update in master list
    final masterIndex = _allFeaturedTeachersMaster.indexWhere((t) => t.id == teacherId);
    if (masterIndex != -1) {
      final t = _allFeaturedTeachersMaster[masterIndex];
      _allFeaturedTeachersMaster[masterIndex] = TeacherModelPublic(
        id: t.id,
        applicationId: t.applicationId,
        name: t.name,
        photoUrl: t.photoUrl,
        isOnline: isOnline,
        rating: t.rating,
        reviewsCount: t.reviewsCount,
        studentsCount: t.studentsCount,
        callsCount: t.callsCount,
        slotsCount: t.slotsCount,
        sessionsCount: t.sessionsCount,
        qualification: t.qualification,
        country: t.country,
        languages: t.languages,
        specialties: t.specialties,
        experienceYears: t.experienceYears,
        about: t.about,
        gender: t.gender,
        email: t.email,
        phone: t.phone,
        residenceLocation: t.residenceLocation,
        workHours: t.workHours,
        onlineExperience: t.onlineExperience,
        internetQuality: t.internetQuality,
        techSkills: t.techSkills,
        cvPdfUrl: t.cvPdfUrl,
        applicationStatus: t.applicationStatus,
        ijazasText: t.ijazasText,
        userData: t.userData,
        profileData: t.profileData,
        applicationData: t.applicationData,
        reviewsDetails: t.reviewsDetails,
        tracks: t.tracks,
      );
    }

    // 2. Re-apply filter or update visible list directly
    _applyFeaturedTrackFilter();
  }

  Future<void> getNextSession() async {
    final result = await _homeRepo.getUpcomingBookings(1, 5);
    if (isClosed) return;

    if (result is Success<BookingUpcomingResponse>) {
      _processNextSession(result.data.data?.data ?? []);
      if (!isClosed) emit(GetNextSessionSuccess(nextSession));
    }
  }

  /// Refreshes home banner ads (e.g., when a `new_ad` push notification arrives).
  Future<void> refreshAds() async {
    final result = await _homeRepo.getAds(1, 5);
    if (isClosed) return;
    if (result is Success<AdsResponse>) {
      ads = result.data.data?.data ?? [];
      if (!isClosed) emit(GetAdsSuccess(ads));
    }
  }

  void _processNextSession(List<BookingModel> upcoming) {
    if (upcoming.isEmpty) {
      nextSession = null;
      return;
    }

    final validSessions = List<BookingModel>.from(upcoming);
    // Sort upcoming: Closest first (Ascending)
    validSessions.sort((a, b) {
      final timeA = _parseDateTime(a);
      final timeB = _parseDateTime(b);
      if (timeA == null) return 1;
      if (timeB == null) return -1;
      return timeA.compareTo(timeB);
    });

    // Prefer future or ongoing sessions (session end usually 60 mins after start)
    final now = DateTime.now();
    final futureSessions = validSessions.where((s) {
      final dt = _parseDateTime(s);
      if (dt == null) return true;
      return dt.add(const Duration(minutes: 60)).isAfter(now);
    }).toList();

    nextSession = futureSessions.isNotEmpty ? futureSessions.first : validSessions.first;
  }

  DateTime? _parseDateTime(BookingModel session) {
    final date = session.date ?? session.slotDetails?.date;
    final time = session.startTime ?? session.slotDetails?.startTime;
    if (date == null || time == null) return null;
    try {
      return DateTime.parse('$date $time');
    } catch (_) {
      return null;
    }
  }
}
