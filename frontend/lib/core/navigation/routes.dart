import 'package:go_router/go_router.dart';

import '../../features/health/presentation/screens/health_screen.dart';

/// Nama dan path route sebagai konstanta, supaya tidak ada string mentah.
abstract class AppRoutes {
  const AppRoutes._();

  static const health = 'health';
  static const healthPath = '/';
}

/// Semua GoRoute aplikasi, dikelompokkan per fitur.
final List<GoRoute> appRoutes = List.unmodifiable([
  // ----- health -----
  GoRoute(
    path: AppRoutes.healthPath,
    name: AppRoutes.health,
    builder: (context, state) => const HealthScreen(),
  ),
]);
