import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_intelligence/features/personal/models/scenario_simulation_model.dart';
import 'package:carbon_intelligence/features/personal/models/sustainability_score_model.dart';
import 'package:carbon_intelligence/features/personal/models/personal_initiative_model.dart';
import 'package:carbon_intelligence/features/ai_recommendations/models/recommendation_model.dart';
import 'package:carbon_intelligence/features/personal/models/activity_model.dart';
import 'package:carbon_intelligence/features/personal/providers/targets_controller.dart';
import 'package:carbon_intelligence/features/personal/providers/sustainability_score_controller.dart';
import 'package:carbon_intelligence/features/personal/data/sustainability_score_api.dart';

void main() {
  group('US-06-P: Personal What-If Scenario Simulation', () {
    test('Configurable scenario variables support >= 10 combined lifestyle levers (FR-06-01, FR-06-02)', () {
      final vars = ScenarioVariables(
        carKmDaily: 15.0,
        carFuelType: 'electric',
        carEfficiencyLPer100km: 0.0,
        publicTransitTripsWeekly: 8,
        activeMobilityKmWeekly: 25.0,
        electricityKwhMonthly: 180.0,
        renewableEnergyPercentage: 80.0,
        thermostatOffsetCelsius: -1.5,
        plantBasedDaysWeekly: 5,
        flightsReducedAnnual: 2,
        applianceEfficiencyUpgradePercentage: 25.0,
      );

      expect(vars.carKmDaily, 15.0);
      expect(vars.carFuelType, 'electric');
      expect(vars.carEfficiencyLPer100km, 0.0);
      expect(vars.publicTransitTripsWeekly, 8);
      expect(vars.activeMobilityKmWeekly, 25.0);
      expect(vars.electricityKwhMonthly, 180.0);
      expect(vars.renewableEnergyPercentage, 80.0);
      expect(vars.thermostatOffsetCelsius, -1.5);
      expect(vars.plantBasedDaysWeekly, 5);
      expect(vars.flightsReducedAnnual, 2);
      expect(vars.applianceEfficiencyUpgradePercentage, 25.0);

      final json = vars.toJson();
      expect(json['car_km_daily'], 15.0);
      expect(json['car_fuel_type'], 'electric');
      expect(json['plant_based_days_weekly'], 5);
    });

    test('Simulation result properly parses baseline vs projected and financial savings (AC-06-01, AC-06-02, AC-06-03)', () {
      final json = {
        'baseline_daily_kg': 10.0,
        'projected_daily_kg': 6.8,
        'daily_reduction_kg': 3.2,
        'annual_reduction_kg': 1168.0,
        'percentage_reduction': 32.0,
        'financial_savings_usd_annual': 430.0,
        'category_breakdowns': {
          'transportation': {
            'baseline_kg_day': 4.0,
            'projected_kg_day': 2.8,
            'reduction_kg_day': 1.2,
            'percentage_reduction': 30.0,
            'annual_savings_usd': 280.0,
          },
          'electricity': {
            'baseline_kg_day': 3.5,
            'projected_kg_day': 2.4,
            'reduction_kg_day': 1.1,
            'percentage_reduction': 31.4,
            'annual_savings_usd': 110.0,
          },
        },
        'variables_used': {
          'car_km_daily': 12.0,
          'public_transit_trips_weekly': 6,
        },
      };

      final result = ScenarioSimulationResult.fromJson(json);
      expect(result.baselineDailyKg, 10.0);
      expect(result.projectedDailyKg, 6.8);
      expect(result.dailyReductionKg, 3.2);
      expect(result.percentageReduction, 32.0);
      expect(result.financialSavingsUsdAnnual, 430.0);
      expect(result.fuelSavingsUsdAnnual, 280.0);
      expect(result.projectedBreakdownKg.transportationDaily, 2.8);
    });
  });

  group('US-07: AI-Driven Reduction Recommendations', () {
    test('Recommendation model parses effort, CO2e saving, and feedback rating (AC-07-05, FR-07-08)', () {
      final json = {
        'key': 'rec_transit_car_replace',
        'title': 'Replace car commute with subway',
        'description': 'Replace 2 car commutes per week with metro transit.',
        'category': 'transportation',
        'estimated_saving_kg_co2e_per_year': 420.0,
        'effort_level': 'Medium',
        'icon': 'directions_bus',
        'user_feedback_rating': 5,
        'is_relevant': true,
      };

      final rec = RecommendationItem.fromJson(json);
      expect(rec.key, 'rec_transit_car_replace');
      expect(rec.category, 'transportation');
      expect(rec.estimatedSavingKgCo2ePerYear, 420.0);
      expect(rec.effortLevel, 'Medium');
      expect(rec.userFeedbackRating, 5);
      expect(rec.isRelevant, true);
    });
  });

  group('US-09-P: Personal Sustainability Scoring', () {
    test('Sustainability score parses 0-100 scale, letter grade, provisional state, and 4 pillars (AC-09-01, AC-09-05)', () {
      final json = {
        'score': 78,
        'grade': 'B+',
        'is_provisional': false,
        'period_date': 'Last 30 Days',
        'headline': 'Strong progress on active transit',
        'explanation': 'Consistent tracking with above average public transit.',
        'primary_strength': 'Public transit adoption',
        'primary_improvement_area': 'Household electricity',
        'tracked_days_count': 28,
        'data_confidence_percentage': 92.0,
        'recalculated_at': '2026-10-27T10:00:00Z',
        'factors': [
          {
            'factor_name': 'Emissions Intensity vs National Baseline',
            'achieved_score': 32.5,
            'max_score': 40.0,
            'weight_percentage': 40.0,
            'rating': 'Good',
            'description': '34% below national average',
          },
          {
            'factor_name': 'Month-over-Month Reduction Velocity',
            'achieved_score': 21.0,
            'max_score': 25.0,
            'weight_percentage': 25.0,
            'rating': 'Excellent',
            'description': '11.4% reduction',
          },
        ],
        'historical_trend': [
          {
            'period': 'Sep',
            'score': 76,
            'grade': 'B+',
            'emissions_daily_kg': 9.5,
          },
          {
            'period': 'Current',
            'score': 78,
            'grade': 'B+',
            'emissions_daily_kg': 9.2,
          },
        ],
      };

      final score = SustainabilityScoreModel.fromJson(json);
      expect(score.score, 78);
      expect(score.grade, 'B+');
      expect(score.isProvisional, false);
      expect(score.factors.length, 2);
      expect(score.factors.first.factorName, 'Emissions Intensity vs National Baseline');
      expect(score.historicalTrend.length, 2);
      expect(score.historicalTrend.last.score, 78);
    });

    test('Provisional status handled gracefully when tracked days < 7 (AC-09-05)', () {
      final json = {
        'score': 55,
        'grade': 'C',
        'is_provisional': true,
        'period_date': 'Initial 3 Days',
        'headline': 'Provisional score — more data needed',
        'explanation': 'Please track at least 7 days for a verified score.',
        'primary_strength': 'Initial activity logged',
        'primary_improvement_area': 'Complete first week of tracking',
        'tracked_days_count': 3,
        'data_confidence_percentage': 35.0,
        'recalculated_at': '2026-10-27T10:00:00Z',
        'factors': [],
        'historical_trend': [],
      };

      final score = SustainabilityScoreModel.fromJson(json);
      expect(score.isProvisional, true);
      expect(score.trackedDaysCount, 3);
      expect(score.dataConfidencePercentage, 35.0);
    });
  });

  group('US-10-P: Personal Reduction Attribution Tracking', () {
    test('Initiative summary model parses active lifestyle changes (AC-10-01, AC-10-04)', () {
      final json = {
        'id': 'init-101',
        'title': 'Metro Commute on Tuesdays & Thursdays',
        'description': 'Leave car at home twice a week',
        'start_date': '2026-10-01',
        'category': 'transportation',
        'recommendation_key': 'rec_transit_car_replace',
        'target_reduction_percentage': 25.0,
        'status': 'active',
        'estimated_daily_saving_kg': 3.2,
        'percentage_reduction': 28.5,
        'has_sufficient_data': true,
      };

      final init = InitiativeSummaryModel.fromJson(json);
      expect(init.id, 'init-101');
      expect(init.title, 'Metro Commute on Tuesdays & Thursdays');
      expect(init.category, 'transportation');
      expect(init.hasSufficientData, true);
      expect(init.estimatedDailySavingKg, 3.2);
      expect(init.percentageReduction, 28.5);
    });

    test('Attribution report handles sparse post-implementation data transparently (AC-10-06)', () {
      final json = {
        'initiative_id': 'init-102',
        'title': 'Plant-Based Lunches',
        'start_date': '2026-10-25',
        'category': 'diet',
        'target_reduction_percentage': 20.0,
        'status': 'active',
        'has_sufficient_data': false,
        'days_since_start': 2,
        'data_sufficiency_message': 'Insufficient data (2/7 days tracked post-implementation). Reduction estimate is provisional.',
        'baseline_period_label': 'Pre-Initiative 14 Days',
        'post_period_label': 'Post-Implementation 2 Days',
        'baseline_daily_emissions_kg': 10.5,
        'post_daily_emissions_kg': 10.5,
        'estimated_daily_reduction_kg': 0.0,
        'estimated_annual_reduction_kg': 0.0,
        'actual_percentage_reduction': 0.0,
        'target_achieved': false,
        'attribution_confidence_percentage': 30.0,
        'trend_series': [
          {'date': 'Day -2', 'emissions_kg': 10.8, 'is_post_implementation': false, 'moving_average_7d': 10.5},
          {'date': 'Day +1', 'emissions_kg': 8.9, 'is_post_implementation': true, 'moving_average_7d': 9.2},
        ],
        'methodology_statement': 'Paired baseline analysis requires at least 7 days post-implementation.',
        'generated_at': '2026-10-27T10:00:00Z',
      };

      final report = InitiativeAttributionReportModel.fromJson(json);
      expect(report.hasSufficientData, false);
      expect(report.daysSinceStart, 2);
      expect(report.dataSufficiencyMessage, contains('Insufficient data'));
      expect(report.estimatedDailyReductionKg, 0.0);
      expect(report.trendSeries.length, 2);
      expect(report.trendSeries.last.isPostImplementation, true);
    });
  });

  group('Targets Management & Decarbonisation Pathways', () {
    test('TargetsController accurately computes target emissions, remaining reduction, and progress', () {
      final controller = TargetsController();

      // Initial defaults
      expect(controller.state.baselineYear, 2019);
      expect(controller.state.baselineEmissions, 13980.0);
      expect(controller.state.targetYear, 2030);
      expect(controller.state.overallReductionPct, -42.0);
      expect(controller.state.targetEmissions, closeTo(8108.4, 0.5));
      expect(controller.state.calculateRemainingReduction(12847.0), closeTo(4738.6, 0.5));
      expect(controller.state.calculateProgressPct(12847.0), closeTo(0.193, 0.01));

      // Update targets to custom user scenario: -50% reduction by 2035
      controller.updateTargets(
        baselineYear: 2022,
        baselineEmissions: 10000.0,
        targetYear: 2035,
        overallReductionPct: -50.0,
        scope1TargetPct: -60.0,
        scope2TargetPct: -50.0,
        scope3TargetPct: -40.0,
        framework: 'Net-Zero 2040 Charter',
      );

      expect(controller.state.baselineYear, 2022);
      expect(controller.state.baselineEmissions, 10000.0);
      expect(controller.state.targetYear, 2035);
      expect(controller.state.overallReductionPct, -50.0);
      expect(controller.state.targetEmissions, 5000.0);
      expect(controller.state.calculateRemainingReduction(7500.0), 2500.0);
      expect(controller.state.calculateProgressPct(7500.0), 0.5);
    });
  });

  group('Dynamic Sustainability Scoring Engine', () {
    test('Recalculates score dynamically from user logged activities without hardcoding', () {
      final notifier = SustainabilityScoreNotifier(SustainabilityScoreApi());

      final activities = [
        PersonalActivityModel(
          id: 'act-1',
          userId: 'user-1',
          activityDate: DateTime(2026, 10, 20),
          category: 'transportation',
          activityType: 'metro',
          amount: 15.0,
          unit: 'km',
          calculatedEmissionsKg: 0.9,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        PersonalActivityModel(
          id: 'act-2',
          userId: 'user-1',
          activityDate: DateTime(2026, 10, 21),
          category: 'transportation',
          activityType: 'bicycle',
          amount: 8.0,
          unit: 'km',
          calculatedEmissionsKg: 0.0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        PersonalActivityModel(
          id: 'act-3',
          userId: 'user-1',
          activityDate: DateTime(2026, 10, 22),
          category: 'electricity',
          activityType: 'clean_energy',
          amount: 10.0,
          unit: 'kWh',
          calculatedEmissionsKg: 0.4,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ];

      notifier.recalculateFromData(
        activities: activities,
        hasSampleData: false,
      );

      final score = notifier.state.score;
      expect(score, isNotNull);
      expect(score!.trackedDaysCount, 3);
      // Average daily footprint: (0.9 + 0.0 + 0.4) / 3 = 0.43 kg/day (far below 5.5 kg/day target)
      // Because emissions are so low and clean ratio is 100%, score should be high (>=80, Grade A)
      expect(score.score, greaterThanOrEqualTo(80));
      expect(score.factors.length, 4);
      expect(score.factors.first.factorName, contains('Emissions Intensity'));
      expect(score.historicalTrend.length, 6);
      expect(notifier.state.calculationSource, contains('Real-Time Logged Activities'));
    });

    test('Correctly falls back to verified sample dataset or clean provisional baseline', () {
      final notifier = SustainabilityScoreNotifier(SustainabilityScoreApi());

      // With sample dataset enabled
      notifier.recalculateFromData(activities: [], hasSampleData: true);
      expect(notifier.state.score!.score, 82);
      expect(notifier.state.score!.grade, 'A');
      expect(notifier.state.score!.isProvisional, false);
      expect(notifier.state.calculationSource, contains('Verified Sample Dataset'));

      // Clean empty state (no sample data, no activities)
      notifier.recalculateFromData(activities: [], hasSampleData: false);
      expect(notifier.state.score!.score, 47);
      expect(notifier.state.score!.grade, 'D');
      expect(notifier.state.score!.isProvisional, true);
      expect(notifier.state.calculationSource, contains('Provisional Baseline'));
    });
  });
}

