import 'package:dio/dio.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:get_it/get_it.dart';
import 'package:remote_job_board/core/analytics/analytics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/job_post/data/datasources/job_post_remote_datasource.dart';
import '../../features/job_post/data/repositories/job_post_repository_impl.dart';
import '../../features/job_post/domain/repositories/job_post_repository.dart';
import '../../features/job_post/domain/usecases/get_job_posts_usecase.dart';
import '../../features/job_post/presentation/bloc/job_feed_bloc.dart';
import '../network/dio_client.dart';
import '../../features/application/data/datasources/application_remote_datasource.dart';
import '../../features/application/data/repositories/application_repository_impl.dart';
import '../../features/application/domain/repositories/application_repository.dart';
import '../../features/application/domain/usecases/get_my_applications_usecase.dart';
import '../../features/application/domain/usecases/submit_application_usecase.dart';
import '../../features/application/presentation/bloc/application_bloc.dart';
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  final dioClient = DioClient();
  sl.registerLazySingleton<Dio>(() => dioClient.dio);

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(
        remoteDataSource: sl(),
        sharedPreferences: sl(),
      ));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerFactory(() => AuthBloc(
        loginUseCase: sl(),
        registerUseCase: sl(),
        logoutUseCase: sl(),
      ));

  // Job Posts
  sl.registerLazySingleton<JobPostRemoteDataSource>(
      () => JobPostRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<JobPostRepository>(
      () => JobPostRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetJobPostsUseCase(sl()));
  sl.registerFactory(() => JobFeedBloc(getJobPostsUseCase: sl()));

  sl.registerLazySingleton<ApplicationRemoteDataSource>(
      () => ApplicationRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<ApplicationRepository>(
      () => ApplicationRepositoryImpl(sl()));
  sl.registerLazySingleton(() => SubmitApplicationUseCase(sl()));
  sl.registerLazySingleton(() => GetMyApplicationsUseCase(sl()));
  sl.registerFactory(() => ApplicationBloc(
        analytics: sl(),
        submitApplicationUseCase: sl(),
        getMyApplicationsUseCase: sl(),
      ));

  sl.registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl()));
  sl.registerFactory(() => ProfileBloc(repository: sl()));
  sl.registerLazySingleton<AnalyticsService>(
    () => FirebaseAnalyticsService(FirebaseAnalytics.instance),
  );
}
