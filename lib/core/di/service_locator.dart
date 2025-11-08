import 'package:cats_offline/core/constants/storage_keys.dart';
import 'package:cats_offline/core/services/image_download_service.dart';
import 'package:cats_offline/core/storage/shared_preferences_storage.dart';
import 'package:cats_offline/core/storage/local_storage.dart';
import 'package:cats_offline/cubits/daily_cat/daily_cat_cubit.dart';
import 'package:cats_offline/data/api/cats_api_client.dart';
import 'package:cats_offline/data/repositories/daily_cats_repository.dart';
import 'package:cats_offline/data/repositories/daily_cats_repository_interface.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  getIt.registerLazySingleton<LocalStorage>(
    () => SharedPreferencesStorage(sharedPreferences: sharedPreferences),
  );

  getIt.registerLazySingleton<Logger>(() => Logger());

  getIt.registerLazySingleton<Dio>(() {
    final dio = Dio();
    dio.options.baseUrl = EnvironmentKeys.baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 10);
    dio.options.receiveTimeout = const Duration(seconds: 10);

    // Add logging interceptor
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        getIt<Logger>().d('REQUEST[${options.method}] => PATH: ${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        getIt<Logger>().d('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        getIt<Logger>().e('ERROR[${e.response?.statusCode}] => PATH: ${e.requestOptions.path}');
        return handler.next(e);
      },
    ));

    return dio;
  });

  getIt.registerLazySingleton<CatsApiClient>(
    () => CatsApiClient(getIt<Dio>()),
  );

  getIt.registerLazySingleton<ImageDownloadService>(
    () => ImageDownloadService(
      logger: getIt<Logger>(),
      apiClient: getIt<CatsApiClient>(),
    ),
  );

  getIt.registerLazySingleton<DailyCatsRepository>(
    () => DailyCatsRepositoryImpl(
      localStorage: getIt<LocalStorage>(),
      imageDownloadService: getIt<ImageDownloadService>(),
    ),
  );

  getIt.registerFactory<DailyCatCubit>(
    () => DailyCatCubit(
      repository: getIt<DailyCatsRepository>(),
      logger: getIt<Logger>(),
    ),
  );
}
