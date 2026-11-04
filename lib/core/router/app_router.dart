import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_analytics/observer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/job_post/domain/entities/job_post_entity.dart';
import '../../features/job_post/presentation/pages/job_detail_page.dart';
import '../../features/shell/presentation/pages/main_shell.dart';
import '../constants/storage_constants.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _seekerShellKey = GlobalKey<NavigatorState>();
final _recruiterShellKey = GlobalKey<NavigatorState>();

class AppRouter {
  static GoRouter get router => GoRouter(
          navigatorKey: _rootNavigatorKey,
          initialLocation: '/login',
          redirect: (context, state) async {
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString(StorageConstants.accessToken);
            final role = prefs.getString(StorageConstants.userRole) ?? '';
            final isLoggedIn = token != null && token.isNotEmpty;

            final isAuthRoute = state.matchedLocation == '/login' ||
                state.matchedLocation == '/register';

            if (!isLoggedIn && !isAuthRoute) return '/login';

            if (isLoggedIn && isAuthRoute) {
              return role == 'Recruiter' ? '/home/recruiter' : '/home/seeker';
            }

            return null;
          },
          routes: [
            // Auth routes
            GoRoute(
              parentNavigatorKey: _rootNavigatorKey,
              path: '/login',
              builder: (context, state) => const LoginPage(),
            ),
            GoRoute(
              parentNavigatorKey: _rootNavigatorKey,
              path: '/register',
              builder: (context, state) => const RegisterPage(),
            ),

            // Job detail — outside shell, NO bottom nav
            GoRoute(
              parentNavigatorKey: _rootNavigatorKey,
              path: '/jobs/:id',
              pageBuilder: (context, state) {
                final job = state.extra as JobPostEntity;
                return CustomTransitionPage(
                  key: state.pageKey,
                  child: JobDetailPage(job: job),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(1.0, 0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      )),
                      child: child,
                    );
                  },
                );
              },
            ),

            // JobSeeker shell
            ShellRoute(
              navigatorKey: _seekerShellKey,
              builder: (context, state, child) {
                return MainShell(
                  role: 'JobSeeker',
                  child: child,
                );
              },
              routes: [
                GoRoute(
                  parentNavigatorKey: _seekerShellKey,
                  path: '/home/seeker',
                  builder: (context, state) => const SizedBox.shrink(),
                ),
              ],
            ),

            // Recruiter shell
            ShellRoute(
              navigatorKey: _recruiterShellKey,
              builder: (context, state, child) {
                return MainShell(
                  role: 'Recruiter',
                  child: child,
                );
              },
              routes: [
                GoRoute(
                  parentNavigatorKey: _recruiterShellKey,
                  path: '/home/recruiter',
                  builder: (context, state) => const SizedBox.shrink(),
                ),
              ],
            ),
          ],
          observers: [
            FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
          ]);
}
