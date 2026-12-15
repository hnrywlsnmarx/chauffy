import '../../l10n/app_localizations.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(AppLocalizations l10n, String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) {
    return l10n.emailRequired;
  }
  if (!_emailPattern.hasMatch(email)) {
    return l10n.emailInvalid;
  }
  return null;
}

String? validatePassword(AppLocalizations l10n, String? value) {
  if (value == null || value.isEmpty) {
    return l10n.passwordRequired;
  }
  return null;
}
