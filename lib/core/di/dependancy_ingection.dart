import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:wrattel/core/networking/api_factory.dart';
import 'package:wrattel/core/networking/api_services.dart';
import 'package:wrattel/features/auth/data/repos/auth_repo.dart';

import '../../features/auth/logic/auth_cubit.dart';

final getIt = GetIt.instance;
Future<void> setupGetIt() async {
  // dio and ApiServices
  Dio dio = DioFactory.getDio();
  getIt.registerLazySingleton<ApiServices>(() => ApiServices(dio));

  // auth
  getIt.registerLazySingleton<AuthRepo>(() => AuthRepo(getIt()));
  getIt.registerFactory<AuthCubit>(() => AuthCubit(getIt()));

  // delete account
}
