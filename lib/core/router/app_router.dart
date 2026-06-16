import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/job_post/presentation/pages/job_feed_page.dart';
import '../constants/storage_constants.dart';
import '../../features/job_post/presentation/pages/job_detail_page.dart';
import '../../features/job_post/domain/entities/job_post_entity.dart';
import '../../features/application/presentation/pages/my_applications_page.dart';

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
          GoRoute(
            path: '/jobs/:id',
            name: 'job-detail',
            builder: (context, state) {
              final job = state.extra as JobPostEntity;
              return JobDetailPage(job: job);
            },
          ),
          GoRoute(
            path: '/my-applications',
            name: 'my-applications',
            builder: (context, state) => const MyApplicationsPage(),
          ),
        ],
      );
}
