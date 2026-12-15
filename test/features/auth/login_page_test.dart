import 'dart:async';

import 'package:chauffy/core/l10n/locale_controller.dart';
import 'package:chauffy/data/repositories/auth_repository.dart';
import 'package:chauffy/features/auth/login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/localized_app.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.error});

  final Object? error;
  final calls = <(String, String)>[];
  Completer<void>? pending;

  @override
  String? get currentUserId => null;

  @override
  Stream<String?> userIdChanges() => Stream.value(null);

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls.add((email, password));
    if (pending case final completer?) {
      await completer.future;
    }
    if (error case final value?) {
      throw value;
    }
  }

  @override
  Future<void> signOut() async {}
}

Future<_FakeAuthRepository> _pumpLogin(
  WidgetTester tester, {
  Object? error,
  LocaleStore? store,
}) async {
  final repository = _FakeAuthRepository(error: error);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        localeStoreProvider.overrideWithValue(store ?? MemoryLocaleStore()),
      ],
      child: const LocalizedTestApp(home: LoginPage()),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Finder _field(String hint) => find.widgetWithText(TextFormField, hint);

Finder _button(String label) => find.widgetWithText(FilledButton, label);

Future<void> _switchTo(WidgetTester tester, String languageCode) async {
  await tester.tap(find.byKey(ValueKey('language-$languageCode')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows validation errors and does not call sign in', (
    tester,
  ) async {
    final repository = await _pumpLogin(tester);

    await tester.tap(_button(en.signInButton));
    await tester.pump();

    expect(find.text(en.emailRequired), findsOneWidget);
    expect(find.text(en.passwordRequired), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('submits email as typed and shows mapped error', (tester) async {
    final repository = await _pumpLogin(
      tester,
      error: const AuthApiException(
        'Invalid login credentials',
        statusCode: '400',
        code: 'invalid_credentials',
      ),
    );

    await tester.enterText(_field(en.emailHint), ' supir@test.com ');
    await tester.enterText(_field(en.passwordHint), 'salah');
    await tester.tap(_button(en.signInButton));
    await tester.pumpAndSettle();

    expect(repository.calls, [(' supir@test.com ', 'salah')]);
    expect(find.text(en.authErrorInvalidCredentials), findsOneWidget);
  });

  testWidgets('disables form while submitting', (tester) async {
    final repository = await _pumpLogin(tester);
    repository.pending = Completer<void>();

    await tester.enterText(_field(en.emailHint), 'supir@test.com');
    await tester.enterText(_field(en.passwordHint), 'rahasia');
    await tester.tap(_button(en.signInButton));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(repository.calls, hasLength(1));

    repository.pending!.complete();
    await tester.pumpAndSettle();
    expect(_button(en.signInButton), findsOneWidget);
  });

  testWidgets('toggles password visibility', (tester) async {
    await _pumpLogin(tester);

    EditableText passwordText() => tester.widget<EditableText>(
      find.descendant(
        of: _field(en.passwordHint),
        matching: find.byType(EditableText),
      ),
    );

    expect(passwordText().obscureText, isTrue);
    await tester.tap(find.byTooltip(en.showPassword));
    await tester.pump();
    expect(passwordText().obscureText, isFalse);
    expect(find.byTooltip(en.hidePassword), findsOneWidget);
  });

  testWidgets('is English by default and switches to Indonesian', (
    tester,
  ) async {
    final store = MemoryLocaleStore();
    await _pumpLogin(tester, store: store);

    expect(find.text(en.signInSubtitle), findsOneWidget);
    expect(_button(en.signInButton), findsOneWidget);

    await _switchTo(tester, 'id');

    expect(find.text(id.signInSubtitle), findsOneWidget);
    expect(_button(id.signInButton), findsOneWidget);
    expect(_field(id.passwordHint), findsOneWidget);
    expect(store.read(), 'id');

    await _switchTo(tester, 'en');

    expect(find.text(en.signInSubtitle), findsOneWidget);
    expect(store.read(), 'en');
  });

  testWidgets('starts in the stored language', (tester) async {
    await _pumpLogin(tester, store: MemoryLocaleStore('id'));

    expect(find.text(id.signInSubtitle), findsOneWidget);
    expect(
      find.text(id.forgotPasswordPrompt + id.contactAdmin),
      findsOneWidget,
    );
  });

  testWidgets('visible errors follow a language switch', (tester) async {
    await _pumpLogin(
      tester,
      error: const AuthApiException('x', statusCode: '429'),
    );

    await tester.tap(_button(en.signInButton));
    await tester.pump();
    expect(find.text(en.emailRequired), findsOneWidget);

    await _switchTo(tester, 'id');
    expect(find.text(id.emailRequired), findsOneWidget);
    expect(find.text(en.emailRequired), findsNothing);

    await tester.enterText(_field(id.emailHint), 'supir@test.com');
    await tester.enterText(_field(id.passwordHint), 'rahasia');
    await tester.tap(_button(id.signInButton));
    await tester.pumpAndSettle();
    expect(find.text(id.authErrorRateLimited), findsOneWidget);

    await _switchTo(tester, 'en');
    expect(find.text(en.authErrorRateLimited), findsOneWidget);
  });

  testWidgets('switches to Italian', (tester) async {
    final store = MemoryLocaleStore();
    await _pumpLogin(tester, store: store);

    await _switchTo(tester, 'it');

    expect(find.text(it.signInSubtitle), findsOneWidget);
    expect(_button(it.signInButton), findsOneWidget);
    expect(
      find.text(it.forgotPasswordPrompt + it.contactAdmin),
      findsOneWidget,
    );
    expect(store.read(), 'it');
  });
}
