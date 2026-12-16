import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/push/push_registrar.dart';
import '../../data/repositories/auth_repository.dart';
import '../../l10n/app_localizations.dart';

Future<void> signOut(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final message = AppLocalizations.of(context).signOutFailed;
  final registrar = ref.read(pushRegistrarProvider);
  final auth = ref.read(authRepositoryProvider);
  await registrar.stop().catchError((Object _) {});
  try {
    await auth.signOut();
  } on Exception {
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}
