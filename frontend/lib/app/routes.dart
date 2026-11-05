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
        path == '/register' ||
        path == '/signup' ||
        path.startsWith('/register/') ||
        path == '/forgot-password';

    // 1. Unauthenticated users cannot access protected enterprise or personal routes
    if (!isAuthenticated && !isAuthRoute) {
      return '/login';
    }

    // 2. Authenticated users landing on LOGIN page redirect to appropriate platform dashboard.
    // Dedicated registration pages (/register, /register/personal, /register/enterprise)
    // are intentionally accessible so users can register new accounts without being kicked to dashboard.
    if (isAuthenticated && path == '/login') {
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
      path: '/register',
      redirect: (context, state) {
        final type = state.uri.queryParameters['type'];
        if (type == 'personal') {
          return '/register/personal';
        }
        return '/register/enterprise';
      },
    ),
    GoRoute(
      path: '/signup',
      redirect: (context, state) => '/register',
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
