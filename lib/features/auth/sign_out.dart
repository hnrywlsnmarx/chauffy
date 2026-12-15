import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/auth_repository.dart';
import '../../l10n/app_localizations.dart';

Future<void> signOut(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final message = AppLocalizations.of(context).signOutFailed;
  try {
    await ref.read(authRepositoryProvider).signOut();
  } on Exception {
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}
