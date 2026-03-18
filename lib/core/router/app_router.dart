import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/promo/promo_screen.dart';
import '../../presentation/screens/loading/loading_screen.dart';
import '../../presentation/screens/search/search_screen.dart';
import '../../presentation/screens/history/history_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/user/user_detail_screen.dart';
import '../../presentation/screens/user/user_profile_screen.dart';
import '../../presentation/screens/subscribe/subscribe_screen.dart';
import '../../presentation/widgets/main_scaffold.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // Splash screen - shows for 4 seconds on app start
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      // Promo screen - shows after splash
      GoRoute(
        path: '/promo',
        name: 'promo',
        builder: (context, state) => const PromoScreen(),
      ),
      // Loading screen - shows for 5 seconds while searching
      GoRoute(
        path: '/loading/:username',
        name: 'loading',
        builder: (context, state) {
          final username = state.pathParameters['username'] ?? '';
          return LoadingScreen(username: username);
        },
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/search',
            name: 'search',
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: '/history',
            name: 'history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      // User detail confirmation screen
      GoRoute(
        path: '/user/:username',
        name: 'user',
        builder: (context, state) {
          final username = state.pathParameters['username'] ?? '';
          return UserDetailScreen(username: username);
        },
      ),
      // Subscribe screen (after confirm)
      GoRoute(
        path: '/subscribe',
        name: 'subscribe',
        builder: (context, state) => const SubscribeScreen(),
      ),
      // User profile screen (after subscription - placeholder)
      GoRoute(
        path: '/user-profile/:username',
        name: 'user-profile',
        builder: (context, state) {
          final username = state.pathParameters['username'] ?? '';
          return UserProfileScreen(username: username);
        },
      ),
    ],
  );
}
