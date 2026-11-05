import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:carbon_intelligence/features/enterprise/models/emissions_ledger_model.dart';
import 'package:carbon_intelligence/features/enterprise/data/enterprise_accounting_api.dart';
import 'package:carbon_intelligence/features/enterprise/providers/enterprise_accounting_controller.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/views/carbon_accounting_tab_view.dart';
import 'package:carbon_intelligence/features/auth/presentation/controllers/auth_controller.dart';
import 'package:carbon_intelligence/features/auth/models/user_model.dart';
import 'package:carbon_intelligence/features/auth/data/auth_api.dart';

class MockEnterpriseAccountingController extends EnterpriseAccountingController {
  MockEnterpriseAccountingController(EnterpriseAccountingState initialState)
      : super(EnterpriseAccountingApi()) {
    state = initialState;
  }

  @override
  Future<void> loadDashboardData(String orgId) async {
    // Keep mocked state
  }
}

class MockAuthController extends AuthController {
  MockAuthController(AuthState initialState) : super(AuthApi()) {
    state = initialState;
  }
}

void main() {
  group('Phase 3 Carbon Accounting — Models & Provenance', () {
    test('EmissionsLedgerEntryModel parses correctly with complete provenance', () {
      final json = {
        'id': 'ledger-entry-001',
        'organization_id': 'org-alpha',
        'unit_id': 'unit-plant-1',
        'activity_record_id': 'act-diesel-100',
        'scope': 'SCOPE_1',
        'category': 'STATIONARY_COMBUSTION',
        'subcategory': 'diesel',
        'original_quantity': 1000.0,
        'original_unit': 'liters',
        'normalized_quantity': 1000.0,
        'normalized_unit': 'liters',
        'emission_factor_id': 'factor-defra-diesel',
        'emission_factor_version': '2024.1',
        'emission_factor_value': 2.68697,
        'factor_source': 'UK Government DEFRA (2024)',
        'factor_geography': 'GB',
        'gwp_version': 'AR6',
        'co2_kg': 2651.0,
        'ch4_kg': 0.0005,
        'n2o_kg': 0.035,
        'gas_emissions': {
          'CO2': {'mass_kg': 2651.0, 'gwp': 1.0, 'co2e_kg': 2651.0},
          'N2O': {'mass_kg': 0.00012, 'gwp': 273.0, 'co2e_kg': 35.0},
        },
        'emissions_kg_co2e': 2686.97,
        'emissions_tco2e': 2.68697,
        'calculation_method': 'DETERMINISTIC_FACTOR',
        'reporting_period': '2026-03',
        'activity_date': '2026-03-15',
        'is_verified': true,
        'is_official_inventory': true,
        'is_superseded': false,
        'superseded_by_id': null,
        'recalculation_reason': null,
        'calculation_provenance': {
          'formula': 'normalized_quantity * factor_val',
          'gwp_version': 'AR6',
          'factor_details': {
            'id': 'factor-defra-diesel',
            'name': 'Diesel Fuel (DEFRA)',
            'version': '2024.1',
            'factor_value': 2.68697,
            'factor_unit': 'kg_co2e_per_liter',
            'source': 'DEFRA 2024',
            'geography': 'GB',
          },
          'original_inputs': {'quantity': 1000.0, 'unit': 'liters'},
          'normalized_inputs': {'quantity': 1000.0, 'unit': 'liters'},
        },
      };

      final entry = EmissionsLedgerEntryModel.fromJson(json);
      expect(entry.id, 'ledger-entry-001');
      expect(entry.scope, 'SCOPE_1');
      expect(entry.category, 'STATIONARY_COMBUSTION');
      expect(entry.originalQuantity, 1000.0);
      expect(entry.originalUnit, 'liters');
      expect(entry.emissionFactorValue, 2.68697);
      expect(entry.emissionsTco2e, 2.68697);
      expect(entry.isOfficialInventory, true);
      expect(entry.isSuperseded, false);
      expect(entry.calculationProvenance!['formula'], 'normalized_quantity * factor_val');
      expect(entry.gasEmissions!['CO2']['co2e_kg'], 2651.0);
    });

    test('EmissionsSummaryModel parses Scope 1, 2, 3 and consolidation method', () {
      final json = {
        'organization_id': 'org-alpha',
        'reporting_period': '2026-03',
        'consolidation_method': 'EQUITY_SHARE',
        'total_emissions_location_tco2e': 12.50,
        'total_emissions_market_tco2e': 5.34,
        'scope1_tco2e': 2.687,
        'scope2_location_tco2e': 7.160,
        'scope2_market_tco2e': 0.0,
        'scope3_tco2e': 2.653,
        'scope1_breakdown': {'STATIONARY_COMBUSTION': 2.687},
        'scope2_location_breakdown': {'PURCHASED_ELECTRICITY': 7.160},
        'scope3_breakdown': {
          'PURCHASED_GOODS': 1.5,
          'EMPLOYEE_COMMUTING': 0.8,
          'WASTE_GENERATED': 0.353,
        },
        'calculated_at': '2026-03-31T12:00:00Z',
      };

      final summary = EmissionsSummaryModel.fromJson(json);
      expect(summary.organizationId, 'org-alpha');
      expect(summary.consolidationMethod, 'EQUITY_SHARE');
      expect(summary.totalEmissionsLocationTco2e, 12.50);
      expect(summary.totalEmissionsMarketTco2e, 5.34);
      expect(summary.scope2LocationTco2e, 7.160);
      expect(summary.scope2MarketTco2e, 0.0);
      expect(summary.scope3Breakdown['PURCHASED_GOODS'], 1.5);
    });

    test('Scope2ComparisonModel parses dual reporting variance and instruments', () {
      final json = {
        'reporting_period': '2026-03',
        'organization_id': 'org-alpha',
        'location_based_tco2e': 7.160,
        'market_based_tco2e': 0.0,
        'variance_tco2e': 7.160,
        'variance_percentage': 100.0,
        'instruments_used': ['PPA_SOLAR', 'REC_WIND'],
        'market_instruments_count': 2,
        'methodology_notes': '100% renewable electricity contracts verified.',
      };

      final comp = Scope2ComparisonModel.fromJson(json);
      expect(comp.locationBasedTco2e, 7.160);
      expect(comp.marketBasedTco2e, 0.0);
      expect(comp.varianceTco2e, 7.160);
      expect(comp.variancePercentage, 100.0);
      expect(comp.instrumentsUsed.contains('PPA_SOLAR'), true);
    });
  });

  group('Phase 3 Carbon Accounting — UI Rendering & Interactions', () {
    testWidgets('CarbonAccountingTabView renders KPI cards, Scope 2 comparison and ledger', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockSummary = EmissionsSummaryModel(
        organizationId: 'org-test-123',
        reportingPeriod: '2026-03',
        consolidationMethod: 'OPERATIONAL_CONTROL',
        totalEmissionsLocationTco2e: 12.50,
        totalEmissionsMarketTco2e: 5.34,
        scope1Tco2e: 2.687,
        scope2LocationTco2e: 7.160,
        scope2MarketTco2e: 0.0,
        scope3Tco2e: 2.653,
        scope1Breakdown: {'STATIONARY_COMBUSTION': 2.687},
        scope2LocationBreakdown: {'PURCHASED_ELECTRICITY': 7.160},
        scope3Breakdown: {'PURCHASED_GOODS': 1.5, 'EMPLOYEE_COMMUTING': 0.8},
        calculatedAt: '2026-03-31T12:00:00Z',
      );

      final mockScope2 = Scope2ComparisonModel(
        reportingPeriod: '2026-03',
        organizationId: 'org-test-123',
        locationBasedTco2e: 7.160,
        marketBasedTco2e: 0.0,
        varianceTco2e: 7.160,
        variancePercentage: 100.0,
        instrumentsUsed: ['PPA_SOLAR'],
        marketInstrumentsCount: 1,
        methodologyNotes: 'Renewable PPA contract applied',
      );

      final mockEntry = EmissionsLedgerEntryModel(
        id: 'entry-xyz',
        organizationId: 'org-test-123',
        scope: 'SCOPE_1',
        category: 'STATIONARY_COMBUSTION',
        subcategory: 'diesel',
        originalQuantity: 1000.0,
        originalUnit: 'liters',
        normalizedQuantity: 1000.0,
        normalizedUnit: 'liters',
        emissionFactorId: 'factor-defra',
        emissionFactorVersion: '2024.1',
        emissionFactorValue: 2.68697,
        factorSource: 'DEFRA 2024',
        factorGeography: 'GB',
        gwpVersion: 'AR6',
        emissionsKgCo2e: 2686.97,
        emissionsTco2e: 2.687,
        calculationMethod: 'DETERMINISTIC_FACTOR',
        reportingPeriod: '2026-03',
        isVerified: true,
        isOfficialInventory: true,
        isSuperseded: false,
      );

      final initialState = EnterpriseAccountingState(
        isLoading: false,
        summary: mockSummary,
        scope2Comparison: mockScope2,
        ledgerEntries: [mockEntry],
        selectedPeriod: '2026-03',
        selectedConsolidation: 'OPERATIONAL_CONTROL',
      );

      final mockUser = UserModel(
        id: 'user-1',
        email: 'manager@enterprise.com',
        fullName: 'Sustainability Officer',
        accountType: AccountType.enterprise,
        isVerified: true,
        memberships: [
          OrgMembershipModel(
            organizationId: 'org-test-123',
            organizationName: 'Global Green Corp',
            role: 'SUSTAINABILITY_MANAGER',
          ),
        ],
      );

      final initialAuthState = AuthState(
        status: AuthStatus.authenticated,
        user: mockUser,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith((ref) => MockAuthController(initialAuthState)),
            enterpriseAccountingControllerProvider.overrideWith(
              (ref) => MockEnterpriseAccountingController(initialState),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: CarbonAccountingTabView(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check Header
      expect(find.text('GHG Protocol Carbon Accounting Engine'), findsOneWidget);
      expect(find.text('Run Inventory Calculation'), findsOneWidget);
      expect(find.text('Recalculate Period'), findsOneWidget);

      // Check KPI Cards
      expect(find.text('TOTAL LOCATION-BASED'), findsOneWidget);
      expect(find.text('12.50 tCO2e'), findsOneWidget);
      expect(find.text('TOTAL MARKET-BASED'), findsOneWidget);
      expect(find.text('5.34 tCO2e'), findsOneWidget);

      // Check Scope 2 Dual Reporting Section
      expect(find.textContaining('Scope 2 Dual-Method Comparison'), findsOneWidget);
      expect(find.textContaining('Dual-Reporting Rule:'), findsOneWidget);
      expect(find.text('7.160 tCO2e'), findsWidgets);

      // Check Scope 3 categories are listed
      expect(find.text('1. Purchased Goods & Services'), findsOneWidget);
      expect(find.text('15. Investments'), findsOneWidget);

      // Check Canonical Ledger Table
      expect(find.text('Canonical Emissions Ledger'), findsOneWidget);
      expect(find.text('2.6870'), findsOneWidget);
      expect(find.text('OFFICIAL'), findsOneWidget);
    });
  });
}
