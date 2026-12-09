import 'package:go_router/go_router.dart';

import '../../features/fees_defaulters/presentation/screens/fees_defaulters_report_screen.dart';
import '../auth/role_provider.dart';
import 'home_shell_screen.dart';

/// Application route configuration with role-based access guard.
class AppRouter {
  static const String homePath = '/';
  static const String feesDefaultersPath = '/fees-defaulters';

  final GoRouter router;

  AppRouter({required RoleProvider roleProvider})
      : router = GoRouter(
          initialLocation: homePath,
          refreshListenable: roleProvider,
          redirect: (context, state) {
            final isProtectedRoute =
                state.matchedLocation == feesDefaultersPath;
            if (isProtectedRoute && !roleProvider.isAdmin) {
              return '$homePath?accessDenied=true';
            }
            return null;
          },
          routes: [
            GoRoute(
              path: homePath,
              builder: (context, state) {
                final denied =
                    state.uri.queryParameters['accessDenied'] == 'true';
                return HomeShellScreen(accessDenied: denied);
              },
            ),
            GoRoute(
              path: feesDefaultersPath,
              builder: (context, state) =>
                  const FeesDefaultersReportScreen(),
            ),
          ],
        );
}
