import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/profile.dart';
import 'package:chauffy/data/repositories/profile_repository.dart';
import 'package:chauffy/features/auth/auth_providers.dart';
import 'package:chauffy/features/auth/profile_recheck.dart';
import 'package:chauffy/features/auth/session_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Profile _profile({AppRole? role = AppRole.driver, bool isActive = true}) {
  return Profile(id: 'u1', fullName: 'Test', role: role, isActive: isActive);
}

class _SequenceProfileRepository implements ProfileRepository {
  _SequenceProfileRepository(this.profile);

  Profile? profile;
  Object? nextError;
  int fetchCalls = 0;

  @override
  Future<Profile?> fetchById(String userId) async {
    fetchCalls++;
    final error = nextError;
    if (error != null) {
      throw error;
    }
    return profile;
  }

  @override
  Future<void> setLanguage(String languageCode) async {}
}

Future<ProviderContainer> _readyContainer(
  _SequenceProfileRepository repository,
) async {
  final container = ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWith((ref) => Stream.value('u1')),
      profileRepositoryProvider.overrideWithValue(repository),
    ],
  );
  addTearDown(container.dispose);
  container.listen(sessionStateProvider, (_, _) {});
  await container.read(currentProfileProvider.future);
  return container;
}

Future<SessionState> _settledSession(ProviderContainer container) async {
  await container.read(currentProfileProvider.future);
  return container.read(sessionStateProvider);
}

void main() {
  group('profileAccessChanged', () {
    test('same access is unchanged', () {
      expect(profileAccessChanged(_profile(), _profile()), isFalse);
    });

    test('deactivation is a change', () {
      expect(
        profileAccessChanged(_profile(), _profile(isActive: false)),
        isTrue,
      );
    });

    test('role change is a change', () {
      expect(
        profileAccessChanged(_profile(), _profile(role: AppRole.director)),
        isTrue,
      );
    });

    test('missing profile is a change', () {
      expect(profileAccessChanged(_profile(), null), isTrue);
    });
  });

  group('profileRecheckProvider', () {
    test('deactivated user moves to inactive session', () async {
      final repository = _SequenceProfileRepository(_profile());
      final container = await _readyContainer(repository);
      expect(container.read(sessionStateProvider), isA<SessionReady>());

      repository.profile = _profile(isActive: false);
      await container.read(profileRecheckProvider)();

      expect(await _settledSession(container), isA<SessionInactive>());
    });

    test('reactivated user moves to ready session', () async {
      final repository = _SequenceProfileRepository(_profile(isActive: false));
      final container = await _readyContainer(repository);
      expect(container.read(sessionStateProvider), isA<SessionInactive>());

      repository.profile = _profile();
      await container.read(profileRecheckProvider)();

      expect(await _settledSession(container), isA<SessionReady>());
    });

    test('unchanged access keeps session without reload', () async {
      final repository = _SequenceProfileRepository(_profile());
      final container = await _readyContainer(repository);

      await container.read(profileRecheckProvider)();

      expect(repository.fetchCalls, 2);
      expect(
        container.read(currentProfileProvider),
        isA<AsyncData<Profile?>>(),
      );
      expect(container.read(sessionStateProvider), isA<SessionReady>());
    });

    test('fetch failure keeps current session', () async {
      final repository = _SequenceProfileRepository(_profile());
      final container = await _readyContainer(repository);

      repository.nextError = Exception('offline');
      await container.read(profileRecheckProvider)();

      expect(
        container.read(currentProfileProvider),
        isA<AsyncData<Profile?>>(),
      );
      expect(container.read(sessionStateProvider), isA<SessionReady>());
    });
  });
}
