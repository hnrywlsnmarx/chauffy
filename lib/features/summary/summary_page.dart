import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_providers.dart';
import '../auth/session_state.dart';
import '../auth/sign_out.dart';

class SummaryPage extends ConsumerWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionStateProvider);
    final name = session is SessionReady ? session.profile.fullName : '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan'),
        actions: const [SignOutButton()],
      ),
      body: Center(child: Text(name.isEmpty ? 'Ringkasan' : 'Halo, $name')),
    );
  }
}
