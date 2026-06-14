import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/job_post/presentation/pages/job_feed_page.dart';
import '../constants/storage_constants.dart';

class AppRouter {
  static GoRouter get router => GoRouter(
        initialLocation: '/login',
        redirect: (context, state) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString(StorageConstants.accessToken);
          final isLoggedIn = token != null && token.isNotEmpty;
          final isAuthRoute = state.matchedLocation == '/login' ||
              state.matchedLocation == '/register';

          if (!isLoggedIn && !isAuthRoute) return '/login';
          if (isLoggedIn && isAuthRoute) return '/jobs';
          return null;
        },
        routes: [
          GoRoute(
            path: '/login',
            name: 'login',
            builder: (context, state) => const LoginPage(),
          ),
          GoRoute(
            path: '/register',
            name: 'register',
            builder: (context, state) => const RegisterPage(),
          ),
          GoRoute(
            path: '/jobs',
            name: 'jobs',
            builder: (context, state) => const JobFeedPage(),
          ),
        ],
      );
}