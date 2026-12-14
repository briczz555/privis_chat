import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/screens/admin_users_screen.dart';
import '../../features/admin/presentation/screens/audit_logs_screen.dart';
import '../../features/auth/presentation/screens/change_password_screen.dart';
import '../../features/auth/presentation/screens/devices_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/health/presentation/screens/health_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/workspace/presentation/screens/workspace_detail_screen.dart';

/// Nama dan path route sebagai konstanta, supaya tidak ada string mentah.
abstract class AppRoutes {
  const AppRoutes._();

  static const splash = 'splash';
  static const splashPath = '/splash';

  static const login = 'login';
  static const loginPath = '/login';

  static const changePassword = 'change-password';
  static const changePasswordPath = '/change-password';

  static const home = 'home';
  static const homePath = '/';

  static const devices = 'devices';
  static const devicesPath = '/devices';

  static const workspaceDetail = 'workspace-detail';
  static const workspacePattern = '/workspaces/:id';
  static String workspaceDetailPath(String id) => '/workspaces/$id';

  static const adminUsers = 'admin-users';
  static const adminUsersPath = '/admin/users';

  static const adminAudit = 'admin-audit';
  static const adminAuditPath = '/admin/audit';

  static const health = 'health';
  static const healthPath = '/health';
}

/// Semua GoRoute aplikasi, dikelompokkan per fitur.
final List<GoRoute> appRoutes = List.unmodifiable([
  // ----- home -----
  GoRoute(
    path: AppRoutes.homePath,
    name: AppRoutes.home,
    builder: (context, state) => const HomeScreen(),
  ),

  // ----- health -----
  GoRoute(
    path: AppRoutes.healthPath,
    name: AppRoutes.health,
    builder: (context, state) => const HealthScreen(),
  ),

  // ----- auth -----
  GoRoute(
    path: AppRoutes.splashPath,
    name: AppRoutes.splash,
    builder: (context, state) => const SplashScreen(),
  ),
  GoRoute(
    path: AppRoutes.loginPath,
    name: AppRoutes.login,
    builder: (context, state) => const LoginScreen(),
  ),
  GoRoute(
    path: AppRoutes.changePasswordPath,
    name: AppRoutes.changePassword,
    builder: (context, state) => const ChangePasswordScreen(),
  ),
  GoRoute(
    path: AppRoutes.devicesPath,
    name: AppRoutes.devices,
    builder: (context, state) => const DevicesScreen(),
  ),

  // ----- workspace -----
  GoRoute(
    path: AppRoutes.workspacePattern,
    name: AppRoutes.workspaceDetail,
    builder: (context, state) => WorkspaceDetailScreen(
      workspaceId: state.pathParameters['id']!,
    ),
  ),

  // ----- admin -----
  GoRoute(
    path: AppRoutes.adminUsersPath,
    name: AppRoutes.adminUsers,
    builder: (context, state) => const AdminUsersScreen(),
  ),
  GoRoute(
    path: AppRoutes.adminAuditPath,
    name: AppRoutes.adminAudit,
    builder: (context, state) => const AuditLogsScreen(),
  ),
]);
