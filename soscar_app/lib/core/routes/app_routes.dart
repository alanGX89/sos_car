import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../shared/providers/auth_provider.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/role_selection_screen.dart';
import '../../features/auth/client/client_login_screen.dart';
import '../../features/auth/client/client_register_screen.dart';
import '../../features/auth/mechanic/mechanic_login_screen.dart';
import '../../features/auth/mechanic/mechanic_register_screen.dart';
import '../../features/client/home/client_home_screen.dart';
import '../../features/mechanic/home/mechanic_home_screen.dart';
import '../../features/tracking/client_tracking_screen.dart';
import '../../features/tracking/mechanic_tracking_screen.dart';

abstract class AppRoutes {
  static const splash          = '/';
  static const roleSelection   = '/role';
  static const clientLogin     = '/client/login';
  static const clientRegister  = '/client/register';
  static const clientHome      = '/client/home';
  static const clientTracking  = '/client/tracking';
  static const mechanicLogin   = '/mechanic/login';
  static const mechanicRegister = '/mechanic/register';
  static const mechanicHome    = '/mechanic/home';
  static const mechanicTracking = '/mechanic/tracking';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(path: AppRoutes.splash,          builder: (_, __) => const SplashScreen()),
    GoRoute(path: AppRoutes.roleSelection,    builder: (_, __) => const RoleSelectionScreen()),
    GoRoute(path: AppRoutes.clientLogin,      builder: (_, __) => const ClientLoginScreen()),
    GoRoute(path: AppRoutes.clientRegister,   builder: (_, __) => const ClientRegisterScreen()),
    GoRoute(path: AppRoutes.clientHome,       builder: (_, __) => const ClientHomeScreen()),
    GoRoute(
      path: AppRoutes.clientTracking,
      builder: (ctx, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return ClientTrackingScreen(
          requestId:  extra?['requestId']  ?? '',
          mechanicId: extra?['mechanicId'] ?? '',
        );
      },
    ),
    GoRoute(path: AppRoutes.mechanicLogin,    builder: (_, __) => const MechanicLoginScreen()),
    GoRoute(path: AppRoutes.mechanicRegister, builder: (_, __) => const MechanicRegisterScreen()),
    GoRoute(path: AppRoutes.mechanicHome,     builder: (_, __) => const MechanicHomeScreen()),
    GoRoute(
      path: AppRoutes.mechanicTracking,
      builder: (ctx, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return MechanicTrackingScreen(
          requestId: extra?['requestId'] ?? '',
          clientLat: extra?['clientLat'] ?? 0.0,
          clientLng: extra?['clientLng'] ?? 0.0,
        );
      },
    ),
  ],
);
