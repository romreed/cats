import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import '../constants/storage_keys.dart';
import '../storage/local_storage.dart';
import '../storage/shared_preferences_storage.dart';
import '../utils/date_utils.dart' as date_utils;
import '../../data/api/cats_api_client.dart';
import '../../data/repositories/daily_cats_repository_interface.dart';
import '../../data/repositories/daily_cats_repository.dart';
import 'image_download_service.dart';


const String hourlyCatCheckTaskName = 'hourly_cat_check';
const String hourlyCatCheckTaskId = 'hourly_cat_check_task';

class _BackgroundDependencies {
  final LocalStorage localStorage;
  final ImageDownloadService imageDownloadService;
  final DailyCatsRepository repository;
  final Logger logger;

  _BackgroundDependencies._({
    required this.localStorage,
    required this.imageDownloadService,
    required this.repository,
    required this.logger,
  });

  // initializes all dependencies for the background isolate
  static Future<_BackgroundDependencies> create() async {
    final logger = Logger();
    final sharedPreferences = await SharedPreferences.getInstance();
    final localStorage = SharedPreferencesStorage(
      sharedPreferences: sharedPreferences,
    );
    final dio = Dio();
    final apiClient = CatsApiClient(dio);
    final imageDownloadService = ImageDownloadService(
      logger: logger,
      apiClient: apiClient,
    );
    final repository = DailyCatsRepositoryImpl(
      localStorage: localStorage,
      imageDownloadService: imageDownloadService,
    );

    return _BackgroundDependencies._(
      localStorage: localStorage,
      imageDownloadService: imageDownloadService,
      repository: repository,
      logger: logger,
    );
  }
}

// callback to handle background tasks
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // Initialize dependencies in the background isolate
      // Note: GetIt DI is not available in the background isolate
      final deps = await _BackgroundDependencies.create();

      deps.logger.i('Background task started: $task');

      // Check whether the cat needs to be loaded today
      final today = DateTime.now();
      final todayKey = date_utils.DateUtils.getDateKey(today);
      final lastFetchDate = deps.localStorage.getString(StorageKeys.lastFetchDateKey);
      if (lastFetchDate != todayKey) {
        deps.logger.i('Fetching daily cat in background...');
        await deps.repository.getDailyCat();
        deps.logger.i('Daily cat fetched successfully in background');
      } else {
        deps.logger.i('Daily cat already fetched today, skipping');
      }

      return Future.value(true);
    } catch (e, stackTrace) {
      Logger().e('Background task failed: $e', error: e, stackTrace: stackTrace);
      return Future.value(false);
    }
  });
}

class BackgroundTaskService {
  // initializes workmanager and registers a periodic task
  static Future<void> initialize() async {
    await Workmanager().initialize(
      callbackDispatcher,
    );

    await Workmanager().registerPeriodicTask(
      hourlyCatCheckTaskId,
      hourlyCatCheckTaskName,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: false,
        requiresCharging: false,
      ),
      backoffPolicy: BackoffPolicy.linear,
      backoffPolicyDelay: const Duration(minutes: 10),
    );
    Logger().i('Background tasks registered successfully');
  }

  static Future<void> cancelAll() async {
    await Workmanager().cancelAll();
    Logger().i('All background tasks cancelled');
  }

  static Future<void> cancelTask() async {
    await Workmanager().cancelByUniqueName(hourlyCatCheckTaskId);
    Logger().i('Cat background task cancelled');
  }
}
