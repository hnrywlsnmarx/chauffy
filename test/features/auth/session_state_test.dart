import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/profile.dart';
import 'package:chauffy/features/auth/session_state.dart';
import 'package:flutter_test/flutter_test.dart';

Profile _profile({AppRole? role = AppRole.driver, bool isActive = true}) {
  return Profile(id: 'u1', fullName: 'Test', role: role, isActive: isActive);
}

void main() {
  group('sessionFromProfile', () {
    test('missing profile is inactive', () {
      expect(sessionFromProfile(null), isA<SessionInactive>());
    });

    test('inactive profile is inactive', () {
      expect(
        sessionFromProfile(_profile(isActive: false)),
        isA<SessionInactive>(),
      );
    });

    test('active profile without valid role is inactive', () {
      expect(sessionFromProfile(_profile(role: null)), isA<SessionInactive>());
    });

    test('active profile with role is ready', () {
      final session = sessionFromProfile(_profile(role: AppRole.director));
      expect(session, isA<SessionReady>());
      expect((session as SessionReady).role, AppRole.director);
      expect(session.profile.id, 'u1');
    });
  });
}
