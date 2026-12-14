import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

class PrivisChatApp extends ConsumerWidget {
  const PrivisChatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Memicu pemulihan sesi dari secure storage saat aplikasi dibuka.
    ref.watch(authControllerProvider);

    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
