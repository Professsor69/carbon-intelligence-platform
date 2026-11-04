class TargetMilestoneModel {
  final String id;
  final String targetId;
  final int milestoneYear;
  final double expectedReductionPercentage;
  final double targetEmissionsTco2e;
  final double? actualEmissionsTco2e;
  final bool isAchieved;
  final Map<String, dynamic>? metadataJson;

  const TargetMilestoneModel({
    required this.id,
    required this.targetId,
    required this.milestoneYear,
    required this.expectedReductionPercentage,
    required this.targetEmissionsTco2e,
    this.actualEmissionsTco2e,
    this.isAchieved = false,
    this.metadataJson,
  });

  factory TargetMilestoneModel.fromJson(Map<String, dynamic> json) {
    return TargetMilestoneModel(
      id: json['id'] as String? ?? '',
      targetId: json['target_id'] as String? ?? '',
      milestoneYear: (json['milestone_year'] as num?)?.toInt() ?? 2025,
      expectedReductionPercentage: (json['expected_reduction_percentage'] as num?)?.toDouble() ?? 0.0,
      targetEmissionsTco2e: (json['target_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      actualEmissionsTco2e: (json['actual_emissions_tco2e'] as num?)?.toDouble(),
      isAchieved: json['is_achieved'] as bool? ?? false,
      metadataJson: json['metadata_json'] as Map<String, dynamic>?,
    );
  }
}

class ReductionTargetModel {
  final String id;
  final String organizationId;
  final String? unitId;
  final String unitName;
  final String name;
  final String? description;
  final String? scope;
  final String? category;
  final String targetType;
  final String? intensityMetric;
  final String? intensityUnit;
  final int baselineYear;
  final String? baselinePeriod;
  final double baselineValue;
  final int targetYear;
  final String? targetPeriod;
  final double targetReductionPercentage;
  final double targetValue;
  final String pathwayType;
  final String status;
  final String scope2Method;
  final List<TargetMilestoneModel> milestones;

  const ReductionTargetModel({
    required this.id,
    required this.organizationId,
    this.unitId,
    required this.unitName,
    required this.name,
    this.description,
    this.scope,
    this.category,
    required this.targetType,
    this.intensityMetric,
    this.intensityUnit,
    required this.baselineYear,
    this.baselinePeriod,
    required this.baselineValue,
    required this.targetYear,
    this.targetPeriod,
    required this.targetReductionPercentage,
    required this.targetValue,
    required this.pathwayType,
    required this.status,
    required this.scope2Method,
    this.milestones = const [],
  });

  factory ReductionTargetModel.fromJson(Map<String, dynamic> json) {
    final rawMilestones = json['milestones'] as List<dynamic>? ?? [];
    return ReductionTargetModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      unitName: json['unit_name'] as String? ?? 'Organization-Wide',
      name: json['name'] as String? ?? 'Unnamed Target',
      description: json['description'] as String?,
      scope: json['scope'] as String?,
      category: json['category'] as String?,
      targetType: json['target_type'] as String? ?? 'ABSOLUTE',
      intensityMetric: json['intensity_metric'] as String?,
      intensityUnit: json['intensity_unit'] as String?,
      baselineYear: (json['baseline_year'] as num?)?.toInt() ?? 2024,
      baselinePeriod: json['baseline_period'] as String?,
      baselineValue: (json['baseline_value'] as num?)?.toDouble() ?? 0.0,
      targetYear: (json['target_year'] as num?)?.toInt() ?? 2030,
      targetPeriod: json['target_period'] as String?,
      targetReductionPercentage: (json['target_reduction_percentage'] as num?)?.toDouble() ?? 0.0,
      targetValue: (json['target_value'] as num?)?.toDouble() ?? 0.0,
      pathwayType: json['pathway_type'] as String? ?? 'LINEAR',
      status: json['status'] as String? ?? 'ACTIVE',
      scope2Method: json['scope2_method'] as String? ?? 'LOCATION_BASED',
      milestones: rawMilestones
          .map((m) => TargetMilestoneModel.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ScopeProgressItemModel {
  final String scope;
  final double baselineEmissionsTco2e;
  final double currentEmissionsTco2e;
  final double reductionAchievedTco2e;
  final double reductionPercentage;

  const ScopeProgressItemModel({
    required this.scope,
    required this.baselineEmissionsTco2e,
    required this.currentEmissionsTco2e,
    required this.reductionAchievedTco2e,
    required this.reductionPercentage,
  });

  factory ScopeProgressItemModel.fromJson(Map<String, dynamic> json) {
    return ScopeProgressItemModel(
      scope: json['scope'] as String? ?? 'SCOPE_1',
      baselineEmissionsTco2e: (json['baseline_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      currentEmissionsTco2e: (json['current_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      reductionAchievedTco2e: (json['reduction_achieved_tco2e'] as num?)?.toDouble() ?? 0.0,
      reductionPercentage: (json['reduction_percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class TargetProgressModel {
  final String targetId;
  final String targetName;
  final String organizationId;
  final String? unitId;
  final int baselineYear;
  final double baselineEmissionsTco2e;
  final int targetYear;
  final double targetEmissionsTco2e;
  final int currentYear;
  final double currentActualEmissionsTco2e;
  final double expectedMilestoneEmissionsTco2e;
  final double reductionAchievedTco2e;
  final double reductionAchievedPercentage;
  final double reductionRemainingTco2e;
  final double targetAchievementPercentage;
  final String status;
  final String scope2Method;
  final List<ScopeProgressItemModel> scopeBreakdown;
  final String dataSource;

  const TargetProgressModel({
    required this.targetId,
    required this.targetName,
    required this.organizationId,
    this.unitId,
    required this.baselineYear,
    required this.baselineEmissionsTco2e,
    required this.targetYear,
    required this.targetEmissionsTco2e,
    required this.currentYear,
    required this.currentActualEmissionsTco2e,
    required this.expectedMilestoneEmissionsTco2e,
    required this.reductionAchievedTco2e,
    required this.reductionAchievedPercentage,
    required this.reductionRemainingTco2e,
    required this.targetAchievementPercentage,
    required this.status,
    required this.scope2Method,
    this.scopeBreakdown = const [],
    required this.dataSource,
  });

  factory TargetProgressModel.fromJson(Map<String, dynamic> json) {
    final rawScopes = json['scope_breakdown'] as List<dynamic>? ?? [];
    return TargetProgressModel(
      targetId: json['target_id'] as String? ?? '',
      targetName: json['target_name'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      baselineYear: (json['baseline_year'] as num?)?.toInt() ?? 2024,
      baselineEmissionsTco2e: (json['baseline_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      targetYear: (json['target_year'] as num?)?.toInt() ?? 2030,
      targetEmissionsTco2e: (json['target_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      currentYear: (json['current_year'] as num?)?.toInt() ?? 2025,
      currentActualEmissionsTco2e: (json['current_actual_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      expectedMilestoneEmissionsTco2e: (json['expected_milestone_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      reductionAchievedTco2e: (json['reduction_achieved_tco2e'] as num?)?.toDouble() ?? 0.0,
      reductionAchievedPercentage: (json['reduction_achieved_percentage'] as num?)?.toDouble() ?? 0.0,
      reductionRemainingTco2e: (json['reduction_remaining_tco2e'] as num?)?.toDouble() ?? 0.0,
      targetAchievementPercentage: (json['target_achievement_percentage'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'ON_TRACK',
      scope2Method: json['scope2_method'] as String? ?? 'LOCATION_BASED',
      scopeBreakdown: rawScopes.map((s) => ScopeProgressItemModel.fromJson(s as Map<String, dynamic>)).toList(),
      dataSource: json['data_source'] as String? ?? 'PHASE_3_VERIFIED_LEDGER_ONLY',
    );
  }
}

class ScenarioInterventionModel {
  final String id;
  final String scenarioId;
  final String organizationId;
  final String? unitId;
  final String unitName;
  final String name;
  final String interventionType;
  final String scope;
  final String category;
  final int startYear;
  final int completionYear;
  final double baselineEmissionsTco2e;
  final double reductionPercentage;
  final double annualReductionTco2e;
  final double cumulativeReductionTco2e;
  final double? capex;
  final double? annualOpexSavings;
  final double? annualOpexCost;
  final double? paybackPeriodYears;
  final double? npv;
  final double? costPerTco2eAvoided;
  final bool isEligible;
  final String? eligibilityReason;
  final Map<String, dynamic>? assumptionsJson;

  const ScenarioInterventionModel({
    required this.id,
    required this.scenarioId,
    required this.organizationId,
    this.unitId,
    required this.unitName,
    required this.name,
    required this.interventionType,
    required this.scope,
    required this.category,
    required this.startYear,
    required this.completionYear,
    required this.baselineEmissionsTco2e,
    required this.reductionPercentage,
    required this.annualReductionTco2e,
    required this.cumulativeReductionTco2e,
    this.capex,
    this.annualOpexSavings,
    this.annualOpexCost,
    this.paybackPeriodYears,
    this.npv,
    this.costPerTco2eAvoided,
    this.isEligible = true,
    this.eligibilityReason,
    this.assumptionsJson,
  });

  factory ScenarioInterventionModel.fromJson(Map<String, dynamic> json) {
    return ScenarioInterventionModel(
      id: json['id'] as String? ?? '',
      scenarioId: json['scenario_id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      unitName: json['unit_name'] as String? ?? 'Corporate HQ / Unassigned',
      name: json['name'] as String? ?? 'Unnamed Intervention',
      interventionType: json['intervention_type'] as String? ?? 'CUSTOM',
      scope: json['scope'] as String? ?? 'SCOPE_1',
      category: json['category'] as String? ?? '',
      startYear: (json['start_year'] as num?)?.toInt() ?? 2025,
      completionYear: (json['completion_year'] as num?)?.toInt() ?? 2025,
      baselineEmissionsTco2e: (json['baseline_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      reductionPercentage: (json['reduction_percentage'] as num?)?.toDouble() ?? 0.0,
      annualReductionTco2e: (json['annual_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      cumulativeReductionTco2e: (json['cumulative_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      capex: (json['capex'] as num?)?.toDouble(),
      annualOpexSavings: (json['annual_opex_savings'] as num?)?.toDouble(),
      annualOpexCost: (json['annual_opex_cost'] as num?)?.toDouble(),
      paybackPeriodYears: (json['payback_period_years'] as num?)?.toDouble(),
      npv: (json['npv'] as num?)?.toDouble(),
      costPerTco2eAvoided: (json['cost_per_tco2e_avoided'] as num?)?.toDouble(),
      isEligible: json['is_eligible'] as bool? ?? true,
      eligibilityReason: json['eligibility_reason'] as String?,
      assumptionsJson: json['assumptions_json'] as Map<String, dynamic>?,
    );
  }
}

class AnnualPathwayPointModel {
  final int year;
  final double baselineEmissionsTco2e;
  final double simulatedEmissionsTco2e;
  final double annualReductionTco2e;
  final double cumulativeReductionTco2e;
  final int activeInterventionsCount;

  const AnnualPathwayPointModel({
    required this.year,
    required this.baselineEmissionsTco2e,
    required this.simulatedEmissionsTco2e,
    required this.annualReductionTco2e,
    required this.cumulativeReductionTco2e,
    required this.activeInterventionsCount,
  });

  factory AnnualPathwayPointModel.fromJson(Map<String, dynamic> json) {
    return AnnualPathwayPointModel(
      year: (json['year'] as num?)?.toInt() ?? 2024,
      baselineEmissionsTco2e: (json['baseline_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      simulatedEmissionsTco2e: (json['simulated_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      annualReductionTco2e: (json['annual_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      cumulativeReductionTco2e: (json['cumulative_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      activeInterventionsCount: (json['active_interventions_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class OverlapWarningModel {
  final String scope;
  final String category;
  final String? unitId;
  final List<String> interventionsInvolved;
  final double nominalReductionTco2e;
  final double adjustedReductionTco2e;
  final double overlapDifferenceTco2e;
  final String explanation;

  const OverlapWarningModel({
    required this.scope,
    required this.category,
    this.unitId,
    required this.interventionsInvolved,
    required this.nominalReductionTco2e,
    required this.adjustedReductionTco2e,
    required this.overlapDifferenceTco2e,
    required this.explanation,
  });

  factory OverlapWarningModel.fromJson(Map<String, dynamic> json) {
    final rawItvs = json['interventions_involved'] as List<dynamic>? ?? [];
    return OverlapWarningModel(
      scope: json['scope'] as String? ?? '',
      category: json['category'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      interventionsInvolved: rawItvs.map((e) => e.toString()).toList(),
      nominalReductionTco2e: (json['nominal_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      adjustedReductionTco2e: (json['adjusted_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      overlapDifferenceTco2e: (json['overlap_difference_tco2e'] as num?)?.toDouble() ?? 0.0,
      explanation: json['explanation'] as String? ?? '',
    );
  }
}

class FinancialAssessmentModel {
  final String currency;
  final bool isComplete;
  final List<String> missingInputs;
  final double? totalCapex;
  final double? totalAnnualOpexSavings;
  final double? netAnnualSavings;
  final double? paybackPeriodYears;
  final double? npv;
  final double? costPerTco2eAvoided;
  final double cumulativeTco2eAvoided;

  const FinancialAssessmentModel({
    required this.currency,
    required this.isComplete,
    this.missingInputs = const [],
    this.totalCapex,
    this.totalAnnualOpexSavings,
    this.netAnnualSavings,
    this.paybackPeriodYears,
    this.npv,
    this.costPerTco2eAvoided,
    required this.cumulativeTco2eAvoided,
  });

  factory FinancialAssessmentModel.fromJson(Map<String, dynamic> json) {
    final rawMissing = json['missing_inputs'] as List<dynamic>? ?? [];
    return FinancialAssessmentModel(
      currency: json['currency'] as String? ?? 'INR',
      isComplete: json['is_complete'] as bool? ?? false,
      missingInputs: rawMissing.map((e) => e.toString()).toList(),
      totalCapex: (json['total_capex'] as num?)?.toDouble(),
      totalAnnualOpexSavings: (json['total_annual_opex_savings'] as num?)?.toDouble(),
      netAnnualSavings: (json['net_annual_savings'] as num?)?.toDouble(),
      paybackPeriodYears: (json['payback_period_years'] as num?)?.toDouble(),
      npv: (json['npv'] as num?)?.toDouble(),
      costPerTco2eAvoided: (json['cost_per_tco2e_avoided'] as num?)?.toDouble(),
      cumulativeTco2eAvoided: (json['cumulative_tco2e_avoided'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class SimulationResultModel {
  final String scenarioId;
  final String scenarioName;
  final String organizationId;
  final String scope2Method;
  final int baselineYear;
  final int targetYear;
  final double baselineEmissionsTco2e;
  final double targetYearSimulatedEmissionsTco2e;
  final double totalAnnualReductionTco2e;
  final double totalCumulativeReductionTco2e;
  final double reductionPercentage;
  final List<AnnualPathwayPointModel> pathway;
  final List<OverlapWarningModel> overlapsDetected;
  final FinancialAssessmentModel financialAssessment;
  final int interventionsCount;

  const SimulationResultModel({
    required this.scenarioId,
    required this.scenarioName,
    required this.organizationId,
    required this.scope2Method,
    required this.baselineYear,
    required this.targetYear,
    required this.baselineEmissionsTco2e,
    required this.targetYearSimulatedEmissionsTco2e,
    required this.totalAnnualReductionTco2e,
    required this.totalCumulativeReductionTco2e,
    required this.reductionPercentage,
    this.pathway = const [],
    this.overlapsDetected = const [],
    required this.financialAssessment,
    required this.interventionsCount,
  });

  factory SimulationResultModel.fromJson(Map<String, dynamic> json) {
    final rawPathway = json['pathway'] as List<dynamic>? ?? [];
    final rawOverlaps = json['overlaps_detected'] as List<dynamic>? ?? [];
    final rawFin = json['financial_assessment'] as Map<String, dynamic>? ?? {};

    return SimulationResultModel(
      scenarioId: json['scenario_id'] as String? ?? '',
      scenarioName: json['scenario_name'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      scope2Method: json['scope2_method'] as String? ?? 'LOCATION_BASED',
      baselineYear: (json['baseline_year'] as num?)?.toInt() ?? 2024,
      targetYear: (json['target_year'] as num?)?.toInt() ?? 2030,
      baselineEmissionsTco2e: (json['baseline_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      targetYearSimulatedEmissionsTco2e: (json['target_year_simulated_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      totalAnnualReductionTco2e: (json['total_annual_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      totalCumulativeReductionTco2e: (json['total_cumulative_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      reductionPercentage: (json['reduction_percentage'] as num?)?.toDouble() ?? 0.0,
      pathway: rawPathway.map((p) => AnnualPathwayPointModel.fromJson(p as Map<String, dynamic>)).toList(),
      overlapsDetected: rawOverlaps.map((o) => OverlapWarningModel.fromJson(o as Map<String, dynamic>)).toList(),
      financialAssessment: FinancialAssessmentModel.fromJson(rawFin),
      interventionsCount: (json['interventions_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class DecarbonizationScenarioModel {
  final String id;
  final String organizationId;
  final String? unitId;
  final String unitName;
  final String name;
  final String? description;
  final int baselineYear;
  final int targetYear;
  final String scope2Method;
  final String status;
  final String currency;
  final int currentVersion;
  final List<ScenarioInterventionModel> interventions;
  final SimulationResultModel? simulationResult;

  const DecarbonizationScenarioModel({
    required this.id,
    required this.organizationId,
    this.unitId,
    required this.unitName,
    required this.name,
    this.description,
    required this.baselineYear,
    required this.targetYear,
    required this.scope2Method,
    required this.status,
    required this.currency,
    required this.currentVersion,
    this.interventions = const [],
    this.simulationResult,
  });

  factory DecarbonizationScenarioModel.fromJson(Map<String, dynamic> json) {
    final rawItvs = json['interventions'] as List<dynamic>? ?? [];
    final rawSim = json['simulation_result'] as Map<String, dynamic>?;

    return DecarbonizationScenarioModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      unitName: json['unit_name'] as String? ?? 'Organization-Wide',
      name: json['name'] as String? ?? 'Unnamed Scenario',
      description: json['description'] as String?,
      baselineYear: (json['baseline_year'] as num?)?.toInt() ?? 2024,
      targetYear: (json['target_year'] as num?)?.toInt() ?? 2030,
      scope2Method: json['scope2_method'] as String? ?? 'LOCATION_BASED',
      status: json['status'] as String? ?? 'ACTIVE',
      currency: json['currency'] as String? ?? 'INR',
      currentVersion: (json['current_version'] as num?)?.toInt() ?? 1,
      interventions: rawItvs.map((i) => ScenarioInterventionModel.fromJson(i as Map<String, dynamic>)).toList(),
      simulationResult: rawSim != null ? SimulationResultModel.fromJson(rawSim) : null,
    );
  }
}

class InterventionTemplateItemModel {
  final String interventionType;
  final String title;
  final String description;
  final String defaultScope;
  final String defaultCategory;
  final String typicalReductionRange;
  final String typicalPaybackYears;
  final List<String> requiredInputs;
  final String assumptionsSummary;

  const InterventionTemplateItemModel({
    required this.interventionType,
    required this.title,
    required this.description,
    required this.defaultScope,
    required this.defaultCategory,
    required this.typicalReductionRange,
    required this.typicalPaybackYears,
    required this.requiredInputs,
    required this.assumptionsSummary,
  });

  factory InterventionTemplateItemModel.fromJson(Map<String, dynamic> json) {
    final rawInputs = json['required_inputs'] as List<dynamic>? ?? [];
    return InterventionTemplateItemModel(
      interventionType: json['intervention_type'] as String? ?? 'CUSTOM',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      defaultScope: json['default_scope'] as String? ?? 'SCOPE_1',
      defaultCategory: json['default_category'] as String? ?? '',
      typicalReductionRange: json['typical_reduction_range'] as String? ?? '',
      typicalPaybackYears: json['typical_payback_years'] as String? ?? '',
      requiredInputs: rawInputs.map((e) => e.toString()).toList(),
      assumptionsSummary: json['assumptions_summary'] as String? ?? '',
    );
  }
}

