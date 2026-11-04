import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/storage/secure_storage.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/personal_signup_page.dart';
import '../features/auth/presentation/pages/enterprise_signup_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/personal/presentation/pages/personal_dashboard_page.dart';
import '../features/enterprise/presentation/pages/enterprise_dashboard_page.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (BuildContext context, GoRouterState state) {
    final isAuthenticated = CISecureStorage.instance.hasValidToken;
    final path = state.matchedLocation;

    final isAuthRoute = path == '/login' ||
        path == '/register/personal' ||
        path == '/register/enterprise' ||
        path == '/forgot-password';

    // 1. Unauthenticated users cannot access protected enterprise or personal routes
    if (!isAuthenticated && !isAuthRoute) {
      return '/login';
    }

    // 2. Authenticated users landing on auth pages redirect to appropriate platform dashboard
    if (isAuthenticated && isAuthRoute) {
      final accountType = CISecureStorage.instance.currentAccountType;
      if (accountType == 'enterprise') {
        return '/enterprise/dashboard';
      }
      return '/personal/dashboard';
    }

    return null;
  },
  routes: [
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
    GoRoute(
      path: '/personal/dashboard',
      builder: (context, state) => const PersonalDashboardPage(),
    ),
    GoRoute(
      path: '/enterprise/dashboard',
      builder: (context, state) => const EnterpriseDashboardPage(),
    ),
  ],
);
