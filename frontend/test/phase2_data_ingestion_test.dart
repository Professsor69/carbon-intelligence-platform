import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carbon_intelligence/features/enterprise/models/activity_record_model.dart';
import 'package:carbon_intelligence/features/enterprise/models/import_batch_model.dart';
import 'package:carbon_intelligence/features/enterprise/models/emission_factor_model.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/views/data_ingestion_tab_view.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/views/emission_factors_tab_view.dart';
import 'package:carbon_intelligence/features/enterprise/providers/enterprise_activities_controller.dart';
import 'package:carbon_intelligence/features/enterprise/providers/enterprise_factors_controller.dart';

class MockEnterpriseActivitiesController extends EnterpriseActivitiesController {
  MockEnterpriseActivitiesController(EnterpriseActivitiesState initialState) : super() {
    state = initialState;
  }
  @override
  Future<void> loadActivities(String orgId) async {}
  @override
  Future<void> loadBatches(String orgId) async {}
}

class MockEnterpriseFactorsController extends EnterpriseFactorsController {
  MockEnterpriseFactorsController(EnterpriseFactorsState initialState) : super() {
    state = initialState;
  }
  @override
  Future<void> loadFactors() async {}
}

void main() {
  group('Phase 2 Data Ingestion - Models & Normalization', () {
    test('ActivityRecordModel parses normalized quantity and unit correctly', () {
      final json = {
        'id': 'act-123',
        'organization_id': 'org-test-1',
        'unit_id': 'facility-alpha',
        'organization_unit_name': 'Mumbai HQ',
        'category': 'ELECTRICITY',
        'activity_date': '2026-03-01',
        'reporting_period': '2026-03',
        'quantity': 15000.0,
        'unit': 'kWh',
        'normalized_quantity': 15000.0,
        'normalized_unit': 'kWh',
        'source_supplier': 'Tata Power',
        'data_source': 'CSV_IMPORT',
        'review_status': 'PENDING_REVIEW',
      };

      final model = ActivityRecordModel.fromJson(json);
      expect(model.id, 'act-123');
      expect(model.organizationId, 'org-test-1');
      expect(model.category, 'ELECTRICITY');
      expect(model.quantity, 15000.0);
      expect(model.unit, 'kWh');
      expect(model.normalizedQuantity, 15000.0);
      expect(model.normalizedUnit, 'kWh');
      expect(model.sourceSupplier, 'Tata Power');
      expect(model.reviewStatus, 'PENDING_REVIEW');
    });

    test('ImportUploadResponse parses headers and preview rows', () {
      final json = {
        'batch_id': 'batch-xyz',
        'file_name': 'fleet_fuel.csv',
        'file_type': 'CSV',
        'total_rows': 25,
        'headers': ['Date', 'Category', 'Volume', 'Units', 'Supplier'],
        'preview_rows': [
          {'Date': '2026-01-15', 'Category': 'diesel', 'Volume': '200', 'Units': 'liters'},
        ],
        'suggested_mapping': {
          'activity_date': 'Date',
          'category': 'Category',
          'quantity': 'Volume',
          'unit': 'Units',
          'source_supplier': 'Supplier',
        },
      };

      final upload = ImportUploadResponse.fromJson(json);
      expect(upload.batchId, 'batch-xyz');
      expect(upload.totalRows, 25);
      expect(upload.headers.length, 5);
      expect(upload.suggestedMapping['activity_date'], 'Date');
      expect(upload.suggestedMapping['unit'], 'Units');
    });

    test('EmissionFactorModel parses authoritative factor and gas coverage', () {
      final json = {
        'id': 'ef-cea-in',
        'name': 'India CEA National Grid Electricity Baseline',
        'category': 'ELECTRICITY',
        'geography': 'IN',
        'applicable_activity': 'Grid Electricity Consumption',
        'unit': 'kWh',
        'co2e_factor': 0.7132,
        'factor_unit': 'kg_co2e_per_kwh',
        'gas_coverage': {'CO2': true, 'CH4': false, 'N2O': false},
        'source_organization': 'Central Electricity Authority (CEA) India',
        'publication_year': 2024,
        'version': '19.0',
        'is_current_version': true,
        'approval_status': 'APPROVED',
      };

      final ef = EmissionFactorModel.fromJson(json);
      expect(ef.id, 'ef-cea-in');
      expect(ef.geography, 'IN');
      expect(ef.co2eFactor, 0.7132);
      expect(ef.version, '19.0');
      expect(ef.gasCoverage['CO2'], true);
      expect(ef.isCurrentVersion, true);
    });
  });

  group('Phase 2 UI Views - Ingestion & Factor Registry', () {
    testWidgets('DataIngestionTabView displays header, action buttons, and filter chips',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final initialActivitiesState = EnterpriseActivitiesState(
        isLoading: false,
        activities: [
          ActivityRecordModel(
            id: 'act-1',
            organizationId: 'org-test',
            category: 'ELECTRICITY',
            activityDate: '2026-03-01',
            quantity: 12000.0,
            unit: 'kWh',
            normalizedQuantity: 12000.0,
            normalizedUnit: 'kWh',
            sourceSupplier: 'Tata Power',
            reviewStatus: 'VERIFIED',
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            enterpriseActivitiesControllerProvider.overrideWith(
              (ref) => MockEnterpriseActivitiesController(initialActivitiesState),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: DataIngestionTabView(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Operational Activity Ingestion'), findsOneWidget);
      expect(find.byKey(const Key('btn_manual_activity_entry')), findsOneWidget);
      expect(find.byKey(const Key('btn_data_import_wizard')), findsOneWidget);
      expect(find.byKey(const Key('btn_import_history')), findsOneWidget);

      // Verify category filter chips
      expect(find.text('All Categories'), findsOneWidget);
      expect(find.text('Electricity'), findsOneWidget);
      expect(find.text('Stationary Fuel'), findsOneWidget);
      expect(find.text('Business Travel'), findsOneWidget);

      // Verify table content rendered
      expect(find.text('Tata Power'), findsOneWidget);
      expect(find.text('VERIFIED'), findsOneWidget);
    });

    testWidgets('Manual Activity Entry dialog opens on button click',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final initialActivitiesState = const EnterpriseActivitiesState(
        isLoading: false,
        activities: [],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            enterpriseActivitiesControllerProvider.overrideWith(
              (ref) => MockEnterpriseActivitiesController(initialActivitiesState),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: DataIngestionTabView(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_manual_activity_entry')));
      await tester.pumpAndSettle();

      expect(find.text('Record Manual Activity'), findsOneWidget);
      expect(find.text('Activity Category'), findsOneWidget);
      expect(find.text('Record Activity'), findsOneWidget);
    });

    testWidgets('EmissionFactorsTabView displays registry header, KPI cards, and filter controls',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final initialFactorsState = EnterpriseFactorsState(
        isLoading: false,
        factors: [
          EmissionFactorModel(
            id: 'ef-cea',
            name: 'India CEA Grid Factor',
            category: 'ELECTRICITY',
            geography: 'IN',
            applicableActivity: 'Grid Electricity',
            unit: 'kWh',
            co2eFactor: 0.7132,
            factorUnit: 'kg_co2e_per_kwh',
            sourceOrganization: 'India CEA',
            publicationYear: 2024,
            version: '19.0',
            approvalStatus: 'APPROVED',
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            enterpriseFactorsControllerProvider.overrideWith(
              (ref) => MockEnterpriseFactorsController(initialFactorsState),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: EmissionFactorsTabView(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Authoritative Emission Factor Registry'), findsOneWidget);
      expect(find.byKey(const Key('btn_add_custom_factor')), findsOneWidget);
      expect(find.text('India (CEA)'), findsOneWidget);
      expect(find.text('United Kingdom (DEFRA)'), findsOneWidget);
      expect(find.text('United States (EPA eGRID)'), findsOneWidget);

      // Verify table row rendered
      expect(find.text('India CEA Grid Factor'), findsOneWidget);
      expect(find.text('v19.0'), findsOneWidget);
    });
  });
}
