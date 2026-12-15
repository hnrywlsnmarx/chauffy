import 'package:chauffy/app.dart';
import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/profile.dart';
import 'package:chauffy/features/auth/auth_providers.dart';
import 'package:chauffy/features/auth/inactive_page.dart';
import 'package:chauffy/features/auth/login_page.dart';
import 'package:chauffy/features/auth/session_state.dart';
import 'package:chauffy/features/auth/splash_page.dart';
import 'package:chauffy/features/shift/shift_page.dart';
import 'package:chauffy/features/summary/summary_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpApp(WidgetTester tester, SessionState session) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sessionStateProvider.overrideWithValue(session)],
      child: const ChauffyApp(),
    ),
  );
  await tester.pump();
}

SessionReady _ready(AppRole role) {
  return SessionReady(
    profile: Profile(id: 'u1', fullName: 'Tester', role: role, isActive: true),
    role: role,
  );
}

void main() {
  testWidgets('signed out user sees login', (tester) async {
    await _pumpApp(tester, const SessionSignedOut());
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('inactive user sees inactive page', (tester) async {
    await _pumpApp(tester, const SessionInactive());
    expect(find.byType(InactivePage), findsOneWidget);
  });

  testWidgets('loading shows splash', (tester) async {
    await _pumpApp(tester, const SessionLoading());
    expect(find.byType(SplashPage), findsOneWidget);
  });

  testWidgets('failure shows retry on splash', (tester) async {
    await _pumpApp(tester, SessionFailure(Exception('offline')));
    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('driver sees shift page', (tester) async {
    await _pumpApp(tester, _ready(AppRole.driver));
    expect(find.byType(ShiftPage), findsOneWidget);
    expect(find.text('Halo, Tester'), findsOneWidget);
  });

  testWidgets('director sees summary page', (tester) async {
    await _pumpApp(tester, _ready(AppRole.director));
    expect(find.byType(SummaryPage), findsOneWidget);
  });

  testWidgets('admin sees summary page', (tester) async {
    await _pumpApp(tester, _ready(AppRole.admin));
    expect(find.byType(SummaryPage), findsOneWidget);
  });
}
