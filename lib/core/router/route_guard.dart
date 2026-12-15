import '../../data/models/app_role.dart';
import '../../features/auth/session_state.dart';
import 'app_routes.dart';

String? resolveRedirect(SessionState session, String location) {
  final allowed = allowedRoutes(session);
  return allowed.contains(location) ? null : allowed.first;
}

List<String> allowedRoutes(SessionState session) {
  return switch (session) {
    SessionLoading() || SessionFailure() => const [AppRoutes.splash],
    SessionSignedOut() => const [AppRoutes.login],
    SessionInactive() => const [AppRoutes.inactive],
    SessionReady(:final role) => routesForRole(role),
  };
}

List<String> routesForRole(AppRole role) {
  return switch (role) {
    AppRole.driver => const [AppRoutes.shift],
    AppRole.director || AppRole.admin => const [AppRoutes.summary],
  };
}
