import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/cache/shared_pref.dart';
import '../../../core/cache/shared_pref_keys.dart';

class UserGlobalCubit extends Cubit<UserGlobalState> {
  UserGlobalCubit() : super(const UserGlobalState());

  void initUser() {
    final name = SharedPrefHelper.getData(key: SharedPrefKeys.userName) as String? ?? '';
    final photo = SharedPrefHelper.getData(key: SharedPrefKeys.userPhoto) as String? ?? '';
    final gender = SharedPrefHelper.getData(key: SharedPrefKeys.userGender) as String? ?? '';

    emit(UserGlobalState(
      userName: name,
      userPhoto: photo,
      userGender: gender,
    ));
  }

  void updateUser({
    required String name,
    required String photo,
    required String gender,
  }) {
    emit(UserGlobalState(
      userName: name,
      userPhoto: photo,
      userGender: gender,
    ));
  }
}

class UserGlobalState {
  final String userName;
  final String userPhoto;
  final String userGender;

  const UserGlobalState({
    this.userName = '',
    this.userPhoto = '',
    this.userGender = '',
  });
}
