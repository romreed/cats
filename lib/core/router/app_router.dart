import 'package:cats_offline/data/models/daily_cat.dart';
import 'package:cats_offline/presentation/screens/cat_webview/cat_webview_screen.dart';
import 'package:cats_offline/presentation/screens/daily_cat/daily_cat_history_screen.dart';
import 'package:cats_offline/presentation/screens/daily_cat/daily_cat_screen.dart';
import 'package:cats_offline/presentation/screens/splash/splash_screen.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  static const String splashPath = '/';
  static const String splashName = 'splash';

  static const String homePath = '/home';
  static const String homeName = 'home';

  static const String catWebViewPath = '/cat-webview';
  static const String catWebViewName = 'cat-webview';

  static const String dailyCatHistoryPath = '/daily-cat-history';
  static const String dailyCatHistoryName = 'daily-cat-history';
}


class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splashPath,
    routes: [
      GoRoute(
        path: AppRoutes.splashPath,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.homePath,
        name: AppRoutes.homeName,
        builder: (context, state) {
          final selectedCat = state.extra as DailyCat?;
          return DailyCatScreen(selectedCat: selectedCat);
        },
      ),
      GoRoute(
        path: AppRoutes.catWebViewPath,
        name: AppRoutes.catWebViewName,
        builder: (context, state) {
          final path = state.extra as String;
          return CatWebViewScreen(path: path);
        },
      ),
      GoRoute(
        path: AppRoutes.dailyCatHistoryPath,
        name: AppRoutes.dailyCatHistoryName,
        builder: (context, state) => const DailyCatHistoryScreen(),
      ),
    ],
  );
}
