import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/auth_repository.dart';

Future<void> signOut(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await ref.read(authRepositoryProvider).signOut();
  } on Exception {
    messenger?.showSnackBar(
      const SnackBar(content: Text('Gagal keluar. Coba lagi.')),
    );
  }
}

class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: 'Keluar',
      icon: const Icon(Icons.logout),
      onPressed: () => signOut(context, ref),
    );
  }
}
