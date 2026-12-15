import 'package:chauffy/core/router/app_routes.dart';
import 'package:chauffy/core/router/route_guard.dart';
import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/profile.dart';
import 'package:chauffy/features/auth/session_state.dart';
import 'package:flutter_test/flutter_test.dart';

SessionReady _ready(AppRole role) {
  return SessionReady(
    profile: Profile(id: 'u1', fullName: 'Test', role: role, isActive: true),
    role: role,
  );
}

const _allRoutes = [
  AppRoutes.splash,
  AppRoutes.login,
  AppRoutes.inactive,
  AppRoutes.shift,
  AppRoutes.summary,
  '/unknown',
];

void _expectOnlyAllowed(SessionState session, String target) {
  for (final location in _allRoutes) {
    expect(
      resolveRedirect(session, location),
      location == target ? isNull : target,
      reason: '${session.runtimeType} at $location',
    );
  }
}

void main() {
  test('loading stays on splash', () {
    _expectOnlyAllowed(const SessionLoading(), AppRoutes.splash);
  });

  test('failure stays on splash', () {
    _expectOnlyAllowed(SessionFailure(Exception('x')), AppRoutes.splash);
  });

  test('signed out goes to login', () {
    _expectOnlyAllowed(const SessionSignedOut(), AppRoutes.login);
  });

  test('inactive goes to inactive page', () {
    _expectOnlyAllowed(const SessionInactive(), AppRoutes.inactive);
  });

  test('driver goes to shift', () {
    _expectOnlyAllowed(_ready(AppRole.driver), AppRoutes.shift);
  });

  test('director goes to summary', () {
    _expectOnlyAllowed(_ready(AppRole.director), AppRoutes.summary);
  });

  test('admin goes to summary', () {
    _expectOnlyAllowed(_ready(AppRole.admin), AppRoutes.summary);
  });
}
