import '../../data/models/app_role.dart';
import '../../data/models/profile.dart';

sealed class SessionState {
  const SessionState();
}

final class SessionLoading extends SessionState {
  const SessionLoading();
}

final class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

final class SessionInactive extends SessionState {
  const SessionInactive();
}

final class SessionFailure extends SessionState {
  const SessionFailure(this.error);

  final Object error;
}

final class SessionReady extends SessionState {
  const SessionReady({required this.profile, required this.role});

  final Profile profile;
  final AppRole role;
}

SessionState sessionFromProfile(Profile? profile) {
  final role = profile?.role;
  if (profile == null || !profile.isActive || role == null) {
    return const SessionInactive();
  }
  return SessionReady(profile: profile, role: role);
}
