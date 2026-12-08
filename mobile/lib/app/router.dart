// Router configuration with role-based guards
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/auth/auth_state.dart';
import '../../features/map/map_screen.dart';
import '../../features/reports/report_wizard_screen.dart';
import '../../features/reports/my_reports_screen.dart';
import '../../features/reports/report_detail_screen.dart';
import '../../features/admin_triage/admin_verification_screen.dart';
import '../../features/assignments/supervisor_dispatch_screen.dart';
import '../../features/assignments/crew_tasks_screen.dart';
import '../../features/analytics/analytics_dashboard_screen.dart';
import '../../features/auth/login_screen.dart';

// Route paths
class AppRoutes {
  static const String login = '/login';
  static const String home = '/';
  static const String map = '/map';
  static const String reportWizard = '/report/new';
  static const String myReports = '/reports/mine';
  static const String reportDetail = '/reports/:id';
  static const String adminVerification = '/admin/verify';
  static const String supervisorDispatch = '/supervisor/dispatch';
  static const String crewTasks = '/crew/tasks';
  static const String analytics = '/analytics';
}

// Router provider - will be initialized with proper auth state
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);
  return _createRouter(ref, authState);
});

GoRouter _createRouter(WidgetRef ref, AuthState authState) {
  return GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isLoggingIn = state.matchedLocation == AppRoutes.login;
      final userRole = authState.user?.role;

      // If not logged in and not on login page, redirect to login
      if (!isLoggedIn && !isLoggingIn) {
        return AppRoutes.login;
      }

      // If logged in and on login page, redirect to home
      if (isLoggedIn && isLoggingIn) {
        return AppRoutes.home;
      }

      // Role-based route guards
      final location = state.matchedLocation;

      // Admin-only routes
      if (location.startsWith(AppRoutes.adminVerification) &&
          userRole != 'admin') {
        return AppRoutes.home;
      }

      // Supervisor/Admin routes
      if (location.startsWith(AppRoutes.supervisorDispatch) &&
          userRole != 'admin' &&
          userRole != 'supervisor') {
        return AppRoutes.home;
      }

      // Crew routes
      if (location.startsWith(AppRoutes.crewTasks) && userRole != 'crew') {
        return AppRoutes.home;
      }

      // Planner/Admin/Supervisor routes
      if (location.startsWith(AppRoutes.analytics) &&
          userRole != 'planner' &&
          userRole != 'admin' &&
          userRole != 'supervisor') {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // Login route (public)
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),

      // Home route (role-based redirect)
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const _RoleBasedHome(),
      ),

      // Map route (all authenticated users)
      GoRoute(
        path: AppRoutes.map,
        builder: (context, state) => const MapScreen(),
      ),

      // Citizen: Report wizard
      GoRoute(
        path: AppRoutes.reportWizard,
        builder: (context, state) => const ReportWizardScreen(),
      ),

      // Citizen: My reports
      GoRoute(
        path: AppRoutes.myReports,
        builder: (context, state) => const MyReportsScreen(),
      ),

      // All roles: Report detail
      GoRoute(
        path: AppRoutes.reportDetail,
        builder: (context, state) {
          final reportId = state.pathParameters['id']!;
          return ReportDetailScreen(reportId: reportId);
        },
      ),

      // Admin: Verification queue
      GoRoute(
        path: AppRoutes.adminVerification,
        builder: (context, state) => const AdminVerificationScreen(),
      ),

      // Supervisor: Dispatch
      GoRoute(
        path: AppRoutes.supervisorDispatch,
        builder: (context, state) => const SupervisorDispatchScreen(),
      ),

      // Crew: Tasks
      GoRoute(
        path: AppRoutes.crewTasks,
        builder: (context, state) => const CrewTasksScreen(),
      ),

      // Planner: Analytics
      GoRoute(
        path: AppRoutes.analytics,
        builder: (context, state) => const AnalyticsDashboardScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}

// Role-based home screen that redirects to appropriate dashboard
class _RoleBasedHome extends ConsumerWidget {
  const _RoleBasedHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    // Redirect based on role
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (user == null) {
        context.go(AppRoutes.login);
        return;
      }

      String targetRoute;
      switch (user.role) {
        case 'citizen':
          targetRoute = AppRoutes.map;
          break;
        case 'admin':
          targetRoute = AppRoutes.adminVerification;
          break;
        case 'supervisor':
          targetRoute = AppRoutes.supervisorDispatch;
          break;
        case 'crew':
          targetRoute = AppRoutes.crewTasks;
          break;
        case 'planner':
          targetRoute = AppRoutes.analytics;
          break;
        default:
          targetRoute = AppRoutes.map;
      }

      if (context.mounted) {
        context.go(targetRoute);
      }
    });

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Loading ${user?.role ?? 'dashboard'}...'),
          ],
        ),
      ),
    );
  }
}
