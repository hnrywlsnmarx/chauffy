import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/inactive_page.dart';
import '../../features/auth/login_page.dart';
import '../../features/auth/session_state.dart';
import '../../features/auth/splash_page.dart';
import '../../features/home/driver_home_page.dart';
import '../../features/summary/summary_page.dart';
import 'app_routes.dart';
import 'route_guard.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<SessionState>(const SessionLoading());
  ref.listen<SessionState>(
    sessionStateProvider,
    (previous, next) => session.value = next,
    fireImmediately: true,
  );

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: session,
    redirect: (context, state) =>
        resolveRedirect(session.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.inactive,
        builder: (context, state) => const InactivePage(),
      ),
      GoRoute(
        path: AppRoutes.shift,
        builder: (context, state) => const DriverHomePage(),
      ),
      GoRoute(
        path: AppRoutes.summary,
        builder: (context, state) => const SummaryPage(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});
