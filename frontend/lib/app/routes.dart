import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/personal_signup_page.dart';
import '../features/auth/presentation/pages/enterprise_signup_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/personal/presentation/pages/personal_dashboard_page.dart';
import '../features/personal/presentation/pages/ai_insights_page.dart';
import '../features/enterprise/presentation/pages/enterprise_dashboard_page.dart';

/// Public routes that do NOT require authentication.
const _publicRoutes = {'/login', '/register/personal', '/register/enterprise', '/forgot-password'};

/// Static app router instance for testing and direct navigation.
final appRouter = _buildRouter(null);

/// Creates the app router with an auth-redirect guard.
///
/// The [ref] is the Riverpod [ProviderContainer] / [Ref] so we can read
/// [authControllerProvider] inside the redirect callback.
GoRouter createAppRouter(WidgetRef? ref) => _buildRouter(ref);

GoRouter _buildRouter(WidgetRef? ref) {
  return GoRouter(
    initialLocation: '/login',
    // ── Auth guard ────────────────────────────────────────────────────────
    redirect: ref == null ? null : (context, state) {
      final authState   = ref.read(authControllerProvider);
      final isLoading   = authState.status == AuthStatus.initial ||
                          authState.status == AuthStatus.loading;
      final isAuthed    = authState.isAuthenticated;
      final location    = state.matchedLocation;
      final isPublic    = _publicRoutes.contains(location);

      // Still checking stored token — don't redirect yet
      if (isLoading) return null;

      // Unauthenticated → send to login (unless already there)
      if (!isAuthed && !isPublic) return '/login';

      // Already authenticated → skip login/register pages
      if (isAuthed && isPublic) {
        final user = authState.user;
        return user?.accountType.name == 'personal'
            ? '/personal/dashboard'
            : '/enterprise/dashboard';
      }

      return null; // no redirect needed
    },
    routes: [
      // ── Auth ────────────────────────────────────────────────────────────
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register/personal',
        builder: (context, state) => const PersonalSignupPage(),
      ),
      GoRoute(
        path: '/register/enterprise',
        builder: (context, state) => const EnterpriseSignupPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      // ── Personal ────────────────────────────────────────────────────────
      GoRoute(
        path: '/personal/dashboard',
        builder: (context, state) => const PersonalDashboardPage(),
      ),
      GoRoute(
        path: '/personal/insights',
        builder: (context, state) => const AiInsightsPage(),
      ),

      // ── Enterprise ──────────────────────────────────────────────────────
      GoRoute(
        path: '/enterprise/dashboard',
        builder: (context, state) => const EnterpriseDashboardPage(),
      ),
    ],
  );
}
