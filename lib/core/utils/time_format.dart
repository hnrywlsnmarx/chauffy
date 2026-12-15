import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

String formatClock(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.Hm(locale).format(time.toLocal());
}

String formatElapsed(AppLocalizations l10n, Duration elapsed) {
  final safe = elapsed.isNegative ? Duration.zero : elapsed;
  return l10n.tripElapsed(safe.inHours, safe.inMinutes.remainder(60));
}
