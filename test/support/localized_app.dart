import 'package:chauffy/core/l10n/locale_controller.dart';
import 'package:chauffy/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final en = lookupAppLocalizations(const Locale('en'));
final id = lookupAppLocalizations(const Locale('id'));
final it = lookupAppLocalizations(const Locale('it'));

class LocalizedTestApp extends ConsumerWidget {
  const LocalizedTestApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      locale: ref.watch(localeControllerProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    );
  }
}
