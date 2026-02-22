

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:wrattel/core/networking/api_factory.dart';

final getIt = GetIt.instance;
Future<void> setupGetIt() async {
  // dio and ApiServices
  Dio dio = DioFactory.getDio();
  // getIt.registerLazySingleton<ApisServices>(() => ApisServices(dio));







  // delete account
}