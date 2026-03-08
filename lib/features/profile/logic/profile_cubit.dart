import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/features/profile/data/models/profile_response.dart';
import 'package:wrattel/features/profile/data/repo/profile_repo.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/networking/api_constants.dart';
import 'profile_state.dart';
import 'dart:io';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo _profileRepo;
  ProfileData? currentProfile;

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
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? gender,
    String? address,
    String? qualification,
    String? professionalStatus,
    String? ageGroup,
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
      ageGroup: ageGroup,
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
        currentProfile = response.data;
        await _saveProfileToCache(response.data);
        emit(UpdateProfileSuccess(response.data));
      case Failure(error: final error):
        emit(UpdateProfileFailure(error));
    }
  }
}
