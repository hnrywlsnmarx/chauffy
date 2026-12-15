import 'dart:async';

import 'package:chauffy/data/repositories/auth_repository.dart';
import 'package:chauffy/features/auth/login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
}) async {
  final repository = _FakeAuthRepository(error: error);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: LoginPage()),
    ),
  );
  return repository;
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  testWidgets('shows validation errors and does not call sign in', (
    tester,
  ) async {
    final repository = await _pumpLogin(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('submits trimmed email and shows mapped error', (tester) async {
    final repository = await _pumpLogin(
      tester,
      error: const AuthApiException(
        'Invalid login credentials',
        statusCode: '400',
        code: 'invalid_credentials',
      ),
    );

    await tester.enterText(_field('Email'), ' supir@test.com ');
    await tester.enterText(_field('Password'), 'salah');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(repository.calls, [(' supir@test.com ', 'salah')]);
    expect(find.text('Email atau password salah.'), findsOneWidget);
  });

  testWidgets('disables form while submitting', (tester) async {
    final repository = await _pumpLogin(tester);
    repository.pending = Completer<void>();

    await tester.enterText(_field('Email'), 'supir@test.com');
    await tester.enterText(_field('Password'), 'rahasia');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(repository.calls, hasLength(1));

    repository.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
  });

  testWidgets('toggles password visibility', (tester) async {
    await _pumpLogin(tester);

    EditableText passwordText() => tester.widget<EditableText>(
      find.descendant(
        of: _field('Password'),
        matching: find.byType(EditableText),
      ),
    );

    expect(passwordText().obscureText, isTrue);
    await tester.tap(find.byTooltip('Tampilkan password'));
    await tester.pump();
    expect(passwordText().obscureText, isFalse);
  });
}
