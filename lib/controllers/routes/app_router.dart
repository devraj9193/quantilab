import 'package:go_router/go_router.dart';

import '../../dashboard_screen.dart';
import '../../screens/auth_screens/auth_screen.dart';
import '../../splash_screen.dart';
import '../../utils/app_config.dart';
import '../../utils/logged_in_member_local_storage.dart';

const myAppointments = {
  'ongoing': 0,
  'upcoming': 1,
  'completed': 2,
};

const correctiveActions = {
  'pending': 0,
  'completed': 1,
};

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final prefs = AppConfig().preferences;

    final bool isLoggedIn = prefs?.getBool(LoggedInMemberLocalStorage.isLogin) ?? false;

    final String location = state.uri.path;

    // ------------------------------------------------------------
    // SPLASH
    // ------------------------------------------------------------
    if (location == '/') {
      return null;
    }

    // ------------------------------------------------------------
    // LOGIN
    // ------------------------------------------------------------
    if (location == '/login') {
      if (isLoggedIn) {
        return '/my-appointments/ongoing';
      }

      return null;
    }

    // ------------------------------------------------------------
    // PROTECTED ROUTES
    // ------------------------------------------------------------
    final bool isProtectedRoute =
        location.startsWith('/my-appointments/') ||
            location.startsWith('/corrective-actions/') ||
            location == '/profile' ||
            location == '/contact-us' ||
            location == '/about-us';

    if (isProtectedRoute && !isLoggedIn) {
      return '/login';
    }

    return null;
  },
  routes: [
    // ============================================================
    // SPLASH
    // ============================================================

    GoRoute(
      path: '/',
      builder: (context, state) {
        return const SplashScreen();
      },
    ),

    // ============================================================
    // LOGIN
    // ============================================================

    GoRoute(
      path: '/login',
      builder: (context, state) {
        return const AuthScreen();
      },
    ),

    // ============================================================
    // MY APPOINTMENTS
    // ============================================================

    GoRoute(
      path: '/my-appointments/:tab',
      redirect: (context, state) {
        final tab = state.pathParameters['tab'];

        if (!myAppointments.containsKey(tab)) {
          return '/my-appointments/ongoing';
        }

        return null;
      },
      builder: (context, state) {
        final String tabName = state.pathParameters['tab'] ?? 'ongoing';

        final int tabIndex = myAppointments[tabName] ?? 0;

        return DashboardScreen(initialIndex: 0, tapIndex: tabIndex);
      },
    ),

    // ============================================================
    // CORRECTIVE ACTIONS
    // ============================================================

    GoRoute(
      path: '/corrective-actions/:tab',
      redirect: (context, state) {
        final tab = state.pathParameters['tab'];

        if (!correctiveActions.containsKey(tab)) {
          return '/corrective-actions/pending';
        }

        return null;
      },
      builder: (context, state) {
        final String tabName = state.pathParameters['tab'] ?? 'pending';

        final int tabIndex = correctiveActions[tabName] ?? 0;

        return DashboardScreen(initialIndex: 1, tapIndex: tabIndex);
      },
    ),

    // ============================================================
    // CONTACT US
    // ============================================================

    GoRoute(
      path: '/contact-us',
      builder: (context, state) {
        return const DashboardScreen(initialIndex: 2, tapIndex: 0);
      },
    ),

    // ============================================================
    // ABOUT US
    // ============================================================

    GoRoute(
      path: '/about-us',
      builder: (context, state) {
        return const DashboardScreen(initialIndex: 3, tapIndex: 0);
      },
    ),

    // ============================================================
    // PROFILE
    // ============================================================

    GoRoute(
      path: '/profile',
      builder: (context, state) {
        return const DashboardScreen(initialIndex: 4, tapIndex: 0);
      },
    ),
  ],
);
