import 'dart:async';

import 'package:chauffy/app.dart';
import 'package:chauffy/core/l10n/locale_controller.dart';
import 'package:chauffy/data/location_service.dart';
import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/profile.dart';
import 'package:chauffy/data/push/foreground_notifier.dart';
import 'package:chauffy/data/push/push_service.dart';
import 'package:chauffy/data/repositories/attendance_repository.dart';
import 'package:chauffy/data/repositories/auth_repository.dart';
import 'package:chauffy/data/repositories/pickup_repository.dart';
import 'package:chauffy/data/repositories/profile_repository.dart';
import 'package:chauffy/data/repositories/settings_repository.dart';
import 'package:chauffy/data/repositories/shift_repository.dart';
import 'package:chauffy/features/auth/auth_providers.dart';
import 'package:chauffy/features/auth/push_sync.dart';
import 'package:chauffy/features/auth/session_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class AppHarness {
  AppHarness({
    FakeShiftRepository? shifts,
    FakePickupRepository? pickups,
    FakeLocationService? location,
    FakeSettingsRepository? settings,
    FakeAttendanceRepository? attendance,
    String? storedLanguage,
  }) : shifts = shifts ?? FakeShiftRepository(),
       settings = settings ?? FakeSettingsRepository(),
       attendance = attendance ?? FakeAttendanceRepository(),
       pickups = pickups ?? FakePickupRepository(),
       location = location ?? FakeLocationService(),
       localeStore = MemoryLocaleStore(storedLanguage);

  final FakeShiftRepository shifts;
  final FakePickupRepository pickups;
  final FakeLocationService location;
  final FakeSettingsRepository settings;
  final FakeAttendanceRepository attendance;
  final MemoryLocaleStore localeStore;
  final auth = FakeAuthRepository();
  final profiles = FakeProfileRepository();
  final pushMessages = StreamController<PushMessage>.broadcast();
  final notifier = FakeForegroundNotifier();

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
          settingsRepositoryProvider.overrideWithValue(settings),
          attendanceRepositoryProvider.overrideWithValue(attendance),
          foregroundPushProvider.overrideWith((ref) => pushMessages.stream),
          foregroundNotifierProvider.overrideWithValue(notifier),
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

class FakeForegroundNotifier implements ForegroundNotifier {
  final shown = <PushMessage>[];

  @override
  Future<void> show(PushMessage message) async => shown.add(message);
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

Future<void> openTripLog(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('nav-trip-log')));
  await tester.pumpAndSettle();
}
