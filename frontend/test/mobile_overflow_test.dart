import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:carbon_intelligence/features/auth/data/auth_api.dart';
import 'package:carbon_intelligence/features/auth/models/user_model.dart';
import 'package:carbon_intelligence/features/auth/presentation/controllers/auth_controller.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/pages/enterprise_dashboard_page.dart';
import 'package:carbon_intelligence/features/personal/data/personal_api.dart';
import 'package:carbon_intelligence/features/personal/presentation/pages/personal_dashboard_page.dart';
import 'package:carbon_intelligence/features/personal/providers/personal_dashboard_controller.dart';

import 'widget_test.dart' show FakePersonalApi;

class _UnauthenticatedAuthApi extends AuthApi {
  @override
  Future<UserModel?> getCurrentUser() async => null;
}

class _UnauthenticatedAuthController extends AuthController {
  _UnauthenticatedAuthController() : super(_UnauthenticatedAuthApi()) {
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

void main() {
  const widths = [360.0, 375.0, 412.0];
  const personalTabs = [
    'Overview',
    'Emissions',
    'Activity & Sources',
    'Targets',
    'Scenarios',
    'Financial Costs',
    'Insights',
    'Reports',
    'Settings',
  ];
  const enterpriseTabs = [
    'Overview & Accounting',
    'Data Ingestion',
    'Carbon Intelligence',
    'Decarbonization Strategy',
    'Emission Factors',
    'Hotspot Detection',
    'Financial Analysis',
    'Software Footprint',
  ];

  for (final width in widths) {
    testWidgets('Personal dashboard tabs fit at ${width.toInt()}px', (
      tester,
    ) async {
      final flutterErrors = <FlutterErrorDetails>[];
      _captureFlutterErrors(tester, flutterErrors);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [personalApiProvider.overrideWithValue(FakePersonalApi())],
          child: const MaterialApp(home: PersonalDashboardPage()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      _expectNoOverflow(
        tester,
        flutterErrors,
        'Personal Overview at ${width.toInt()}px',
      );

      for (final tab in personalTabs.skip(1)) {
        final label = switch (tab) {
          'Activity & Sources' => 'Activity',
          'Financial Costs' => 'Financials',
          _ => tab,
        };
        final item = find
            .descendant(
              of: find.byType(SingleChildScrollView).first,
              matching: find.text(label),
            )
            .first;
        await tester.ensureVisible(item);
        await tester.pump();
        await tester.tap(item);
        await tester.pump(const Duration(milliseconds: 300));
        _expectNoOverflow(
          tester,
          flutterErrors,
          'Personal $tab at ${width.toInt()}px',
        );
      }
    });

    testWidgets('Enterprise dashboard tabs fit at ${width.toInt()}px', (
      tester,
    ) async {
      final flutterErrors = <FlutterErrorDetails>[];
      _captureFlutterErrors(tester, flutterErrors);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authApiProvider.overrideWithValue(_UnauthenticatedAuthApi()),
            authControllerProvider.overrideWith(
              (ref) => _UnauthenticatedAuthController(),
            ),
          ],
          child: const MaterialApp(home: EnterpriseDashboardPage()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      _expectNoOverflow(
        tester,
        flutterErrors,
        'Enterprise Overview at ${width.toInt()}px',
      );

      for (final tab in enterpriseTabs.skip(1)) {
        final menuButton = find.ancestor(
          of: find.byTooltip('Open Navigation Drawer'),
          matching: find.byType(IconButton),
        );
        final onPressed = tester.widget<IconButton>(menuButton).onPressed;
        expect(onPressed, isNotNull);
        onPressed!();
        await tester.pump(const Duration(milliseconds: 300));
        final item = find
            .descendant(of: find.byType(Drawer).last, matching: find.text(tab))
            .last;
        await tester.ensureVisible(item);
        await tester.pump();
        final navItem = find
            .ancestor(of: item, matching: find.byType(InkWell))
            .first;
        tester.widget<InkWell>(navItem).onTap!();
        await tester.pump(const Duration(milliseconds: 300));
        _expectNoOverflow(
          tester,
          flutterErrors,
          'Enterprise $tab at ${width.toInt()}px',
        );
      }
    });
  }
}

void _captureFlutterErrors(
  WidgetTester tester,
  List<FlutterErrorDetails> errors,
) {
  final originalHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    errors.add(details);
    originalHandler?.call(details);
  };
  addTearDown(() => FlutterError.onError = originalHandler);
}

void _expectNoOverflow(
  WidgetTester tester,
  List<FlutterErrorDetails> flutterErrors,
  String screen,
) {
  final errors = List<FlutterErrorDetails>.of(flutterErrors);
  flutterErrors.clear();
  final exception = tester.takeException();
  expect(
    errors,
    isEmpty,
    reason:
        '$screen rendered with Flutter errors:\n'
        '${errors.map((error) => error.toString()).join('\n')}',
  );
  expect(exception, isNull, reason: '$screen rendered with an exception');
}
