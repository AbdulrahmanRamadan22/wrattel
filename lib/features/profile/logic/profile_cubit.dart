import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/features/profile/data/models/profile_response.dart';
import 'package:wrattel/features/home/data/models/tracks_response.dart';
import 'package:wrattel/features/profile/data/repo/profile_repo.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/networking/api_constants.dart';
import 'profile_state.dart';
import 'dart:io';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/features/auth/logic/user_global_cubit.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo _profileRepo;
  ProfileData? currentProfile;
  List<TrackModel> tracks = [];
  bool isNotificationsEnabled = true;

  ProfileCubit(this._profileRepo) : super(const ProfileInitial());

  Future<void> getProfile() async {
    emit(const ProfileLoading());
    final result = await _profileRepo.getProfile();

    switch (result) {
      case Success(data: final response):
        currentProfile = response.data;
        await _saveProfileToCache(response.data);
        emit(ProfileSuccess(response.data));
      case Failure(error: final error):
        emit(ProfileFailure(error));
    }
  }

  Future<void> _saveProfileToCache(ProfileData data) async {
    final photo = data.student.profilePhotoUrl ?? '';
    final fullPhotoUrl = photo.isNotEmpty && !photo.startsWith('http')
        ? '${ApiConstant.storageBaseUrl}$photo'
        : photo;
    await SharedPrefHelper.saveData(key: SharedPrefKeys.userName, value: data.name);
    await SharedPrefHelper.saveData(key: SharedPrefKeys.userPhoto, value: fullPhotoUrl);
    await SharedPrefHelper.saveData(key: SharedPrefKeys.userId, value: data.id);
    await SharedPrefHelper.saveData(key: SharedPrefKeys.userGender, value: data.student.gender ?? '');
    
    // Notify the global cubit to immediately show the new picture across the app
    getIt<UserGlobalCubit>().initUser();
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? gender,
    String? address,
    String? qualification,
    String? professionalStatus,
    String? age,
    String? readingLevel,
    String? preferredTeacherLanguage,
    String? readingTrack,
    String? memorizedAmount,
    String? planName,
    String? readingType,
    String? teacherResponseSpeed,
    File? profilePhoto,
  }) async {
    emit(const UpdateProfileLoading());
    final result = await _profileRepo.updateProfile(
      name: name,
      phone: phone,
      gender: gender,
      address: address,
      qualification: qualification,
      professionalStatus: professionalStatus,
      age: age,
      readingLevel: readingLevel,
      preferredTeacherLanguage: preferredTeacherLanguage,
      readingTrack: readingTrack,
      memorizedAmount: memorizedAmount,
      planName: planName,
      readingType: readingType,
      teacherResponseSpeed: teacherResponseSpeed,
      profilePhoto: profilePhoto,
    );

    switch (result) {
      case Success(data: final response):
        final updateData = response.data;
        if (currentProfile != null) {
          // Determine the best photo URL: Prefer the explicit root photo_url, 
          // then the one inside the profile object, then fall back to current.
          final newPhotoUrl = updateData.photoUrl ?? 
                            updateData.profile.profilePhotoUrl ?? 
                            currentProfile!.student.profilePhotoUrl;

          currentProfile = ProfileData(
            id: updateData.user.id,
            name: updateData.user.name,
            email: updateData.user.email,
            emailVerifiedAt: currentProfile!.emailVerifiedAt,
            role: updateData.user.role,
            createdAt: currentProfile!.createdAt,
            updatedAt: currentProfile!.updatedAt,
            statistics: currentProfile!.statistics,
            student: updateData.profile.copyWith(
              profilePhotoUrl: newPhotoUrl,
              // Keep country if update response doesn't provide it
              country: updateData.profile.country ?? currentProfile!.student.country,
            ),
          );
        }
        await _saveProfileToCache(currentProfile!);
        emit(UpdateProfileSuccess(currentProfile!));
      case Failure(error: final error):
        emit(UpdateProfileFailure(error));
    }
  }

  Future<void> getTracks() async {
    if (tracks.isNotEmpty) {
      emit(GetTracksSuccess(tracks));
      return;
    }

    emit(const GetTracksLoading());
    final result = await _profileRepo.getTracks();

    switch (result) {
      case Success(data: final response):
        tracks = response.data?.data ?? [];
        emit(GetTracksSuccess(tracks));
      case Failure(error: final error):
        emit(GetTracksFailure(error));
    }
  }
  
  void initNotifications() {
    isNotificationsEnabled = SharedPrefHelper.getData(key: SharedPrefKeys.notificationsEnabled) ?? true;
    emit(NotificationsState(isNotificationsEnabled));
  }

  Future<void> toggleNotifications(bool value) async {
    isNotificationsEnabled = value;
    await SharedPrefHelper.saveData(key: SharedPrefKeys.notificationsEnabled, value: value);
    emit(NotificationsState(isNotificationsEnabled));
  }
}
