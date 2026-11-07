import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wrattel/features/Followers/data/models/add_follower_request.dart';
import 'package:wrattel/features/Followers/data/repos/follower_repo.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/features/Followers/logic/follower_state.dart';

class FollowerCubit extends Cubit<FollowerState> {
  final FollowerRepo _followerRepo;
  bool isLoaded = false;

  FollowerCubit(this._followerRepo) : super(const FollowerInitial());

  /// Submit the add-follower form to the API
  Future<void> addFollower(AddFollowerRequest request) async {
    if (isClosed) return;
    emit(const AddFollowerLoading());
    final result = await _followerRepo.addFollower(request);
    if (isClosed) return;
    switch (result) {
      case Success():
        isLoaded = false; // force FollowersScreen to refresh the list
        emit(AddFollowerSuccess(result.data));
      case Failure():
        emit(AddFollowerFailure(result.error));
    }
  }

  /// Fetch followers (dependents)
  Future<void> getFollowers({bool isRefresh = false}) async {
    if (!isRefresh && isLoaded) return;
    if (isClosed) return;
    emit(const GetFollowersLoading());
    final result = await _followerRepo.getFollowers();
    if (isClosed) return;
    switch (result) {
      case Success():
        isLoaded = true;
        emit(GetFollowersSuccess(result.data));
      case Failure():
        emit(GetFollowersFailure(result.error));
    }
  }

  /// Send OTP to confirm follower email
  Future<void> sendFollowerOtp(String email) async {
    if (isClosed) return;
    emit(const SendFollowerOtpLoading());
    final result = await _followerRepo.sendFollowerOtp(email);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(SendFollowerOtpSuccess(result.data));
      case Failure():
        emit(SendFollowerOtpFailure(result.error));
    }
  }

  /// Check OTP for follower
  Future<void> checkFollowerOtp(String email, String otp) async {
    if (isClosed) return;
    emit(const CheckFollowerOtpLoading());
    final result = await _followerRepo.checkFollowerOtp(email, otp);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(CheckFollowerOtpSuccess(result.data));
      case Failure():
        emit(CheckFollowerOtpFailure(result.error));
    }
  }

  /// Delete (unfollow) a dependent by ID
  Future<void> deleteFollower(int id) async {
    if (isClosed) return;
    emit(const DeleteFollowerLoading());
    final result = await _followerRepo.deleteFollower(id);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(const DeleteFollowerSuccess());
      case Failure():
        emit(DeleteFollowerFailure(result.error));
    }
  }

  /// Update follower (dependent) details
  Future<void> updateFollower({
    required int id,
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
    if (isClosed) return;
    emit(const UpdateFollowerLoading());
    final result = await _followerRepo.updateFollower(
      id: id,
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
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(UpdateFollowerSuccess(result.data));
      case Failure():
        emit(UpdateFollowerFailure(result.error));
    }
  }
}
