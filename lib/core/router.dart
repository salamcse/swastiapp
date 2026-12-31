import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/screens/doctor_register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/nurse_register_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/two_factor_screen.dart';
import '../features/doctor/screens/doctor_portal_screen.dart';
import '../features/doctor/screens/prescription_print_screen.dart';
import '../features/nurse/screens/nurse_portal_screen.dart';
import 'providers.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen(authControllerProvider, (previous, next) {
    if (previous?.status != next.status) refreshNotifier.notify();
  });

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      const publicLocations = [
        '/login',
        '/forgot-password',
        '/reset-password',
        '/doctor-register',
        '/nurse-register',
      ];

      if (auth.status == AuthStatus.unknown) {
        return loc == '/splash' ? null : '/splash';
      }
      if (auth.status == AuthStatus.authenticating) {
        return null;
      }
      if (auth.status == AuthStatus.twoFactorRequired) {
        return loc == '/two-factor' ? null : '/two-factor';
      }
      if (auth.status == AuthStatus.unauthenticated) {
        return publicLocations.contains(loc) ? null : '/login';
      }
      // AuthStatus.authenticated — route to the portal matching the account's role.
      final home = (auth.user?.isNurse ?? false) ? '/nurse' : '/doctor';
      if (loc == '/login' || loc == '/splash' || loc == '/two-factor') return home;
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/two-factor', builder: (context, state) => const TwoFactorScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
      GoRoute(path: '/doctor-register', builder: (context, state) => const DoctorRegisterScreen()),
      GoRoute(path: '/nurse-register', builder: (context, state) => const NurseRegisterScreen()),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => ResetPasswordScreen(
          token: state.uri.queryParameters['token'],
          email: state.uri.queryParameters['email'],
        ),
      ),
      GoRoute(
        path: '/doctor',
        builder: (context, state) {
          final tab = int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0;
          return DoctorPortalScreen(isRootHome: true, initialTab: tab);
        },
      ),
      GoRoute(
        path: '/doctor/prescriptions/:id/print',
        builder: (context, state) => PrescriptionPrintScreen(
          prescriptionId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(path: '/nurse', builder: (context, state) => const NursePortalScreen()),
    ],
  );
});
