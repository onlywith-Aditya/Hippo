import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/medicine_model.dart';
import '../screens/add_medicine_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/login_screen.dart';
import '../screens/medicine_details_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/profile_setup_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/schedule_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/splash_screen.dart';

/// AppRouter configures all navigation routes and transitions for Hippo app.
abstract class AppRouter {
  /// Authentication state flag used by redirect logic.
  /// Update this value or use [Listenable] with router refresh.
  static bool isLoggedIn = false;

  /// Global navigator key
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  /// GoRouter configuration
  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    redirect: (BuildContext context, GoRouterState state) {
      final loggedIn = isLoggedIn;
      final isAuthScreen = state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup' ||
          state.matchedLocation == '/profile-setup' ||
          state.matchedLocation == '/';

      // 1. If not logged in and trying to access protected routes (e.g. /dashboard)
      if (!loggedIn && !isAuthScreen) {
        return '/login';
      }

      // 2. If logged in and on login/splash
      if (loggedIn && isAuthScreen) {
        return '/dashboard';
      }

      return null;
    },
    routes: <RouteBase>[
      // 1. Splash Screen (Initial)
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),

      // 2. Login Screen (Fade Transition from Splash)
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      ),

      // 3. Signup Screen
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),

      // 4. Profile Setup Screen
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),

      // 5. Dashboard Screen (Slide from Right from Login)
      GoRoute(
        path: '/dashboard',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const DashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;
            var tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        ),
      ),

      // 6. Add Medicine Screen (Slide Up from Bottom from Dashboard)
      GoRoute(
        path: '/add-medicine',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: AddMedicineScreen(
            medicineToEdit: state.extra as MedicineModel?,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(0.0, 1.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;
            var tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        ),
      ),

      // 7. Medicine Details Screen (Slide from Right, pass medicineId param)
      GoRoute(
        path: '/medicine/:id',
        pageBuilder: (context, state) {
          final medicineId = state.pathParameters['id'] ?? '';
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: MedicineDetailsScreen(medicineId: medicineId),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              const curve = Curves.easeInOut;
              var tween =
                  Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
          );
        },
      ),

      // 8. Profile Screen
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),

      // 9. Reports Screen
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),

      // 10. Schedule Screen
      GoRoute(
        path: '/schedule',
        builder: (context, state) => const ScheduleScreen(),
      ),
    ],
  );
}
