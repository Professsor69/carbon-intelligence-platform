import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:carbon_intelligence/features/enterprise/models/strategy_models.dart';
import 'package:carbon_intelligence/features/enterprise/data/enterprise_strategy_api.dart';
import 'package:carbon_intelligence/features/enterprise/providers/enterprise_strategy_controller.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/views/decarbonization_strategy_tab_view.dart';
import 'package:carbon_intelligence/features/auth/presentation/controllers/auth_controller.dart';
import 'package:carbon_intelligence/features/auth/data/auth_api.dart';

class MockEnterpriseStrategyController extends EnterpriseStrategyController {
  MockEnterpriseStrategyController(StrategyState initialState)
      : super(EnterpriseStrategyApi()) {
    state = initialState;
  }

  @override
  Future<void> loadStrategyData(String orgId) async {
    // Preserve initialized mock state for widget verification
  }
}

class MockAuthController extends AuthController {
  MockAuthController(AuthState initialState) : super(AuthApi()) {
    state = initialState;
  }
}

void main() {
  group('Phase 5 Decarbonization Strategy — Data Models & Parsing', () {
    test('ReductionTargetModel parses baseline, target, milestones and metadata correctly', () {
      final json = {
        'id': 'tgt-001',
        'organization_id': 'org-test-1',
        'unit_id': 'unit-blr',
        'unit_name': 'Bengaluru Campus',
        'name': 'Net-Zero 2030 Interim Goal',
        'description': '50% reduction against verified 2024 baseline',
        'scope': 'ALL',
        'category': null,
        'target_type': 'ABSOLUTE',
        'baseline_year': 2024,
        'baseline_value': 180.0,
        'target_year': 2030,
        'target_reduction_percentage': 50.0,
        'target_value': 90.0,
        'pathway_type': 'LINEAR',
        'status': 'ACTIVE',
        'scope2_method': 'LOCATION_BASED',
        'milestones': [
          {
            'id': 'ms-01',
            'target_id': 'tgt-001',
            'milestone_year': 2025,
            'expected_reduction_percentage': 8.33,
            'target_emissions_tco2e': 165.0,
            'actual_emissions_tco2e': 150.0,
            'is_achieved': true,
          },
          {
            'id': 'ms-02',
            'target_id': 'tgt-001',
            'milestone_year': 2030,
            'expected_reduction_percentage': 50.0,
            'target_emissions_tco2e': 90.0,
            'is_achieved': false,
          },
        ],
      };

      final target = ReductionTargetModel.fromJson(json);

      expect(target.id, 'tgt-001');
      expect(target.name, 'Net-Zero 2030 Interim Goal');
      expect(target.baselineValue, 180.0);
      expect(target.targetValue, 90.0);
      expect(target.targetReductionPercentage, 50.0);
      expect(target.milestones.length, 2);
      expect(target.milestones.first.milestoneYear, 2025);
      expect(target.milestones.first.isAchieved, true);
    });

    test('TargetProgressModel parses progress metrics and scope breakdowns', () {
      final json = {
        'target_id': 'tgt-001',
        'target_name': 'Net-Zero 2030 Interim Goal',
        'organization_id': 'org-test-1',
        'baseline_year': 2024,
        'baseline_emissions_tco2e': 180.0,
        'target_year': 2030,
        'target_emissions_tco2e': 90.0,
        'current_year': 2025,
        'current_actual_emissions_tco2e': 150.0,
        'expected_milestone_emissions_tco2e': 165.0,
        'reduction_achieved_tco2e': 30.0,
        'reduction_achieved_percentage': 16.67,
        'reduction_remaining_tco2e': 60.0,
        'target_achievement_percentage': 33.33,
        'status': 'AHEAD',
        'scope2_method': 'LOCATION_BASED',
        'scope_breakdown': [
          {
            'scope': 'SCOPE_1',
            'baseline_emissions_tco2e': 50.0,
            'current_emissions_tco2e': 45.0,
            'reduction_achieved_tco2e': 5.0,
            'reduction_percentage': 10.0,
          },
          {
            'scope': 'SCOPE_2_LOCATION',
            'baseline_emissions_tco2e': 100.0,
            'current_emissions_tco2e': 80.0,
            'reduction_achieved_tco2e': 20.0,
            'reduction_percentage': 20.0,
          },
        ],
        'data_source': 'PHASE_3_VERIFIED_LEDGER_ONLY',
      };

      final prog = TargetProgressModel.fromJson(json);

      expect(prog.status, 'AHEAD');
      expect(prog.reductionAchievedTco2e, 30.0);
      expect(prog.reductionAchievedPercentage, 16.67);
      expect(prog.scopeBreakdown.length, 2);
      expect(prog.dataSource, 'PHASE_3_VERIFIED_LEDGER_ONLY');
    });

    test('SimulationResultModel parses annual pathway, overlap warning and financial metrics', () {
      final json = {
        'scenario_id': 'sc-001',
        'scenario_name': 'Solar & Fleet Accelerated',
        'organization_id': 'org-test-1',
        'scope2_method': 'LOCATION_BASED',
        'baseline_year': 2024,
        'target_year': 2030,
        'baseline_emissions_tco2e': 180.0,
        'target_year_simulated_emissions_tco2e': 98.0,
        'total_annual_reduction_tco2e': 82.0,
        'total_cumulative_reduction_tco2e': 410.0,
        'reduction_percentage': 45.56,
        'pathway': [
          {
            'year': 2024,
            'baseline_emissions_tco2e': 180.0,
            'simulated_emissions_tco2e': 180.0,
            'annual_reduction_tco2e': 0.0,
            'cumulative_reduction_tco2e': 0.0,
            'active_interventions_count': 0,
          },
          {
            'year': 2025,
            'baseline_emissions_tco2e': 180.0,
            'simulated_emissions_tco2e': 140.0,
            'annual_reduction_tco2e': 40.0,
            'cumulative_reduction_tco2e': 40.0,
            'active_interventions_count': 1,
          },
        ],
        'overlaps_detected': [
          {
            'scope': 'SCOPE_2_LOCATION',
            'category': 'PURCHASED_ELECTRICITY',
            'interventions_involved': ['Rooftop Solar PV', 'Green Tariff PPA'],
            'nominal_reduction_tco2e': 110.0,
            'adjusted_reduction_tco2e': 82.0,
            'overlap_difference_tco2e': 28.0,
            'explanation': 'Sequential residual baseline abatement applied: 28.00 tCO2e double-counting eliminated.',
          }
        ],
        'financial_assessment': {
          'currency': 'INR',
          'is_complete': true,
          'missing_inputs': [],
          'total_capex': 2500000.0,
          'total_annual_opex_savings': 600000.0,
          'net_annual_savings': 600000.0,
          'payback_period_years': 4.17,
          'npv': 850000.0,
          'cumulative_tco2e_avoided': 410.0,
          'cost_per_tco2e_avoided': -1250.0,
        },
        'interventions_count': 2,
      };

      final sim = SimulationResultModel.fromJson(json);

      expect(sim.scenarioName, 'Solar & Fleet Accelerated');
      expect(sim.reductionPercentage, 45.56);
      expect(sim.pathway.length, 2);
      expect(sim.overlapsDetected.length, 1);
      expect(sim.overlapsDetected.first.overlapDifferenceTco2e, 28.0);
      expect(sim.financialAssessment.isComplete, true);
      expect(sim.financialAssessment.paybackPeriodYears, 4.17);
    });
  });

  group('Phase 5 Decarbonization Strategy — UI Rendering & Interactions', () {
    testWidgets('DecarbonizationStrategyTabView renders header, target cards and simulation sandbox', (tester) async {
      final mockTarget = ReductionTargetModel(
        id: 'tgt-01',
        organizationId: 'org-test-1',
        unitName: 'Organization-Wide',
        name: '2030 Climate Net-50 Goal',
        targetType: 'ABSOLUTE',
        baselineYear: 2024,
        baselineValue: 180.0,
        targetYear: 2030,
        targetReductionPercentage: 50.0,
        targetValue: 90.0,
        pathwayType: 'LINEAR',
        status: 'ON_TRACK',
        scope2Method: 'LOCATION_BASED',
        milestones: const [
          TargetMilestoneModel(
            id: 'm1',
            targetId: 'tgt-01',
            milestoneYear: 2025,
            expectedReductionPercentage: 8.33,
            targetEmissionsTco2e: 165.0,
            actualEmissionsTco2e: 150.0,
            isAchieved: true,
          ),
        ],
      );

      final mockProgress = TargetProgressModel(
        targetId: 'tgt-01',
        targetName: '2030 Climate Net-50 Goal',
        organizationId: 'org-test-1',
        baselineYear: 2024,
        baselineEmissionsTco2e: 180.0,
        targetYear: 2030,
        targetEmissionsTco2e: 90.0,
        currentYear: 2025,
        currentActualEmissionsTco2e: 150.0,
        expectedMilestoneEmissionsTco2e: 165.0,
        reductionAchievedTco2e: 30.0,
        reductionAchievedPercentage: 16.67,
        reductionRemainingTco2e: 60.0,
        targetAchievementPercentage: 33.33,
        status: 'ON_TRACK',
        scope2Method: 'LOCATION_BASED',
        dataSource: 'PHASE_3_VERIFIED_LEDGER_ONLY',
        scopeBreakdown: const [
          ScopeProgressItemModel(
            scope: 'SCOPE_1',
            baselineEmissionsTco2e: 50.0,
            currentEmissionsTco2e: 45.0,
            reductionAchievedTco2e: 5.0,
            reductionPercentage: 10.0,
          ),
        ],
      );

      final mockScenario = DecarbonizationScenarioModel(
        id: 'sc-01',
        organizationId: 'org-test-1',
        unitName: 'Organization-Wide',
        name: 'Clean Energy & Fleet Pathway',
        baselineYear: 2024,
        targetYear: 2030,
        scope2Method: 'LOCATION_BASED',
        status: 'ACTIVE',
        currency: 'INR',
        currentVersion: 1,
        interventions: const [
          ScenarioInterventionModel(
            id: 'itv-01',
            scenarioId: 'sc-01',
            organizationId: 'org-test-1',
            unitName: 'Corporate HQ',
            name: 'Rooftop Solar PV 40%',
            interventionType: 'SOLAR_PV',
            scope: 'SCOPE_2_LOCATION',
            category: 'PURCHASED_ELECTRICITY',
            startYear: 2025,
            completionYear: 2026,
            baselineEmissionsTco2e: 100.0,
            reductionPercentage: 40.0,
            annualReductionTco2e: 40.0,
            cumulativeReductionTco2e: 200.0,
            paybackPeriodYears: 4.2,
          ),
        ],
        simulationResult: const SimulationResultModel(
          scenarioId: 'sc-01',
          scenarioName: 'Clean Energy & Fleet Pathway',
          organizationId: 'org-test-1',
          scope2Method: 'LOCATION_BASED',
          baselineYear: 2024,
          targetYear: 2030,
          baselineEmissionsTco2e: 180.0,
          targetYearSimulatedEmissionsTco2e: 140.0,
          totalAnnualReductionTco2e: 40.0,
          totalCumulativeReductionTco2e: 200.0,
          reductionPercentage: 22.22,
          pathway: [
            AnnualPathwayPointModel(
              year: 2024,
              baselineEmissionsTco2e: 180.0,
              simulatedEmissionsTco2e: 180.0,
              annualReductionTco2e: 0.0,
              cumulativeReductionTco2e: 0.0,
              activeInterventionsCount: 0,
            ),
            AnnualPathwayPointModel(
              year: 2025,
              baselineEmissionsTco2e: 180.0,
              simulatedEmissionsTco2e: 140.0,
              annualReductionTco2e: 40.0,
              cumulativeReductionTco2e: 40.0,
              activeInterventionsCount: 1,
            ),
          ],
          overlapsDetected: [
            OverlapWarningModel(
              scope: 'SCOPE_2_LOCATION',
              category: 'PURCHASED_ELECTRICITY',
              interventionsInvolved: ['Rooftop Solar PV 40%'],
              nominalReductionTco2e: 40.0,
              adjustedReductionTco2e: 40.0,
              overlapDifferenceTco2e: 0.0,
              explanation: 'Single intervention in pool; zero overlap.',
            ),
          ],
          financialAssessment: FinancialAssessmentModel(
            currency: 'INR',
            isComplete: true,
            totalCapex: 1500000.0,
            totalAnnualOpexSavings: 350000.0,
            netAnnualSavings: 350000.0,
            paybackPeriodYears: 4.2,
            cumulativeTco2eAvoided: 200.0,
          ),
          interventionsCount: 1,
        ),
      );

      final mockState = StrategyState(
        isLoading: false,
        targets: [mockTarget],
        selectedTarget: mockTarget,
        targetProgress: mockProgress,
        scenarios: [mockScenario],
        selectedScenario: mockScenario,
      );

      await tester.binding.setSurfaceSize(const Size(1440, 1024));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            enterpriseStrategyControllerProvider.overrideWith(
              (ref) => MockEnterpriseStrategyController(mockState),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: DecarbonizationStrategyTabView(organizationId: 'org-test-1'),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Decarbonization Strategy & What-If Simulation'), findsOneWidget);
      expect(find.text('PHASE 5'), findsOneWidget);

      // Verify Target KPI cards
      expect(find.text('Active Target'), findsOneWidget);
      expect(find.text('2030 Climate Net-50 Goal'), findsOneWidget);
      expect(find.text('Target Achievement Tracker (2025)'), findsOneWidget);
      expect(find.text('Measured Reduction: 30.0 tCO2e (16.7%)'), findsOneWidget);

      // Switch to What-If Simulation tab
      await tester.tap(find.text('What-If Simulation Sandbox'));
      await tester.pumpAndSettle();

      // Verify Simulation Pathway
      expect(find.text('Simulated Decarbonization Pathway (2024 -> 2030)'), findsOneWidget);
      expect(find.text('Configured Decarbonization Interventions'), findsOneWidget);
      expect(find.text('Rooftop Solar PV 40%'), findsOneWidget);
      expect(find.text('Financial & Business Impact Assessment'), findsOneWidget);
      expect(find.text('COMPLETE INPUTS'), findsOneWidget);
      expect(find.text('Total CAPEX'), findsOneWidget);
      expect(find.text('Payback Period'), findsOneWidget);
    });
  });
}
