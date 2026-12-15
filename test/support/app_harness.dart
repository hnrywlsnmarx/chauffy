import 'package:chauffy/app.dart';
import 'package:chauffy/core/l10n/locale_controller.dart';
import 'package:chauffy/data/location_service.dart';
import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/profile.dart';
import 'package:chauffy/data/repositories/auth_repository.dart';
import 'package:chauffy/data/repositories/pickup_repository.dart';
import 'package:chauffy/data/repositories/profile_repository.dart';
import 'package:chauffy/data/repositories/shift_repository.dart';
import 'package:chauffy/features/auth/auth_providers.dart';
import 'package:chauffy/features/auth/session_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class AppHarness {
  AppHarness({
    FakeShiftRepository? shifts,
    FakePickupRepository? pickups,
    FakeLocationService? location,
    String? storedLanguage,
  }) : shifts = shifts ?? FakeShiftRepository(),
       pickups = pickups ?? FakePickupRepository(),
       location = location ?? FakeLocationService(),
       localeStore = MemoryLocaleStore(storedLanguage);

  final FakeShiftRepository shifts;
  final FakePickupRepository pickups;
  final FakeLocationService location;
  final MemoryLocaleStore localeStore;
  final auth = FakeAuthRepository();
  final profiles = FakeProfileRepository();

  Future<void> pump(
    WidgetTester tester,
    SessionState session, {
    bool settle = true,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionStateProvider.overrideWithValue(session),
          localeStoreProvider.overrideWithValue(localeStore),
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(profiles),
          shiftRepositoryProvider.overrideWithValue(shifts),
          pickupRepositoryProvider.overrideWithValue(pickups),
          locationServiceProvider.overrideWithValue(location),
        ],
        child: const ChauffyApp(),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }
}

SessionReady readySession(AppRole role, {String id = 'user-1'}) {
  return SessionReady(
    profile: Profile(
      id: id,
      fullName: 'Budi Santoso',
      role: role,
      isActive: true,
    ),
    role: role,
  );
}
