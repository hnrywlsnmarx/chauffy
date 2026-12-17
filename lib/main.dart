import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/l10n/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'data/push/foreground_notifier.dart';
import 'core/preferences/ui_preferences.dart';
import 'data/push/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Env.ensureValid();
  LicenseRegistry.addLicense(_fontLicenses);
  final localeStore = await PreferencesLocaleStore.create();
  final uiPreferences = await SharedUiPreferences.create();
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseKey,
  );
  final push = await FirebasePushService.create();
  runApp(
    ProviderScope(
      overrides: [
        localeStoreProvider.overrideWithValue(localeStore),
        uiPreferencesProvider.overrideWithValue(uiPreferences),
        pushServiceProvider.overrideWithValue(push),
        foregroundNotifierProvider.overrideWithValue(
          Platform.isAndroid
              ? const AndroidForegroundNotifier()
              : const DisabledForegroundNotifier(),
        ),
      ],
      child: const ChauffyApp(),
    ),
  );
}

Stream<LicenseEntry> _fontLicenses() async* {
  final license = await rootBundle.loadString(AppAssets.poppinsLicense);
  yield LicenseEntryWithLineBreaks(const ['Poppins'], license);
}
