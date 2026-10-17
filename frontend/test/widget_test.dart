import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carbon_intelligence/app/app.dart';
import 'package:carbon_intelligence/app/routes.dart';
import 'package:carbon_intelligence/features/personal/presentation/pages/personal_dashboard_page.dart';
import 'package:carbon_intelligence/features/personal/providers/personal_dashboard_controller.dart';
import 'package:carbon_intelligence/features/personal/data/personal_api.dart';
import 'package:carbon_intelligence/features/personal/models/activity_model.dart';
import 'package:carbon_intelligence/features/personal/models/carbon_models.dart';

class FakePersonalApi extends PersonalApi {
  @override
  Future<TodayCarbonModel> getTodayCarbon() async {
    return TodayCarbonModel(
      date: DateTime.now(),
      totalEmissionsKg: 15.4,
      activityCount: 2,
    );
  }

  @override
  Future<HistoryCarbonModel> getCarbonHistory({int days = 7}) async {
    final now = DateTime.now();
    final points = List.generate(days, (i) {
      final d = now.subtract(Duration(days: days - 1 - i));
      return HistoryDataPointModel(
        date: '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
        emissionsKg: (i + 1) * 2.5,
      );
    });
    return HistoryCarbonModel(
      data: points,
      totalEmissionsKg: 35.0,
      days: days,
    );
  }

  @override
  Future<BreakdownCarbonModel> getCarbonBreakdown() async {
    return BreakdownCarbonModel(
      transportation: 10.0,
      electricity: 25.0,
      total: 35.0,
      percentages: {'transportation': 28.6, 'electricity': 71.4},
    );
  }

  @override
  Future<List<PersonalActivityModel>> getActivities({int limit = 50, int offset = 0}) async {
    return [
      PersonalActivityModel(
        id: 'act-1',
        userId: 'user-1',
        activityDate: DateTime.now(),
        category: 'transportation',
        activityType: 'car',
        amount: 25.0,
        unit: 'km',
        calculatedEmissionsKg: 4.25,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      PersonalActivityModel(
        id: 'act-2',
        userId: 'user-1',
        activityDate: DateTime.now(),
        category: 'electricity',
        activityType: 'grid_electricity',
        amount: 60.0,
        unit: 'kWh',
        calculatedEmissionsKg: 23.1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }

  @override
  Future<List<EmissionFactorModel>> getEmissionFactors() async {
    return [
      EmissionFactorModel(
        id: 'ef-1',
        category: 'transportation',
        activityType: 'car',
        unit: 'km',
        factor: 0.170,
        factorUnit: 'kg_co2e_per_km',
        source: 'DEFRA 2024',
        region: 'GLOBAL',
      ),
      EmissionFactorModel(
        id: 'ef-2',
        category: 'electricity',
        activityType: 'grid_electricity',
        unit: 'kWh',
        factor: 0.385,
        factorUnit: 'kg_co2e_per_kwh',
        source: 'EPA 2024',
        region: 'GLOBAL',
      ),
    ];
  }

  @override
  Future<PersonalActivityModel> createActivity({
    required DateTime activityDate,
    required String category,
    required String activityType,
    required double amount,
    required String unit,
    String? region,
    Map<String, dynamic>? metadata,
  }) async {
    return PersonalActivityModel(
      id: 'act-new',
      userId: 'user-1',
      activityDate: activityDate,
      category: category,
      activityType: activityType,
      amount: amount,
      unit: unit,
      calculatedEmissionsKg: amount * 0.17,
      activityMetadata: {'region': region ?? 'GLOBAL', 'scope': 'Scope 1'},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<PersonalActivityModel> updateActivity(
    String id, {
    DateTime? activityDate,
    String? activityType,
    double? amount,
    String? unit,
    String? region,
    Map<String, dynamic>? metadata,
  }) async {
    return PersonalActivityModel(
      id: id,
      userId: 'user-1',
      activityDate: activityDate ?? DateTime.now(),
      category: 'transportation',
      activityType: activityType ?? 'car',
      amount: amount ?? 10.0,
      unit: unit ?? 'km',
      calculatedEmissionsKg: (amount ?? 10.0) * 0.17,
      activityMetadata: {'region': region ?? 'GLOBAL', 'scope': 'Scope 1'},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> deleteActivity(String id) async {}
}

void main() {
  group('Carbon Intelligence Responsive Layout Tests', () {
    testWidgets('Renders properly on Desktop (1440x900)', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(child: CarbonIntelligenceApp()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('ENTERPRISE SUITE'), findsOneWidget);
      expect(find.text('Carbon Intelligence Platform'), findsOneWidget);
    });

    testWidgets('Renders properly on Tablet Landscape (1024x768)', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(child: CarbonIntelligenceApp()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('Renders properly on Mobile (390x844)', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(child: CarbonIntelligenceApp()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });
  });

  group('Personal Carbon Dashboard & Activity Tests', () {
    testWidgets('Renders Personal Dashboard with KPIs, chart, breakdown, and ledger', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            personalApiProvider.overrideWithValue(FakePersonalApi()),
          ],
          child: const MaterialApp(
            home: PersonalDashboardPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Good morning, Sarah'), findsOneWidget);
      expect(find.text('Total Emissions'), findsOneWidget);
      expect(find.text('Scope Breakdown'), findsOneWidget);
      expect(find.text('Emissions by Category'), findsOneWidget);
      expect(find.text('2030 Reduction Goal'), findsOneWidget);
      expect(find.text('Generate Report'), findsOneWidget);
    });

    testWidgets('Navigates through Carbon Intel tabs to Activity, Targets, Scenarios, Insights', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            personalApiProvider.overrideWithValue(FakePersonalApi()),
          ],
          child: const MaterialApp(
            home: PersonalDashboardPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap "Emissions" tab
      await tester.tap(find.text('Emissions').first);
      await tester.pumpAndSettle();
      expect(find.text('Apply Filters'), findsOneWidget);

      // Tap "Activity & Sources" tab
      await tester.tap(find.text('Activity & Sources').first);
      await tester.pumpAndSettle();
      expect(find.text('TOTAL CONSUMPTION'), findsOneWidget);
      expect(find.text('Import Activity Data'), findsOneWidget);

      // Tap "Targets" tab
      await tester.tap(find.text('Targets').first);
      await tester.pumpAndSettle();
      expect(find.text('Baseline Configuration'), findsOneWidget);
      expect(find.text('Download Target Report'), findsOneWidget);

      // Tap "Scenarios" tab
      await tester.tap(find.text('Scenarios').first);
      await tester.pumpAndSettle();
      expect(find.text('Configurable Reduction Levers'), findsOneWidget);
      expect(find.text('Scenario Impact Summary'), findsOneWidget);

      // Tap "Insights" tab
      await tester.tap(find.text('Insights').first);
      await tester.pumpAndSettle();
      expect(find.text('Emissions Hotspots'), findsOneWidget);
      expect(find.text('Recommended Opportunities'), findsOneWidget);
    });

    testWidgets('Renders Personal Dashboard on Mobile screen (390x844)', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            personalApiProvider.overrideWithValue(FakePersonalApi()),
          ],
          child: const MaterialApp(
            home: PersonalDashboardPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Good morning, Sarah'), findsOneWidget);
      expect(find.text('Total Emissions'), findsOneWidget);
      expect(find.text('Generate Report'), findsOneWidget);
    });
  });

  group('Navigation Flow Tests', () {
    testWidgets('Navigates to Enterprise Registration', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(child: CarbonIntelligenceApp()),
      );
      await tester.pumpAndSettle();

      appRouter.go('/register/enterprise');
      await tester.pumpAndSettle();

      expect(find.text('Administrator Account'), findsOneWidget);
    });

    testWidgets('Navigates to Personal Registration', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(child: CarbonIntelligenceApp()),
      );
      await tester.pumpAndSettle();

      appRouter.go('/register/personal');
      await tester.pumpAndSettle();

      expect(find.text('Create Personal Account'), findsOneWidget);
    });
  });
}
