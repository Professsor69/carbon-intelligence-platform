import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:carbon_intelligence/features/enterprise/models/intelligence_models.dart';
import 'package:carbon_intelligence/features/enterprise/data/enterprise_intelligence_api.dart';
import 'package:carbon_intelligence/features/enterprise/providers/enterprise_intelligence_controller.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/views/carbon_intelligence_tab_view.dart';
import 'package:carbon_intelligence/features/auth/presentation/controllers/auth_controller.dart';
import 'package:carbon_intelligence/features/auth/models/user_model.dart';
import 'package:carbon_intelligence/features/auth/data/auth_api.dart';

class MockEnterpriseIntelligenceController extends EnterpriseIntelligenceController {
  MockEnterpriseIntelligenceController(EnterpriseIntelligenceState initialState)
      : super(EnterpriseIntelligenceApi()) {
    state = initialState;
  }

  @override
  Future<void> loadAll(String orgId) async {
    // Keep mock state
  }
}

class MockAuthController extends AuthController {
  MockAuthController(AuthState initialState) : super(AuthApi()) {
    state = initialState;
  }
}

void main() {
  group('Phase 4 Carbon Intelligence — Models & Deserialization', () {
    test('HotspotsResponseModel parses categories, rankings, Pareto ratio and period variance', () {
      final json = {
        'organization_id': 'org-test-1',
        'reporting_period': '2024-Q2',
        'total_emissions_tco2e': 1250.5,
        'has_sufficient_data': true,
        'data_note': null,
        'scope_hotspots': [
          {
            'scope': 'SCOPE_1',
            'category': 'STATIONARY_COMBUSTION',
            'emissions_tco2e': 750.3,
            'percentage_contribution': 60.0,
            'entries_count': 12,
            'rank': 1,
          },
          {
            'scope': 'SCOPE_2_LOCATION',
            'category': 'PURCHASED_ELECTRICITY',
            'emissions_tco2e': 500.2,
            'percentage_contribution': 40.0,
            'entries_count': 8,
            'rank': 2,
          },
        ],
        'unit_hotspots': [
          {
            'unit_id': 'unit-1',
            'unit_name': 'Bengaluru HQ',
            'unit_type': 'LOCATION',
            'emissions_tco2e': 800.0,
            'percentage_contribution': 64.0,
            'rank': 1,
          }
        ],
        'top_sources': [
          {
            'ledger_id': 'led-001',
            'activity_id': 'act-001',
            'source_name': 'Diesel Generator Plant A',
            'scope': 'SCOPE_1',
            'category': 'STATIONARY_COMBUSTION',
            'emissions_tco2e': 400.0,
            'percentage_contribution': 32.0,
            'activity_date': '2024-05-10',
          }
        ],
        'period_variance': {
          'current_period': '2024-Q2',
          'previous_period': '2024-Q1',
          'current_emissions_tco2e': 1250.5,
          'previous_emissions_tco2e': 1100.0,
          'absolute_change_tco2e': 150.5,
          'percentage_change': 13.68,
        },
        'concentration': {
          'top_20_percent_contribution': 75.4,
          'total_sources_count': 20,
          'top_sources_count': 4,
          'is_concentrated': true,
        },
        'generated_at': '2024-06-01T10:00:00Z',
      };

      final model = HotspotsResponseModel.fromJson(json);

      expect(model.organizationId, 'org-test-1');
      expect(model.hasSufficientData, isTrue);
      expect(model.totalEmissionsTco2e, 1250.5);
      expect(model.scopeHotspots.length, 2);
      expect(model.scopeHotspots.first.rank, 1);
      expect(model.scopeHotspots.first.percentageContribution, 60.0);
      expect(model.concentration?.isConcentrated, isTrue);
      expect(model.concentration?.top20PercentContribution, 75.4);
      expect(model.periodVariance?.absoluteChangeTco2e, 150.5);
    });

    test('TrendsResponseModel parses monthly points and physical intensity metrics', () {
      final json = {
        'organization_id': 'org-test-2',
        'frequency': 'monthly',
        'trends': [
          {
            'period': '2024-01',
            'total_tco2e': 100.0,
            'scope_1_tco2e': 40.0,
            'scope_2_location_tco2e': 50.0,
            'scope_2_market_tco2e': 45.0,
            'scope_3_tco2e': 10.0,
            'category_breakdown': {'STATIONARY_COMBUSTION': 40.0},
          }
        ],
        'intensity_metrics': [
          {
            'metric_name': 'Emissions Intensity by Revenue',
            'denominator_name': 'Annual Revenue',
            'denominator_unit': 'Million INR',
            'denominator_value': 50.0,
            'intensity_value': 2.0,
            'intensity_unit': 'tCO2e / Million INR',
          }
        ],
        'generated_at': '2024-06-01T10:00:00Z',
      };

      final model = TrendsResponseModel.fromJson(json);

      expect(model.trends.length, 1);
      expect(model.trends.first.totalTco2e, 100.0);
      expect(model.intensityMetrics.length, 1);
      expect(model.intensityMetrics.first.intensityValue, 2.0);
      expect(model.intensityMetrics.first.intensityUnit, 'tCO2e / Million INR');
    });

    test('ForecastResponseModel parses predicted points, confidence intervals, and backtesting metrics', () {
      final json = {
        'organization_id': 'org-test-3',
        'model_type': 'EXPONENTIAL_SMOOTHING',
        'model_version': '1.2.0',
        'data_sufficiency': 'SUFFICIENT',
        'model_reliability': 'HIGH',
        'training_start_period': '2023-Q1',
        'training_end_period': '2024-Q2',
        'historical_data_points': 6,
        'evaluation_metrics': {
          'mae': 4.52,
          'mape': 3.8,
          'rmse': 5.12,
          'backtest_periods': 2,
          'selected_reason': 'Exponential Smoothing had lowest backtested error on validation holdout.',
        },
        'forecast_points': [
          {
            'forecast_period': '2024-Q3',
            'predicted_tco2e': 120.0,
            'lower_bound_80': 110.0,
            'upper_bound_80': 130.0,
            'lower_bound_95': 105.0,
            'upper_bound_95': 135.0,
          }
        ],
        'generated_at': '2024-06-01T10:00:00Z',
      };

      final model = ForecastResponseModel.fromJson(json);

      expect(model.dataSufficiency, 'SUFFICIENT');
      expect(model.modelReliability, 'HIGH');
      expect(model.modelType, 'EXPONENTIAL_SMOOTHING');
      expect(model.evaluationMetrics?.mape, 3.8);
      expect(model.forecastPoints.length, 1);
      final pt = model.forecastPoints.first;
      expect(pt.predictedTco2e, 120.0);
      expect(pt.lowerBound80, 110.0);
      expect(pt.upperBound95, 135.0);
    });

    test('AnomaliesResponseModel parses statistical deviations and severity', () {
      final json = {
        'organization_id': 'org-test-4',
        'total_count': 1,
        'critical_count': 1,
        'high_count': 0,
        'medium_count': 0,
        'low_count': 0,
        'anomalies': [
          {
            'id': 'anom-1',
            'organization_id': 'org-test-4',
            'scope': 'SCOPE_1',
            'category': 'STATIONARY_COMBUSTION',
            'reporting_period': '2024-05',
            'observed_value': 85.0,
            'expected_baseline': 15.0,
            'deviation_percentage': 466.7,
            'detection_method': 'Z_SCORE',
            'severity': 'CRITICAL',
            'metric_name': 'emissions_tco2e',
            'explanation': 'Observed emissions deviate by >400% from baseline mean.',
            'status': 'DETECTED',
            'created_at': '2024-06-01T10:00:00Z',
          }
        ],
        'generated_at': '2024-06-01T10:00:00Z',
      };

      final model = AnomaliesResponseModel.fromJson(json);

      expect(model.totalCount, 1);
      expect(model.criticalCount, 1);
      expect(model.anomalies.first.severity, 'CRITICAL');
      expect(model.anomalies.first.detectionMethod, 'Z_SCORE');
    });

    test('RecommendationsResponseModel parses transparent savings and interventions', () {
      final json = {
        'organization_id': 'org-test-5',
        'total_potential_reduction_tco2e': 175.0,
        'recommendations': [
          {
            'id': 'rec-1',
            'organization_id': 'org-test-5',
            'scope': 'SCOPE_2_LOCATION',
            'category': 'ALL',
            'opportunity_type': 'RENEWABLE_POWER_PURCHASE',
            'title': 'On-Site Solar & Renewable PPA',
            'description': 'Transition grid power to rooftop solar and open-access green tariffs.',
            'interventions': ['Install 500kW rooftop PV', 'Procure RECs for baseload'],
            'estimated_reduction_tco2e': 175.0,
            'reduction_percentage': 35.0,
            'calculation_basis': '35% reduction of baseline electricity footprint.',
            'assumptions': 'Feasible rooftop area exists.',
            'implementation_complexity': 'MEDIUM',
            'priority': 'HIGH',
            'is_ai_generated': false,
            'supporting_ledger_ids': ['led-123'],
            'status': 'PROPOSED',
            'created_at': '2024-06-01T10:00:00Z',
          }
        ],
        'generated_at': '2024-06-01T10:00:00Z',
      };

      final model = RecommendationsResponseModel.fromJson(json);

      expect(model.totalPotentialReductionTco2e, 175.0);
      expect(model.recommendations.first.opportunityType, 'RENEWABLE_POWER_PURCHASE');
      expect(model.recommendations.first.interventions.length, 2);
      expect(model.recommendations.first.isAiGenerated, isFalse);
    });
  });

  group('Phase 4 Carbon Intelligence — UI View Rendering', () {
    testWidgets('CarbonIntelligenceTabView renders verified analytics, forecast, and recommendations',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockSummary = IntelligenceSummaryModel(
        organizationId: 'org-demo',
        totalOfficialEmissionsTco2e: 1540.25,
        topHotspotCategory: 'Stationary Combustion',
        topHotspotPercentage: 54.2,
        forecastNextPeriod: '2024-Q3',
        forecastNextPredictedTco2e: 148.0,
        forecastReliability: 'HIGH',
        activeAnomaliesCount: 1,
        criticalAnomaliesCount: 0,
        totalReductionPotentialTco2e: 210.5,
        recommendationsCount: 3,
        generatedAt: DateTime.now(),
      );

      final mockHotspots = HotspotsResponseModel(
        organizationId: 'org-demo',
        totalEmissionsTco2e: 1540.25,
        hasSufficientData: true,
        scopeHotspots: [
          const ScopeCategoryHotspotModel(
            scope: 'SCOPE_1',
            category: 'Stationary Combustion',
            emissionsTco2e: 835.0,
            percentageContribution: 54.2,
            entriesCount: 14,
            rank: 1,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      final mockForecast = ForecastResponseModel(
        organizationId: 'org-demo',
        modelType: 'EXPONENTIAL_SMOOTHING',
        modelVersion: '1.2.0',
        dataSufficiency: 'SUFFICIENT',
        modelReliability: 'HIGH',
        evaluationMetrics: const ForecastEvaluationMetricsModel(
          mae: 3.12,
          mape: 4.2,
          rmse: 4.01,
          backtestPeriods: 2,
        ),
        forecastPoints: [
          const ForecastDataPointModel(
            forecastPeriod: '2024-Q3',
            predictedTco2e: 148.0,
            lowerBound80: 135.0,
            upperBound80: 161.0,
            lowerBound95: 128.0,
            upperBound95: 168.0,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      final mockAnomalies = AnomaliesResponseModel(
        organizationId: 'org-demo',
        totalCount: 0,
        criticalCount: 0,
        highCount: 0,
        mediumCount: 0,
        lowCount: 0,
        anomalies: [],
        generatedAt: DateTime.now(),
      );

      final mockRecs = RecommendationsResponseModel(
        organizationId: 'org-demo',
        totalPotentialReductionTco2e: 210.5,
        recommendations: [
          RecommendationItemModel(
            id: 'rec-1',
            organizationId: 'org-demo',
            scope: 'SCOPE_2_LOCATION',
            opportunityType: 'RENEWABLE_POWER_PURCHASE',
            title: 'On-Site Solar Installation',
            description: 'Transition 35% of electricity consumption to renewable rooftop solar.',
            interventions: const ['Assess rooftop load bearing capacity', 'Submit net-metering application'],
            estimatedReductionTco2e: 210.5,
            reductionPercentage: 35.0,
            calculationBasis: '35% reduction of baseline grid power.',
            assumptions: 'Rooftop unobstructed area >500 sqm.',
            implementationComplexity: 'MEDIUM',
            priority: 'HIGH',
            isAiGenerated: false,
            status: 'PROPOSED',
            createdAt: DateTime.parse('2024-06-01T10:00:00Z'),
          ),
        ],
        generatedAt: DateTime.now(),
      );

      final initialIntelligenceState = EnterpriseIntelligenceState(
        isLoading: false,
        summary: mockSummary,
        hotspots: mockHotspots,
        forecast: mockForecast,
        anomalies: mockAnomalies,
        recommendations: mockRecs,
      );

      final authUser = UserModel(
        id: 'user-001',
        email: 'officer@enterprise.com',
        fullName: 'Lead Carbon Officer',
        accountType: AccountType.enterprise,
        isVerified: true,
        memberships: [
          OrgMembershipModel(
            organizationId: 'org-demo',
            organizationName: 'Global Green Enterprises',
            role: 'SUSTAINABILITY_MANAGER',
          ),
        ],
      );

      final initialAuthState = AuthState(
        status: AuthStatus.authenticated,
        user: authUser,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            enterpriseIntelligenceProvider.overrideWith((ref) {
              return MockEnterpriseIntelligenceController(initialIntelligenceState);
            }),
            authControllerProvider.overrideWith((ref) {
              return MockAuthController(initialAuthState);
            }),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: CarbonIntelligenceTabView(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check header and titles
      expect(find.text('Carbon Intelligence & Predictive Analytics'), findsOneWidget);
      expect(find.text('PHASE 4 ENGINE'), findsOneWidget);
      expect(find.text('Emissions Hotspot Detection & Concentration'), findsOneWidget);
      expect(find.text('Predictive Emissions Forecasting (ML)'), findsOneWidget);
      expect(find.text('Statistical Anomaly Alerts'), findsOneWidget);
      expect(find.text('Decarbonization Interventions & Abatement'), findsOneWidget);

      // Check specific values
      expect(find.text('1540.25 t'), findsOneWidget);
      expect(find.text('148.00 t'), findsOneWidget);
      expect(find.text('On-Site Solar Installation'), findsOneWidget);
      expect(find.text('-210.50 tCO2e (-35%)'), findsOneWidget);
    });
  });
}
