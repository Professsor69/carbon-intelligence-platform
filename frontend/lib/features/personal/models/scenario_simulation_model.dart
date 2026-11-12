/// Personal Scenario Simulation Model (US-06-P)
/// ============================================
/// Implements What-If scenario variables, baseline comparison, and financial savings.
library;

class ScenarioVariables {
  final double carKmDaily;
  final String carFuelType;
  final double carEfficiencyLPer100km;
  final int publicTransitTripsWeekly;
  final double activeMobilityKmWeekly;
  final double electricityKwhMonthly;
  final double renewableEnergyPercentage;
  final double thermostatOffsetCelsius;
  final int plantBasedDaysWeekly;
  final int flightsReducedAnnual;
  final double applianceEfficiencyUpgradePercentage;

  const ScenarioVariables({
    this.carKmDaily = 25.0,
    this.carFuelType = 'petrol',
    this.carEfficiencyLPer100km = 7.2,
    this.publicTransitTripsWeekly = 4,
    this.activeMobilityKmWeekly = 12.0,
    this.electricityKwhMonthly = 260.0,
    this.renewableEnergyPercentage = 20.0,
    this.thermostatOffsetCelsius = 1.0,
    this.plantBasedDaysWeekly = 2,
    this.flightsReducedAnnual = 1,
    this.applianceEfficiencyUpgradePercentage = 15.0,
  });

  ScenarioVariables copyWith({
    double? carKmDaily,
    String? carFuelType,
    double? carEfficiencyLPer100km,
    int? publicTransitTripsWeekly,
    double? activeMobilityKmWeekly,
    double? electricityKwhMonthly,
    double? renewableEnergyPercentage,
    double? thermostatOffsetCelsius,
    int? plantBasedDaysWeekly,
    int? flightsReducedAnnual,
    double? applianceEfficiencyUpgradePercentage,
  }) {
    return ScenarioVariables(
      carKmDaily: carKmDaily ?? this.carKmDaily,
      carFuelType: carFuelType ?? this.carFuelType,
      carEfficiencyLPer100km:
          carEfficiencyLPer100km ?? this.carEfficiencyLPer100km,
      publicTransitTripsWeekly:
          publicTransitTripsWeekly ?? this.publicTransitTripsWeekly,
      activeMobilityKmWeekly:
          activeMobilityKmWeekly ?? this.activeMobilityKmWeekly,
      electricityKwhMonthly:
          electricityKwhMonthly ?? this.electricityKwhMonthly,
      renewableEnergyPercentage:
          renewableEnergyPercentage ?? this.renewableEnergyPercentage,
      thermostatOffsetCelsius:
          thermostatOffsetCelsius ?? this.thermostatOffsetCelsius,
      plantBasedDaysWeekly: plantBasedDaysWeekly ?? this.plantBasedDaysWeekly,
      flightsReducedAnnual: flightsReducedAnnual ?? this.flightsReducedAnnual,
      applianceEfficiencyUpgradePercentage:
          applianceEfficiencyUpgradePercentage ??
          this.applianceEfficiencyUpgradePercentage,
    );
  }

  Map<String, dynamic> toJson() => {
    'car_km_daily': carKmDaily,
    'car_fuel_type': carFuelType,
    'car_efficiency_l_per_100km': carEfficiencyLPer100km,
    'public_transit_trips_weekly': publicTransitTripsWeekly,
    'active_mobility_km_weekly': activeMobilityKmWeekly,
    'electricity_kwh_monthly': electricityKwhMonthly,
    'renewable_energy_percentage': renewableEnergyPercentage,
    'thermostat_offset_celsius': thermostatOffsetCelsius,
    'plant_based_days_weekly': plantBasedDaysWeekly,
    'flights_reduced_annual': flightsReducedAnnual,
    'appliance_efficiency_upgrade_percentage':
        applianceEfficiencyUpgradePercentage,
  };

  factory ScenarioVariables.fromJson(Map<String, dynamic> json) {
    return ScenarioVariables(
      carKmDaily: (json['car_km_daily'] as num?)?.toDouble() ?? 25.0,
      carFuelType: json['car_fuel_type'] as String? ?? 'petrol',
      carEfficiencyLPer100km:
          (json['car_efficiency_l_per_100km'] as num?)?.toDouble() ?? 7.2,
      publicTransitTripsWeekly:
          (json['public_transit_trips_weekly'] as num?)?.toInt() ?? 4,
      activeMobilityKmWeekly:
          (json['active_mobility_km_weekly'] as num?)?.toDouble() ?? 12.0,
      electricityKwhMonthly:
          (json['electricity_kwh_monthly'] as num?)?.toDouble() ?? 260.0,
      renewableEnergyPercentage:
          (json['renewable_energy_percentage'] as num?)?.toDouble() ?? 20.0,
      thermostatOffsetCelsius:
          (json['thermostat_offset_celsius'] as num?)?.toDouble() ?? 1.0,
      plantBasedDaysWeekly:
          (json['plant_based_days_weekly'] as num?)?.toInt() ?? 2,
      flightsReducedAnnual:
          (json['flights_reduced_annual'] as num?)?.toInt() ?? 1,
      applianceEfficiencyUpgradePercentage:
          (json['appliance_efficiency_upgrade_percentage'] as num?)
              ?.toDouble() ??
          15.0,
    );
  }
}

class CategoryScenarioBreakdownModel {
  final double baselineKgDay;
  final double projectedKgDay;
  final double reductionKgDay;
  final double percentageReduction;
  final double annualSavingsUsd;

  CategoryScenarioBreakdownModel({
    required this.baselineKgDay,
    required this.projectedKgDay,
    required this.reductionKgDay,
    required this.percentageReduction,
    required this.annualSavingsUsd,
  });

  factory CategoryScenarioBreakdownModel.fromJson(Map<String, dynamic> json) {
    return CategoryScenarioBreakdownModel(
      baselineKgDay: (json['baseline_kg_day'] as num?)?.toDouble() ?? 0.0,
      projectedKgDay: (json['projected_kg_day'] as num?)?.toDouble() ?? 0.0,
      reductionKgDay: (json['reduction_kg_day'] as num?)?.toDouble() ?? 0.0,
      percentageReduction:
          (json['percentage_reduction'] as num?)?.toDouble() ?? 0.0,
      annualSavingsUsd: (json['annual_savings_usd'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ScenarioSimulationResult {
  final ScenarioVariables variables;
  final double baselineEmissionsKgDay;
  final double projectedEmissionsKgDay;
  final double dailyReductionKg;
  final double percentageReduction;
  final double annualBaselineTco2e;
  final double annualProjectedTco2e;
  final double annualReductionTco2e;
  final double estimatedAnnualFinancialSavingsUsd;
  final double projected5yrSavingsUsd;
  final Map<String, CategoryScenarioBreakdownModel> categoryBreakdowns;
  final int variableCount;
  final double calculationLatencyMs;
  final double reusedFinancialPriceUsd;

  ScenarioSimulationResult({
    required this.variables,
    required this.baselineEmissionsKgDay,
    required this.projectedEmissionsKgDay,
    required this.dailyReductionKg,
    required this.percentageReduction,
    required this.annualBaselineTco2e,
    required this.annualProjectedTco2e,
    required this.annualReductionTco2e,
    required this.estimatedAnnualFinancialSavingsUsd,
    required this.projected5yrSavingsUsd,
    required this.categoryBreakdowns,
    required this.variableCount,
    required this.calculationLatencyMs,
    required this.reusedFinancialPriceUsd,
  });

  factory ScenarioSimulationResult.fromJson(Map<String, dynamic> json) {
    final catMap = <String, CategoryScenarioBreakdownModel>{};
    if (json['category_breakdowns'] is Map) {
      final m = json['category_breakdowns'] as Map<String, dynamic>;
      m.forEach((key, val) {
        if (val is Map<String, dynamic>) {
          catMap[key] = CategoryScenarioBreakdownModel.fromJson(val);
        }
      });
    }

    final baselineVal =
        (json['baseline_emissions_kg_day'] ?? json['baseline_daily_kg'])
            as num?;
    final projectedVal =
        (json['projected_emissions_kg_day'] ?? json['projected_daily_kg'])
            as num?;
    final annualRedKg = (json['annual_reduction_kg'] as num?)?.toDouble();
    final finSavings =
        (json['estimated_annual_financial_savings_usd'] ??
                json['financial_savings_usd_annual'])
            as num?;

    return ScenarioSimulationResult(
      variables: ScenarioVariables.fromJson(
        json['variables'] as Map<String, dynamic>? ??
            json['variables_used'] as Map<String, dynamic>? ??
            {},
      ),
      baselineEmissionsKgDay: baselineVal?.toDouble() ?? 0.0,
      projectedEmissionsKgDay: projectedVal?.toDouble() ?? 0.0,
      dailyReductionKg: (json['daily_reduction_kg'] as num?)?.toDouble() ?? 0.0,
      percentageReduction:
          (json['percentage_reduction'] as num?)?.toDouble() ?? 0.0,
      annualBaselineTco2e:
          (json['annual_baseline_tco2e'] as num?)?.toDouble() ?? 0.0,
      annualProjectedTco2e:
          (json['annual_projected_tco2e'] as num?)?.toDouble() ?? 0.0,
      annualReductionTco2e:
          (json['annual_reduction_tco2e'] as num?)?.toDouble() ??
          (annualRedKg != null ? annualRedKg / 1000.0 : 0.0),
      estimatedAnnualFinancialSavingsUsd: finSavings?.toDouble() ?? 0.0,
      projected5yrSavingsUsd:
          (json['projected_5yr_savings_usd'] as num?)?.toDouble() ?? 0.0,
      categoryBreakdowns: catMap,
      variableCount: (json['variable_count'] as num?)?.toInt() ?? 11,
      calculationLatencyMs:
          (json['calculation_latency_ms'] as num?)?.toDouble() ?? 10.0,
      reusedFinancialPriceUsd:
          (json['reused_financial_price_usd'] as num?)?.toDouble() ?? 85.0,
    );
  }

  double get baselineDailyKg => baselineEmissionsKgDay;
  double get projectedDailyKg => projectedEmissionsKgDay;
  double get annualReductionKg => annualReductionTco2e * 1000.0;
  double get financialSavingsUsdAnnual => estimatedAnnualFinancialSavingsUsd;
  double get fuelSavingsUsdAnnual =>
      categoryBreakdowns['transportation']?.annualSavingsUsd ??
      (estimatedAnnualFinancialSavingsUsd * 0.65);
  double get electricitySavingsUsdAnnual =>
      categoryBreakdowns['electricity']?.annualSavingsUsd ??
      (estimatedAnnualFinancialSavingsUsd * 0.25);
  double get carbonCostSavingsUsdAnnual =>
      estimatedAnnualFinancialSavingsUsd * 0.10;

  ProjectedBreakdownKg get projectedBreakdownKg => ProjectedBreakdownKg(
    transportationDaily:
        categoryBreakdowns['transportation']?.projectedKgDay ??
        (projectedEmissionsKgDay * 0.45),
    electricityDaily:
        categoryBreakdowns['electricity']?.projectedKgDay ??
        (projectedEmissionsKgDay * 0.35),
    dietDaily:
        categoryBreakdowns['diet']?.projectedKgDay ??
        (projectedEmissionsKgDay * 0.15),
    flightsDaily:
        categoryBreakdowns['flights']?.projectedKgDay ??
        (projectedEmissionsKgDay * 0.05),
  );
}

class ProjectedBreakdownKg {
  final double transportationDaily;
  final double electricityDaily;
  final double dietDaily;
  final double flightsDaily;

  const ProjectedBreakdownKg({
    required this.transportationDaily,
    required this.electricityDaily,
    required this.dietDaily,
    required this.flightsDaily,
  });
}

class SavedScenarioModel {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final ScenarioVariables variables;
  final double baselineEmissionsKgDay;
  final double projectedEmissionsKgDay;
  final double dailyReductionKg;
  final double percentageReduction;
  final double annualSavingsUsd;
  final double fiveYearSavingsUsd;
  final bool isFavorite;
  final bool isBaseline;

  SavedScenarioModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.variables,
    required this.baselineEmissionsKgDay,
    required this.projectedEmissionsKgDay,
    required this.dailyReductionKg,
    required this.percentageReduction,
    required this.annualSavingsUsd,
    required this.fiveYearSavingsUsd,
    required this.isFavorite,
    required this.isBaseline,
  });

  factory SavedScenarioModel.fromJson(Map<String, dynamic> json) {
    return SavedScenarioModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      name: json['name'] as String? ?? 'Custom Scenario',
      description: json['description'] as String?,
      variables: ScenarioVariables.fromJson(
        json['variables'] as Map<String, dynamic>? ?? {},
      ),
      baselineEmissionsKgDay:
          (json['baseline_emissions_kg_day'] as num?)?.toDouble() ?? 0.0,
      projectedEmissionsKgDay:
          (json['projected_emissions_kg_day'] as num?)?.toDouble() ?? 0.0,
      dailyReductionKg: (json['daily_reduction_kg'] as num?)?.toDouble() ?? 0.0,
      percentageReduction:
          (json['percentage_reduction'] as num?)?.toDouble() ?? 0.0,
      annualSavingsUsd: (json['annual_savings_usd'] as num?)?.toDouble() ?? 0.0,
      fiveYearSavingsUsd:
          (json['five_year_savings_usd'] as num?)?.toDouble() ?? 0.0,
      isFavorite: json['is_favorite'] as bool? ?? false,
      isBaseline: json['is_baseline'] as bool? ?? false,
    );
  }
}
