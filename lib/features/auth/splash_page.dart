import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'auth_providers.dart';
import 'session_state.dart';
import 'sign_out.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionStateProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  AppAssets.driverIllustration,
                  height: 120,
                  excludeFromSemantics: true,
                ),
                const SizedBox(height: 32),
                switch (session) {
                  SessionFailure() => const _FailureView(),
                  _ => const CircularProgressIndicator(),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FailureView extends ConsumerWidget {
  const _FailureView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Gagal memuat data akun',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Periksa koneksi internet lalu coba lagi.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: () => reloadSession(ref),
          child: const Text('Coba lagi'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => signOut(context, ref),
          child: const Text('Keluar'),
        ),
      ],
    );
  }
}
