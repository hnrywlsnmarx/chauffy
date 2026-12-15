import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/shift/shift_page.dart';

abstract final class AppRoutes {
  static const shift = '/';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.shift,
    routes: [
      GoRoute(
        path: AppRoutes.shift,
        builder: (context, state) => const ShiftPage(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
