import 'package:go_router/go_router.dart';

import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/personal_signup_page.dart';
import '../features/auth/presentation/pages/enterprise_signup_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/personal/presentation/pages/personal_dashboard_page.dart';
import '../features/enterprise/presentation/pages/enterprise_dashboard_page.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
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
