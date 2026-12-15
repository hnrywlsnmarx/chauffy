import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Env.ensureValid();
  LicenseRegistry.addLicense(_fontLicenses);
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseKey,
  );
  runApp(const ProviderScope(child: ChauffyApp()));
}

Stream<LicenseEntry> _fontLicenses() async* {
  final license = await rootBundle.loadString(AppAssets.poppinsLicense);
  yield LicenseEntryWithLineBreaks(const ['Poppins'], license);
}
