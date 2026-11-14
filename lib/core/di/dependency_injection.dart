import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:wrattel/core/networking/api_factory.dart';
import 'package:wrattel/core/networking/api_services.dart';
import 'package:wrattel/core/networking/pusher_service.dart';
import 'package:wrattel/core/services/call_service.dart';
import 'package:wrattel/features/auth/data/repos/auth_repo.dart';

import '../../features/auth/logic/auth_cubit.dart';
import '../../features/auth/logic/user_global_cubit.dart';
import '../../features/packages/data/repos/packages_repo.dart';
import '../../features/packages/logic/packages_cubit.dart';
import '../../features/packages/logic/checkout_cubit.dart';
import '../../features/gifting/logic/gifting_cubit.dart';
import '../../features/home/data/repo/home_repo.dart';
import '../../features/home/logic/home_cubit.dart';
import '../../features/teacher/data/repo/teacher_repo.dart';
import '../../features/teacher/logic/teacher_cubit.dart';
import '../../features/teacher/logic/teacher_rating_cubit.dart';
import '../../features/booking/data/repo/booking_repo.dart';
import '../../features/booking/logic/booking_cubit.dart';
import '../../features/quran_recitation/data/repo/quran_recitation_repo.dart';
import '../../features/quran_recitation/logic/quran_recitation_cubit.dart';
import '../../features/profile/data/repo/profile_repo.dart';
import '../../features/profile/logic/profile_cubit.dart';
import '../../features/mybalance/data/repo/my_balance_repo.dart';
import '../../features/mybalance/logic/my_balance_cubit.dart';
import '../../features/layout/data/repo/contact_repo.dart';
import '../../features/layout/logic/contact_cubit.dart';
import '../../features/my_sessions/data/repo/calls_repo.dart';
import '../../features/my_sessions/logic/calls_cubit.dart';
import '../../features/notifications/data/repo/notifications_repo.dart';
import '../../features/notifications/logic/notifications_cubit.dart';
import '../../features/Followers/data/repos/follower_repo.dart';
import '../../features/Followers/logic/follower_cubit.dart';
import '../../features/reports/data/repo/reports_repo.dart';
import '../../features/reports/logic/report_cubit.dart';

final getIt = GetIt.instance;
Future<void> setupGetIt() async {
  // dio and ApiServices
  Dio dio = DioFactory.getDio();
  getIt.registerLazySingleton<ApiServices>(() => ApiServices(dio));
  getIt.registerLazySingleton<PusherService>(() => PusherService());
  getIt.registerLazySingleton<CallService>(() => CallService.instance);

  // auth
  getIt.registerLazySingleton<AuthRepo>(() => AuthRepo(getIt()));
  getIt.registerLazySingleton<AuthCubit>(() => AuthCubit(getIt()));
  getIt.registerLazySingleton<UserGlobalCubit>(() => UserGlobalCubit());

  // packages
  getIt.registerLazySingleton<PackagesRepo>(() => PackagesRepo(getIt()));
  getIt.registerFactory<PackagesCubit>(() => PackagesCubit(getIt()));
  getIt.registerFactory<CheckoutCubit>(() => CheckoutCubit(getIt()));
  getIt.registerFactory<GiftingCubit>(() => GiftingCubit(getIt()));

  // home
  getIt.registerLazySingleton<HomeRepo>(() => HomeRepo(getIt()));
  getIt.registerLazySingleton<HomeCubit>(() => HomeCubit(getIt()));

  // teacher
  getIt.registerLazySingleton<TeacherRepo>(() => TeacherRepo(getIt()));
  getIt.registerLazySingleton<TeacherCubit>(() => TeacherCubit(getIt(), getIt(), getIt()));
  getIt.registerFactory<TeacherRatingCubit>(() => TeacherRatingCubit(getIt()));

  // booking
  getIt.registerLazySingleton<BookingRepo>(() => BookingRepo(getIt()));
  getIt.registerLazySingleton<BookingCubit>(() => BookingCubit(getIt()));

  // quran recitation
  getIt.registerLazySingleton<QuranRecitationRepo>(() => QuranRecitationRepo(getIt()));
  getIt.registerLazySingleton<QuranRecitationCubit>(() => QuranRecitationCubit(getIt()));

  // profile
  getIt.registerLazySingleton<ProfileRepo>(() => ProfileRepo(getIt()));
  getIt.registerLazySingleton<ProfileCubit>(() => ProfileCubit(getIt()));

  // my balance
  getIt.registerLazySingleton<MyBalanceRepo>(() => MyBalanceRepo(getIt()));
  getIt.registerFactory<MyBalanceCubit>(() => MyBalanceCubit(getIt()));

  // contact
  getIt.registerLazySingleton<ContactRepo>(() => ContactRepo(getIt()));
  getIt.registerFactory<ContactCubit>(() => ContactCubit(getIt()));

  // calls
  getIt.registerLazySingleton<CallsRepo>(() => CallsRepo(getIt()));
  getIt.registerLazySingleton<CallsCubit>(() => CallsCubit(getIt(), getIt(), getIt()));

  // notifications
  getIt.registerLazySingleton<NotificationsRepo>(() => NotificationsRepo(getIt()));
  getIt.registerLazySingleton<NotificationsCubit>(() => NotificationsCubit(getIt()));

  // followers
  getIt.registerLazySingleton<FollowerRepo>(() => FollowerRepo(getIt()));
  getIt.registerLazySingleton<FollowerCubit>(() => FollowerCubit(getIt()));

  // reports
  getIt.registerLazySingleton<ReportsRepo>(() => ReportsRepo(getIt()));
  getIt.registerFactory<ReportCubit>(() => ReportCubit(getIt()));
}
