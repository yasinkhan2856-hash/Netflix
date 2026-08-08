import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'views/downloads/downloads_view.dart';
import 'views/home/home_view.dart';
import 'views/main_navigation/main_navigation_view.dart';
import 'views/movie_details/movie_details_view.dart';
import 'views/notifications/notifications_view.dart';
import 'views/profile/profile_view.dart';
import 'views/search/search_view.dart';
import 'views/settings/settings_view.dart';
import 'views/splash/splash_view.dart';
import 'views/video_player/video_player_view.dart';
import 'views/watchlist/watchlist_view.dart';

void main() {
  runApp(const MovieBoxApp());
}

class MovieBoxApp extends StatelessWidget {
  const MovieBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MovieBox',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 350),
      initialRoute: Routes.SPLASH,
      getPages: [
        GetPage(name: Routes.SPLASH, page: () => const SplashView()),
        GetPage(name: Routes.MAIN_NAV, page: () => const MainNavigationView()),
        GetPage(name: Routes.HOME, page: () => const HomeView()),
        GetPage(name: Routes.SEARCH, page: () => const SearchView()),
        GetPage(
          name: Routes.MOVIE_DETAILS,
          page: () => const MovieDetailsView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 500),
        ),
        GetPage(name: Routes.VIDEO_PLAYER, page: () => const VideoPlayerView()),
        GetPage(name: Routes.WATCHLIST, page: () => const WatchlistView()),
        GetPage(name: Routes.DOWNLOADS, page: () => const DownloadsView()),
        GetPage(
          name: Routes.NOTIFICATIONS,
          page: () => const NotificationsView(),
        ),
        GetPage(name: Routes.PROFILE, page: () => const ProfileView()),
        GetPage(name: Routes.SETTINGS, page: () => const SettingsView()),
      ],
    );
  }
}
