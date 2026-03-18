import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/services/instagram_api_service.dart';
import '../../data/services/storage_service.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/blocs/profile/profile_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // Dio
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  getIt.registerSingleton<Dio>(dio);

  // Services
  getIt.registerSingleton<StorageService>(
    StorageService(getIt<SharedPreferences>()),
  );

  getIt.registerSingleton<InstagramApiService>(
    InstagramApiService(getIt<Dio>()),
  );

  // Repositories
  getIt.registerSingleton<AuthRepository>(
    AuthRepository(
      getIt<InstagramApiService>(),
      getIt<StorageService>(),
    ),
  );

  getIt.registerSingleton<ProfileRepository>(
    ProfileRepository(getIt<InstagramApiService>()),
  );

  // Blocs
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(getIt<AuthRepository>()),
  );

  getIt.registerFactory<ProfileBloc>(
    () => ProfileBloc(getIt<ProfileRepository>()),
  );
}
