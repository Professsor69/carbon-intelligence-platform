import 'package:flutter/material.dart';

/// Personal Initiative & Attribution Model (US-10-P)
/// ==================================================

class TrendPointModel {
  final String date;
  final double emissionsKg;
  final bool isPostImplementation;
  final double movingAverage7d;

  TrendPointModel({
    required this.date,
    required this.emissionsKg,
    required this.isPostImplementation,
    required this.movingAverage7d,
  });

  factory TrendPointModel.fromJson(Map<String, dynamic> json) {
    return TrendPointModel(
      date: json['date'] as String? ?? '',
      emissionsKg: (json['emissions_kg'] as num?)?.toDouble() ?? 0.0,
      isPostImplementation: json['is_post_implementation'] as bool? ?? false,
      movingAverage7d: (json['moving_average_7d'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class InitiativeSummaryModel {
  final String id;
  final String title;
  final String? description;
  final String startDate;
  final String category;
  final String? recommendationKey;
  final double targetReductionPercentage;
  final String status;
  final double? estimatedDailySavingKg;
  final double? percentageReduction;
  final bool hasSufficientData;

  InitiativeSummaryModel({
    required this.id,
    required this.title,
    this.description,
    required this.startDate,
    required this.category,
    this.recommendationKey,
    required this.targetReductionPercentage,
    required this.status,
    this.estimatedDailySavingKg,
    this.percentageReduction,
    required this.hasSufficientData,
  });

  factory InitiativeSummaryModel.fromJson(Map<String, dynamic> json) {
    return InitiativeSummaryModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      startDate: json['start_date'] as String? ?? '',
      category: json['category'] as String? ?? 'transportation',
      recommendationKey: json['recommendation_key'] as String?,
      targetReductionPercentage: (json['target_reduction_percentage'] as num?)?.toDouble() ?? 20.0,
      status: json['status'] as String? ?? 'active',
      estimatedDailySavingKg: (json['estimated_daily_saving_kg'] as num?)?.toDouble(),
      percentageReduction: (json['percentage_reduction'] as num?)?.toDouble(),
      hasSufficientData: json['has_sufficient_data'] as bool? ?? false,
    );
  }

  Color get categoryColor {
    switch (category.toLowerCase()) {
      case 'transportation':
        return const Color(0xFF0EA5E9);
      case 'electricity':
        return const Color(0xFFF59E0B);
      case 'diet':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF6366F1);
    }
  }
}

class InitiativeAttributionReportModel {
  final String initiativeId;
  final String title;
  final String? description;
  final String startDate;
  final String category;
  final String? recommendationKey;
  final double targetReductionPercentage;
  final String status;
  final bool hasSufficientData;
  final int daysSinceStart;
  final String dataSufficiencyMessage;
  final String baselinePeriodLabel;
  final String postPeriodLabel;
  final double baselineDailyEmissionsKg;
  final double postDailyEmissionsKg;
  final double estimatedDailyReductionKg;
  final double estimatedAnnualReductionKg;
  final double actualPercentageReduction;
  final bool targetAchieved;
  final double attributionConfidencePercentage;
  final List<TrendPointModel> trendSeries;
  final String methodologyStatement;
  final String generatedAt;

  InitiativeAttributionReportModel({
    required this.initiativeId,
    required this.title,
    this.description,
    required this.startDate,
    required this.category,
    this.recommendationKey,
    required this.targetReductionPercentage,
    required this.status,
    required this.hasSufficientData,
    required this.daysSinceStart,
    required this.dataSufficiencyMessage,
    required this.baselinePeriodLabel,
    required this.postPeriodLabel,
    required this.baselineDailyEmissionsKg,
    required this.postDailyEmissionsKg,
    required this.estimatedDailyReductionKg,
    required this.estimatedAnnualReductionKg,
    required this.actualPercentageReduction,
    required this.targetAchieved,
    required this.attributionConfidencePercentage,
    required this.trendSeries,
    required this.methodologyStatement,
    required this.generatedAt,
  });

  factory InitiativeAttributionReportModel.fromJson(Map<String, dynamic> json) {
    final list = <TrendPointModel>[];
    if (json['trend_series'] is List) {
      for (final p in json['trend_series']) {
        if (p is Map<String, dynamic>) {
          list.add(TrendPointModel.fromJson(p));
        }
      }
    }

    return InitiativeAttributionReportModel(
      initiativeId: json['initiative_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      startDate: json['start_date'] as String? ?? '',
      category: json['category'] as String? ?? 'transportation',
      recommendationKey: json['recommendation_key'] as String?,
      targetReductionPercentage: (json['target_reduction_percentage'] as num?)?.toDouble() ?? 20.0,
      status: json['status'] as String? ?? 'active',
      hasSufficientData: json['has_sufficient_data'] as bool? ?? false,
      daysSinceStart: (json['days_since_start'] as num?)?.toInt() ?? 0,
      dataSufficiencyMessage: json['data_sufficiency_message'] as String? ?? '',
      baselinePeriodLabel: json['baseline_period_label'] as String? ?? '',
      postPeriodLabel: json['post_period_label'] as String? ?? '',
      baselineDailyEmissionsKg: (json['baseline_daily_emissions_kg'] as num?)?.toDouble() ?? 0.0,
      postDailyEmissionsKg: (json['post_daily_emissions_kg'] as num?)?.toDouble() ?? 0.0,
      estimatedDailyReductionKg: (json['estimated_daily_reduction_kg'] as num?)?.toDouble() ?? 0.0,
      estimatedAnnualReductionKg: (json['estimated_annual_reduction_kg'] as num?)?.toDouble() ?? 0.0,
      actualPercentageReduction: (json['actual_percentage_reduction'] as num?)?.toDouble() ?? 0.0,
      targetAchieved: json['target_achieved'] as bool? ?? false,
      attributionConfidencePercentage: (json['attribution_confidence_percentage'] as num?)?.toDouble() ?? 80.0,
      trendSeries: list,
      methodologyStatement: json['methodology_statement'] as String? ?? '',
      generatedAt: json['generated_at'] as String? ?? '',
    );
  }
}
