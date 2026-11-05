import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carbon_intelligence/app/routes.dart';
import 'package:carbon_intelligence/core/storage/secure_storage.dart';
import 'package:carbon_intelligence/features/auth/presentation/pages/login_page.dart';
import 'package:carbon_intelligence/features/auth/presentation/pages/enterprise_signup_page.dart';
import 'package:carbon_intelligence/features/auth/presentation/pages/forgot_password_page.dart';

void main() {
  setUp(() async {
    await CISecureStorage.instance.clearAll();
  });

  group('Phase 1 Enterprise Foundation - Security & Auth Guards', () {
    testWidgets('Unauthenticated user navigating to /enterprise/dashboard is redirected to /login',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: appRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Attempt navigation to protected enterprise dashboard while unauthenticated
      appRouter.go('/enterprise/dashboard');
      await tester.pumpAndSettle();

      // Verify user is blocked and redirected to Login
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('Unauthenticated user navigating to /personal/dashboard is redirected to /login',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: appRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      appRouter.go('/personal/dashboard');
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('Demo Platform Access button is completely removed from LoginPage',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify that no demo bypass buttons exist
      expect(find.text('Explore Enterprise Demo (Acme Corp)'), findsNothing);
      expect(find.text('Explore Personal Demo Platform'), findsNothing);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
    });

    testWidgets('Enterprise Signup Page renders company hierarchy and onboarding inputs',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EnterpriseSignupPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Administrator Account'), findsOneWidget);
      expect(find.text('Your primary enterprise administrator credentials.'), findsOneWidget);
      expect(find.text('Continue to Step 2'), findsOneWidget);
    });

    testWidgets('Password Recovery Page renders input and back to login navigation',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ForgotPasswordPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reset Password'), findsOneWidget);
      expect(find.text('Send Reset Link'), findsOneWidget);
      expect(find.text('Back to sign in'), findsOneWidget);
    });
  });
}
