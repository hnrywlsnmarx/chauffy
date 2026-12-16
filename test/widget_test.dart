import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/push/push_service.dart';
import 'package:chauffy/features/auth/inactive_page.dart';
import 'package:chauffy/features/auth/login_page.dart';
import 'package:chauffy/features/auth/session_state.dart';
import 'package:chauffy/features/auth/splash_page.dart';
import 'package:chauffy/features/shift/shift_page.dart';
import 'package:chauffy/features/summary/summary_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';
import 'support/localized_app.dart';

void main() {
  testWidgets('signed out user sees login', (tester) async {
    await AppHarness().pump(tester, const SessionSignedOut());
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('inactive user sees inactive page', (tester) async {
    await AppHarness().pump(tester, const SessionInactive());
    expect(find.byType(InactivePage), findsOneWidget);
    expect(find.text(en.inactiveTitle), findsOneWidget);
    expect(find.text(en.checkAgain), findsOneWidget);
  });

  testWidgets('loading shows splash without language switch', (tester) async {
    await AppHarness().pump(tester, const SessionLoading(), settle: false);
    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.byKey(const ValueKey('language-en')), findsNothing);
  });

  testWidgets('failure shows retry on splash', (tester) async {
    await AppHarness().pump(tester, SessionFailure(Exception('offline')));
    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.text(en.retry), findsOneWidget);
  });

  testWidgets('driver sees shift page ready for pick up', (tester) async {
    await AppHarness().pump(tester, readySession(AppRole.driver));
    await openTripLog(tester);
    expect(find.byType(ShiftPage), findsOneWidget);
    expect(find.byKey(const ValueKey('trip-ready')), findsOneWidget);
  });

  testWidgets('director sees summary page with pickup request', (tester) async {
    await AppHarness().pump(tester, readySession(AppRole.director));
    expect(find.byType(SummaryPage), findsOneWidget);
    expect(find.byKey(const ValueKey('request-idle')), findsOneWidget);
  });

  testWidgets('foreground push shows a snackbar and a notification', (
    tester,
  ) async {
    final harness = AppHarness();
    await harness.pump(tester, readySession(AppRole.driver));

    harness.pushMessages.add(
      const PushMessage(
        title: 'Pickup requested',
        body: 'Director requested a pickup at 13:00.',
        event: 'pickup_requested',
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Pickup requested\nDirector requested a pickup at 13:00.'),
      findsOneWidget,
    );
    expect(harness.notifier.shown.single.title, 'Pickup requested');
    expect(
      harness.notifier.shown.single.body,
      'Director requested a pickup at 13:00.',
    );
  });

  testWidgets('admin sees summary page without pickup request', (tester) async {
    await AppHarness().pump(tester, readySession(AppRole.admin));
    expect(find.byType(SummaryPage), findsOneWidget);
    expect(find.byKey(const ValueKey('request-idle')), findsNothing);
    expect(find.text(en.summaryComingSoon), findsOneWidget);
  });

  testWidgets('pages follow the stored language', (tester) async {
    await AppHarness(
      storedLanguage: 'id',
    ).pump(tester, readySession(AppRole.director));
    expect(find.text(id.summaryTitle), findsOneWidget);
    expect(find.text(id.requestPickupButton), findsOneWidget);
    expect(find.byTooltip(id.accountMenu), findsOneWidget);
  });

  testWidgets('inactive page can switch language', (tester) async {
    await AppHarness().pump(tester, const SessionInactive());

    await tester.tap(find.byKey(const ValueKey('language-id')));
    await tester.pumpAndSettle();

    expect(find.text(id.inactiveTitle), findsOneWidget);
    expect(find.text(id.checkAgain), findsOneWidget);
  });

  testWidgets('failure screen can switch language', (tester) async {
    await AppHarness().pump(tester, SessionFailure(Exception('offline')));

    await tester.tap(find.byKey(const ValueKey('language-it')));
    await tester.pumpAndSettle();

    expect(find.text(it.retry), findsOneWidget);
  });

  testWidgets('profile menu shows name, role, language and sign out', (
    tester,
  ) async {
    final harness = AppHarness();
    await harness.pump(tester, readySession(AppRole.driver));

    expect(find.text('BS'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile-menu')));
    await tester.pumpAndSettle();

    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text(en.roleDriver), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language-id')));
    await tester.pumpAndSettle();
    expect(find.text(id.roleDriver), findsOneWidget);
    expect(find.text(id.signOut), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-sign-out')));
    await tester.pumpAndSettle();

    expect(harness.auth.signOutCalls, 1);
    expect(find.text('Budi Santoso'), findsNothing);
    expect(find.text(id.attendanceReadyTitle), findsOneWidget);
  });

  testWidgets('signed-in language is synced to the profile', (tester) async {
    final harness = AppHarness(storedLanguage: 'it');
    await harness.pump(tester, readySession(AppRole.driver));
    expect(harness.profiles.languages, ['it']);

    await tester.tap(find.byKey(const ValueKey('profile-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-en')));
    await tester.pumpAndSettle();

    expect(harness.profiles.languages, ['it', 'en']);
  });

  testWidgets('signed-out language is not synced', (tester) async {
    final harness = AppHarness();
    await harness.pump(tester, const SessionSignedOut());
    await tester.tap(find.byKey(const ValueKey('language-id')));
    await tester.pumpAndSettle();
    expect(harness.profiles.languages, isEmpty);
  });
}
