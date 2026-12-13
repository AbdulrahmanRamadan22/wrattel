import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/cache/shared_pref.dart';
import '../../../core/cache/shared_pref_keys.dart';
import '../../../core/networking/api_constants.dart';

class UserGlobalCubit extends Cubit<UserGlobalState> {
  UserGlobalCubit() : super(const UserGlobalState());

  void initUser() {
    final name = SharedPrefHelper.getData(key: SharedPrefKeys.userName) as String? ?? '';
    final rawPhoto = SharedPrefHelper.getData(key: SharedPrefKeys.userPhoto) as String? ?? '';
    final gender = SharedPrefHelper.getData(key: SharedPrefKeys.userGender) as String? ?? '';
    final userId = SharedPrefHelper.getData(key: SharedPrefKeys.userId) as int? ?? 0;

    // نضيف الـ base URL لو الصورة relative path (للجلسات المحفوظة قبل الإصلاح)
    final photo = rawPhoto.isNotEmpty && !rawPhoto.startsWith('http')
        ? '${ApiConstant.storageBaseUrl}$rawPhoto'
        : rawPhoto;

    emit(UserGlobalState(
      userName: name,
      userPhoto: photo,
      userGender: gender,
      userId: userId,
    ));
  }

  void updateUser({
    required String name,
    required String photo,
    required String gender,
    required int userId,
  }) {
    final fullPhotoUrl = photo.isNotEmpty && !photo.startsWith('http')
        ? '${ApiConstant.storageBaseUrl}$photo'
        : photo;

    emit(UserGlobalState(
      userName: name,
      userPhoto: fullPhotoUrl,
      userGender: gender,
      userId: userId,
    ));
  }
}

class UserGlobalState {
  final String userName;
  final String userPhoto;
  final String userGender;
  final int userId;

  const UserGlobalState({
    this.userName = '',
    this.userPhoto = '',
    this.userGender = '',
    this.userId = 0,
  });
}
