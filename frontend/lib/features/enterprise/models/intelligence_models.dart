class ScopeCategoryHotspotModel {
  final String scope;
  final String category;
  final double emissionsTco2e;
  final double percentageContribution;
  final int entriesCount;
  final int rank;

  const ScopeCategoryHotspotModel({
    required this.scope,
    required this.category,
    required this.emissionsTco2e,
    required this.percentageContribution,
    required this.entriesCount,
    required this.rank,
  });

  factory ScopeCategoryHotspotModel.fromJson(Map<String, dynamic> json) {
    return ScopeCategoryHotspotModel(
      scope: json['scope'] as String? ?? 'SCOPE_1',
      category: json['category'] as String? ?? '',
      emissionsTco2e: (json['emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      percentageContribution: (json['percentage_contribution'] as num?)?.toDouble() ?? 0.0,
      entriesCount: (json['entries_count'] as num?)?.toInt() ?? 0,
      rank: (json['rank'] as num?)?.toInt() ?? 1,
    );
  }
}

class UnitHotspotModel {
  final String? unitId;
  final String unitName;
  final String? unitType;
  final double emissionsTco2e;
  final double percentageContribution;
  final int rank;

  const UnitHotspotModel({
    this.unitId,
    required this.unitName,
    this.unitType,
    required this.emissionsTco2e,
    required this.percentageContribution,
    required this.rank,
  });

  factory UnitHotspotModel.fromJson(Map<String, dynamic> json) {
    return UnitHotspotModel(
      unitId: json['unit_id'] as String?,
      unitName: json['unit_name'] as String? ?? 'Unknown Unit',
      unitType: json['unit_type'] as String?,
      emissionsTco2e: (json['emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      percentageContribution: (json['percentage_contribution'] as num?)?.toDouble() ?? 0.0,
      rank: (json['rank'] as num?)?.toInt() ?? 1,
    );
  }
}

class SourceHotspotModel {
  final String ledgerId;
  final String? activityId;
  final String sourceName;
  final String scope;
  final String category;
  final double emissionsTco2e;
  final double percentageContribution;
  final String? activityDate;

  const SourceHotspotModel({
    required this.ledgerId,
    this.activityId,
    required this.sourceName,
    required this.scope,
    required this.category,
    required this.emissionsTco2e,
    required this.percentageContribution,
    this.activityDate,
  });

  factory SourceHotspotModel.fromJson(Map<String, dynamic> json) {
    return SourceHotspotModel(
      ledgerId: json['ledger_id'] as String? ?? '',
      activityId: json['activity_id'] as String?,
      sourceName: json['source_name'] as String? ?? 'Emission Source',
      scope: json['scope'] as String? ?? '',
      category: json['category'] as String? ?? '',
      emissionsTco2e: (json['emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      percentageContribution: (json['percentage_contribution'] as num?)?.toDouble() ?? 0.0,
      activityDate: json['activity_date'] as String?,
    );
  }
}

class PeriodVarianceModel {
  final String currentPeriod;
  final String? previousPeriod;
  final double currentEmissionsTco2e;
  final double? previousEmissionsTco2e;
  final double? absoluteChangeTco2e;
  final double? percentageChange;

  const PeriodVarianceModel({
    required this.currentPeriod,
    this.previousPeriod,
    required this.currentEmissionsTco2e,
    this.previousEmissionsTco2e,
    this.absoluteChangeTco2e,
    this.percentageChange,
  });

  factory PeriodVarianceModel.fromJson(Map<String, dynamic> json) {
    return PeriodVarianceModel(
      currentPeriod: json['current_period'] as String? ?? '',
      previousPeriod: json['previous_period'] as String?,
      currentEmissionsTco2e: (json['current_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      previousEmissionsTco2e: (json['previous_emissions_tco2e'] as num?)?.toDouble(),
      absoluteChangeTco2e: (json['absolute_change_tco2e'] as num?)?.toDouble(),
      percentageChange: (json['percentage_change'] as num?)?.toDouble(),
    );
  }
}

class ConcentrationModel {
  final double top20PercentContribution;
  final int totalSourcesCount;
  final int topSourcesCount;
  final bool isConcentrated;

  const ConcentrationModel({
    required this.top20PercentContribution,
    required this.totalSourcesCount,
    required this.topSourcesCount,
    required this.isConcentrated,
  });

  factory ConcentrationModel.fromJson(Map<String, dynamic> json) {
    return ConcentrationModel(
      top20PercentContribution: (json['top_20_percent_contribution'] as num?)?.toDouble() ?? 0.0,
      totalSourcesCount: (json['total_sources_count'] as num?)?.toInt() ?? 0,
      topSourcesCount: (json['top_sources_count'] as num?)?.toInt() ?? 0,
      isConcentrated: json['is_concentrated'] as bool? ?? false,
    );
  }
}

class HotspotsResponseModel {
  final String organizationId;
  final String? reportingPeriod;
  final String accountingBasis;
  final double totalEmissionsTco2e;
  final bool hasSufficientData;
  final String? dataNote;
  final List<ScopeCategoryHotspotModel> scopeHotspots;
  final List<UnitHotspotModel> unitHotspots;
  final List<SourceHotspotModel> topSources;
  final PeriodVarianceModel? periodVariance;
  final ConcentrationModel? concentration;
  final DateTime generatedAt;

  const HotspotsResponseModel({
    required this.organizationId,
    this.reportingPeriod,
    this.accountingBasis = 'LOCATION_BASED',
    required this.totalEmissionsTco2e,
    required this.hasSufficientData,
    this.dataNote,
    this.scopeHotspots = const [],
    this.unitHotspots = const [],
    this.topSources = const [],
    this.periodVariance,
    this.concentration,
    required this.generatedAt,
  });

  factory HotspotsResponseModel.fromJson(Map<String, dynamic> json) {
    return HotspotsResponseModel(
      organizationId: json['organization_id'] as String? ?? '',
      reportingPeriod: json['reporting_period'] as String?,
      accountingBasis: json['accounting_basis'] as String? ?? 'LOCATION_BASED',
      totalEmissionsTco2e: (json['total_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      hasSufficientData: json['has_sufficient_data'] as bool? ?? false,
      dataNote: json['data_note'] as String?,
      scopeHotspots: (json['scope_hotspots'] as List<dynamic>?)
              ?.map((e) => ScopeCategoryHotspotModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      unitHotspots: (json['unit_hotspots'] as List<dynamic>?)
              ?.map((e) => UnitHotspotModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      topSources: (json['top_sources'] as List<dynamic>?)
              ?.map((e) => SourceHotspotModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      periodVariance: json['period_variance'] != null
          ? PeriodVarianceModel.fromJson(Map<String, dynamic>.from(json['period_variance'] as Map))
          : null,
      concentration: json['concentration'] != null
          ? ConcentrationModel.fromJson(Map<String, dynamic>.from(json['concentration'] as Map))
          : null,
      generatedAt: json['generated_at'] != null
          ? DateTime.tryParse(json['generated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class PeriodTrendPointModel {
  final String period;
  final double totalTco2e;
  final double scope1Tco2e;
  final double scope2LocationTco2e;
  final double scope2MarketTco2e;
  final double scope3Tco2e;
  final Map<String, double> categoryBreakdown;

  const PeriodTrendPointModel({
    required this.period,
    required this.totalTco2e,
    required this.scope1Tco2e,
    required this.scope2LocationTco2e,
    required this.scope2MarketTco2e,
    required this.scope3Tco2e,
    this.categoryBreakdown = const {},
  });

  factory PeriodTrendPointModel.fromJson(Map<String, dynamic> json) {
    final catMap = <String, double>{};
    if (json['category_breakdown'] is Map) {
      (json['category_breakdown'] as Map).forEach((k, v) {
        catMap[k.toString()] = (v as num?)?.toDouble() ?? 0.0;
      });
    }
    return PeriodTrendPointModel(
      period: json['period'] as String? ?? '',
      totalTco2e: (json['total_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope1Tco2e: (json['scope_1_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope2LocationTco2e: (json['scope_2_location_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope2MarketTco2e: (json['scope_2_market_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope3Tco2e: (json['scope_3_tco2e'] as num?)?.toDouble() ?? 0.0,
      categoryBreakdown: catMap,
    );
  }
}

class IntensityMetricModel {
  final String metricName;
  final String denominatorName;
  final String denominatorUnit;
  final double denominatorValue;
  final double intensityValue;
  final String intensityUnit;

  const IntensityMetricModel({
    required this.metricName,
    required this.denominatorName,
    required this.denominatorUnit,
    required this.denominatorValue,
    required this.intensityValue,
    required this.intensityUnit,
  });

  factory IntensityMetricModel.fromJson(Map<String, dynamic> json) {
    return IntensityMetricModel(
      metricName: json['metric_name'] as String? ?? '',
      denominatorName: json['denominator_name'] as String? ?? '',
      denominatorUnit: json['denominator_unit'] as String? ?? '',
      denominatorValue: (json['denominator_value'] as num?)?.toDouble() ?? 0.0,
      intensityValue: (json['intensity_value'] as num?)?.toDouble() ?? 0.0,
      intensityUnit: json['intensity_unit'] as String? ?? '',
    );
  }
}

class TrendsResponseModel {
  final String organizationId;
  final String frequency;
  final String accountingBasis;
  final List<PeriodTrendPointModel> trends;
  final List<IntensityMetricModel> intensityMetrics;
  final Map<String, List<Map<String, dynamic>>> unitBreakdowns;
  final DateTime generatedAt;

  const TrendsResponseModel({
    required this.organizationId,
    required this.frequency,
    this.accountingBasis = 'LOCATION_BASED',
    this.trends = const [],
    this.intensityMetrics = const [],
    this.unitBreakdowns = const {},
    required this.generatedAt,
  });

  factory TrendsResponseModel.fromJson(Map<String, dynamic> json) {
    return TrendsResponseModel(
      organizationId: json['organization_id'] as String? ?? '',
      frequency: json['frequency'] as String? ?? 'monthly',
      accountingBasis: json['accounting_basis'] as String? ?? 'LOCATION_BASED',
      trends: (json['trends'] as List<dynamic>?)
              ?.map((e) => PeriodTrendPointModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      intensityMetrics: (json['intensity_metrics'] as List<dynamic>?)
              ?.map((e) => IntensityMetricModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      unitBreakdowns: {},
      generatedAt: json['generated_at'] != null
          ? DateTime.tryParse(json['generated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class ForecastDataPointModel {
  final String forecastPeriod;
  final double predictedTco2e;
  final double? lowerBound80;
  final double? upperBound80;
  final double? lowerBound95;
  final double? upperBound95;

  const ForecastDataPointModel({
    required this.forecastPeriod,
    required this.predictedTco2e,
    this.lowerBound80,
    this.upperBound80,
    this.lowerBound95,
    this.upperBound95,
  });

  factory ForecastDataPointModel.fromJson(Map<String, dynamic> json) {
    return ForecastDataPointModel(
      forecastPeriod: json['forecast_period'] as String? ?? '',
      predictedTco2e: (json['predicted_tco2e'] as num?)?.toDouble() ?? 0.0,
      lowerBound80: (json['lower_bound_80'] as num?)?.toDouble(),
      upperBound80: (json['upper_bound_80'] as num?)?.toDouble(),
      lowerBound95: (json['lower_bound_95'] as num?)?.toDouble(),
      upperBound95: (json['upper_bound_95'] as num?)?.toDouble(),
    );
  }
}

class ForecastEvaluationMetricsModel {
  final double? mae;
  final double? mape;
  final double? rmse;
  final int backtestPeriods;
  final String? selectedReason;

  const ForecastEvaluationMetricsModel({
    this.mae,
    this.mape,
    this.rmse,
    this.backtestPeriods = 0,
    this.selectedReason,
  });

  factory ForecastEvaluationMetricsModel.fromJson(Map<String, dynamic> json) {
    return ForecastEvaluationMetricsModel(
      mae: (json['mae'] as num?)?.toDouble(),
      mape: (json['mape'] as num?)?.toDouble(),
      rmse: (json['rmse'] as num?)?.toDouble(),
      backtestPeriods: (json['backtest_periods'] as num?)?.toInt() ?? 0,
      selectedReason: json['selected_reason'] as String?,
    );
  }
}

class ForecastResponseModel {
  final String organizationId;
  final String? unitId;
  final String? scope;
  final String accountingBasis;
  final String modelType;
  final String modelVersion;
  final String dataSufficiency;
  final String modelReliability;
  final String? sufficiencyReason;
  final String? trainingStartPeriod;
  final String? trainingEndPeriod;
  final int historicalDataPoints;
  final ForecastEvaluationMetricsModel? evaluationMetrics;
  final List<ForecastDataPointModel> forecastPoints;
  final List<Map<String, dynamic>> historicalPoints;
  final DateTime generatedAt;

  const ForecastResponseModel({
    required this.organizationId,
    this.unitId,
    this.scope,
    this.accountingBasis = 'LOCATION_BASED',
    required this.modelType,
    required this.modelVersion,
    required this.dataSufficiency,
    required this.modelReliability,
    this.sufficiencyReason,
    this.trainingStartPeriod,
    this.trainingEndPeriod,
    this.historicalDataPoints = 0,
    this.evaluationMetrics,
    this.forecastPoints = const [],
    this.historicalPoints = const [],
    required this.generatedAt,
  });

  factory ForecastResponseModel.fromJson(Map<String, dynamic> json) {
    return ForecastResponseModel(
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      scope: json['scope'] as String?,
      accountingBasis: json['accounting_basis'] as String? ?? 'LOCATION_BASED',
      modelType: json['model_type'] as String? ?? 'NONE',
      modelVersion: json['model_version'] as String? ?? '1.0.0',
      dataSufficiency: json['data_sufficiency'] as String? ?? 'SUFFICIENT',
      modelReliability: json['model_reliability'] as String? ?? 'HIGH',
      sufficiencyReason: json['sufficiency_reason'] as String?,
      trainingStartPeriod: json['training_start_period'] as String?,
      trainingEndPeriod: json['training_end_period'] as String?,
      historicalDataPoints: (json['historical_data_points'] as num?)?.toInt() ?? 0,
      evaluationMetrics: json['evaluation_metrics'] != null
          ? ForecastEvaluationMetricsModel.fromJson(Map<String, dynamic>.from(json['evaluation_metrics'] as Map))
          : null,
      forecastPoints: (json['forecast_points'] as List<dynamic>?)
              ?.map((e) => ForecastDataPointModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      historicalPoints: (json['historical_points'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      generatedAt: json['generated_at'] != null
          ? DateTime.tryParse(json['generated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class AnomalyItemModel {
  final String id;
  final String organizationId;
  final String? unitId;
  final String? unitName;
  final String? activityRecordId;
  final String? ledgerEntryId;
  final String scope;
  final String? category;
  final String reportingPeriod;
  final double observedValue;
  final double expectedBaseline;
  final double deviationPercentage;
  final String detectionMethod;
  final String severity;
  final String metricName;
  final String explanation;
  final String status;
  final DateTime createdAt;

  const AnomalyItemModel({
    required this.id,
    required this.organizationId,
    this.unitId,
    this.unitName,
    this.activityRecordId,
    this.ledgerEntryId,
    required this.scope,
    this.category,
    required this.reportingPeriod,
    required this.observedValue,
    required this.expectedBaseline,
    required this.deviationPercentage,
    required this.detectionMethod,
    required this.severity,
    required this.metricName,
    required this.explanation,
    required this.status,
    required this.createdAt,
  });

  factory AnomalyItemModel.fromJson(Map<String, dynamic> json) {
    return AnomalyItemModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      unitName: json['unit_name'] as String?,
      activityRecordId: json['activity_record_id'] as String?,
      ledgerEntryId: json['ledger_entry_id'] as String?,
      scope: json['scope'] as String? ?? 'SCOPE_1',
      category: json['category'] as String?,
      reportingPeriod: json['reporting_period'] as String? ?? '',
      observedValue: (json['observed_value'] as num?)?.toDouble() ?? 0.0,
      expectedBaseline: (json['expected_baseline'] as num?)?.toDouble() ?? 0.0,
      deviationPercentage: (json['deviation_percentage'] as num?)?.toDouble() ?? 0.0,
      detectionMethod: json['detection_method'] as String? ?? 'Z_SCORE',
      severity: json['severity'] as String? ?? 'LOW',
      metricName: json['metric_name'] as String? ?? 'emissions_tco2e',
      explanation: json['explanation'] as String? ?? '',
      status: json['status'] as String? ?? 'DETECTED',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class AnomaliesResponseModel {
  final String organizationId;
  final int totalCount;
  final int criticalCount;
  final int highCount;
  final int mediumCount;
  final int lowCount;
  final List<AnomalyItemModel> anomalies;
  final DateTime generatedAt;

  const AnomaliesResponseModel({
    required this.organizationId,
    required this.totalCount,
    required this.criticalCount,
    required this.highCount,
    required this.mediumCount,
    required this.lowCount,
    this.anomalies = const [],
    required this.generatedAt,
  });

  factory AnomaliesResponseModel.fromJson(Map<String, dynamic> json) {
    return AnomaliesResponseModel(
      organizationId: json['organization_id'] as String? ?? '',
      totalCount: (json['total_count'] as num?)?.toInt() ?? 0,
      criticalCount: (json['critical_count'] as num?)?.toInt() ?? 0,
      highCount: (json['high_count'] as num?)?.toInt() ?? 0,
      mediumCount: (json['medium_count'] as num?)?.toInt() ?? 0,
      lowCount: (json['low_count'] as num?)?.toInt() ?? 0,
      anomalies: (json['anomalies'] as List<dynamic>?)
              ?.map((e) => AnomalyItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      generatedAt: json['generated_at'] != null
          ? DateTime.tryParse(json['generated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class RecommendationItemModel {
  final String id;
  final String organizationId;
  final String? unitId;
  final String? unitName;
  final String scope;
  final String? category;
  final String accountingBasis;
  final String estimateType;
  final String opportunityType;
  final String title;
  final String description;
  final List<String> interventions;
  final double estimatedReductionTco2e;
  final double reductionPercentage;
  final String calculationBasis;
  final String assumptions;
  final String implementationComplexity;
  final String priority;
  final bool isAiGenerated;
  final String? aiExplanation;
  final List<String> supportingLedgerIds;
  final List<String> supportingActivityIds;
  final String status;
  final DateTime createdAt;

  const RecommendationItemModel({
    required this.id,
    required this.organizationId,
    this.unitId,
    this.unitName,
    required this.scope,
    this.category,
    this.accountingBasis = 'LOCATION_BASED',
    this.estimateType = 'SCENARIO_ESTIMATE',
    required this.opportunityType,
    required this.title,
    required this.description,
    this.interventions = const [],
    required this.estimatedReductionTco2e,
    required this.reductionPercentage,
    required this.calculationBasis,
    required this.assumptions,
    required this.implementationComplexity,
    required this.priority,
    required this.isAiGenerated,
    this.aiExplanation,
    this.supportingLedgerIds = const [],
    this.supportingActivityIds = const [],
    required this.status,
    required this.createdAt,
  });

  factory RecommendationItemModel.fromJson(Map<String, dynamic> json) {
    return RecommendationItemModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      unitName: json['unit_name'] as String?,
      scope: json['scope'] as String? ?? 'SCOPE_1',
      category: json['category'] as String?,
      accountingBasis: json['accounting_basis'] as String? ?? 'LOCATION_BASED',
      estimateType: json['estimate_type'] as String? ?? 'SCENARIO_ESTIMATE',
      opportunityType: json['opportunity_type'] as String? ?? 'GENERAL',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      interventions: (json['interventions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      estimatedReductionTco2e: (json['estimated_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      reductionPercentage: (json['reduction_percentage'] as num?)?.toDouble() ?? 0.0,
      calculationBasis: json['calculation_basis'] as String? ?? '',
      assumptions: json['assumptions'] as String? ?? '',
      implementationComplexity: json['implementation_complexity'] as String? ?? 'MEDIUM',
      priority: json['priority'] as String? ?? 'MEDIUM',
      isAiGenerated: json['is_ai_generated'] as bool? ?? false,
      aiExplanation: json['ai_explanation'] as String?,
      supportingLedgerIds: (json['supporting_ledger_ids'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      supportingActivityIds: (json['supporting_activity_ids'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      status: json['status'] as String? ?? 'PROPOSED',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class RecommendationsResponseModel {
  final String organizationId;
  final String accountingBasis;
  final String estimateType;
  final double totalPotentialReductionTco2e;
  final List<RecommendationItemModel> recommendations;
  final DateTime generatedAt;

  const RecommendationsResponseModel({
    required this.organizationId,
    this.accountingBasis = 'LOCATION_BASED',
    this.estimateType = 'SCENARIO_ESTIMATE',
    required this.totalPotentialReductionTco2e,
    this.recommendations = const [],
    required this.generatedAt,
  });

  factory RecommendationsResponseModel.fromJson(Map<String, dynamic> json) {
    return RecommendationsResponseModel(
      organizationId: json['organization_id'] as String? ?? '',
      accountingBasis: json['accounting_basis'] as String? ?? 'LOCATION_BASED',
      estimateType: json['estimate_type'] as String? ?? 'SCENARIO_ESTIMATE',
      totalPotentialReductionTco2e: (json['total_potential_reduction_tco2e'] as num?)?.toDouble() ?? 0.0,
      recommendations: (json['recommendations'] as List<dynamic>?)
              ?.map((e) => RecommendationItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      generatedAt: json['generated_at'] != null
          ? DateTime.tryParse(json['generated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class IntelligenceSummaryModel {
  final String organizationId;
  final String accountingBasis;
  final double totalOfficialEmissionsTco2e;
  final String? topHotspotCategory;
  final String? topHotspotScope;
  final double? topHotspotPercentage;
  final String? forecastNextPeriod;
  final double? forecastNextPredictedTco2e;
  final String? forecastReliability;
  final int activeAnomaliesCount;
  final int criticalAnomaliesCount;
  final double totalReductionPotentialTco2e;
  final int recommendationsCount;
  final DateTime generatedAt;

  const IntelligenceSummaryModel({
    required this.organizationId,
    this.accountingBasis = 'LOCATION_BASED',
    required this.totalOfficialEmissionsTco2e,
    this.topHotspotCategory,
    this.topHotspotScope,
    this.topHotspotPercentage,
    this.forecastNextPeriod,
    this.forecastNextPredictedTco2e,
    this.forecastReliability,
    this.activeAnomaliesCount = 0,
    this.criticalAnomaliesCount = 0,
    this.totalReductionPotentialTco2e = 0.0,
    this.recommendationsCount = 0,
    required this.generatedAt,
  });

  factory IntelligenceSummaryModel.fromJson(Map<String, dynamic> json) {
    return IntelligenceSummaryModel(
      organizationId: json['organization_id'] as String? ?? '',
      accountingBasis: json['accounting_basis'] as String? ?? 'LOCATION_BASED',
      totalOfficialEmissionsTco2e: (json['total_official_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      topHotspotCategory: json['top_hotspot_category'] as String?,
      topHotspotScope: json['top_hotspot_scope'] as String?,
      topHotspotPercentage: (json['top_hotspot_percentage'] as num?)?.toDouble(),
      forecastNextPeriod: json['forecast_next_period'] as String?,
      forecastNextPredictedTco2e: (json['forecast_next_predicted_tco2e'] as num?)?.toDouble(),
      forecastReliability: json['forecast_reliability'] as String?,
      activeAnomaliesCount: (json['active_anomalies_count'] as num?)?.toInt() ?? 0,
      criticalAnomaliesCount: (json['critical_anomalies_count'] as num?)?.toInt() ?? 0,
      totalReductionPotentialTco2e: (json['total_reduction_potential_tco2e'] as num?)?.toDouble() ?? 0.0,
      recommendationsCount: (json['recommendations_count'] as num?)?.toInt() ?? 0,
      generatedAt: json['generated_at'] != null
          ? DateTime.tryParse(json['generated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
