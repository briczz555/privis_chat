import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../session/session_bridge.dart';
import 'routes.dart';

part 'app_router.g.dart';

/// Instance GoRouter tunggal untuk seluruh aplikasi.
/// File ini hanya mengonsumsi `appRoutes` dari routes.dart — JANGAN
/// mendefinisikan GoRoute individual langsung di sini.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final bridge = ref.read(sessionBridgeProvider);

  return GoRouter(
    initialLocation: AppRoutes.splashPath,
    debugLogDiagnostics: !const bool.fromEnvironment('dart.vm.product'),
    refreshListenable: bridge,
    redirect: (context, state) {
      final path = state.matchedLocation;

      // Selama sesi dipulihkan, jangan pindahkan lokasi (deep link tetap aman).
      if (bridge.isInitializing) {
        return null;
      }

      if (!bridge.isAuthenticated) {
        return path == AppRoutes.loginPath ? null : AppRoutes.loginPath;
      }

      if (bridge.mustChangePassword) {
        return path == AppRoutes.changePasswordPath
            ? null
            : AppRoutes.changePasswordPath;
      }

      if (path == AppRoutes.loginPath ||
          path == AppRoutes.splashPath ||
          path == AppRoutes.changePasswordPath) {
        return AppRoutes.homePath;
      }

      if (path.startsWith('/admin') && !bridge.isAdmin) {
        return AppRoutes.homePath;
      }

      return null;
    },
    routes: appRoutes,
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Halaman tidak ditemukan: ${state.uri}'),
      ),
    ),
  );
}
