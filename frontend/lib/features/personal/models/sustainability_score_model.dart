import 'package:flutter/material.dart';

/// Sustainability Score Model (US-09-P: Personal Sustainability Scoring)
/// =====================================================================
/// Models normalized score 0-100, letter grade, factor contributions, and history.

class ScoreFactorModel {
  final String factorName;
  final double achievedScore;
  final double maxScore;
  final double weightPercentage;
  final String rating;
  final String description;

  ScoreFactorModel({
    required this.factorName,
    required this.achievedScore,
    required this.maxScore,
    required this.weightPercentage,
    required this.rating,
    required this.description,
  });

  factory ScoreFactorModel.fromJson(Map<String, dynamic> json) {
    return ScoreFactorModel(
      factorName: json['factor_name'] as String? ?? '',
      achievedScore: (json['achieved_score'] as num?)?.toDouble() ?? 0.0,
      maxScore: (json['max_score'] as num?)?.toDouble() ?? 40.0,
      weightPercentage: (json['weight_percentage'] as num?)?.toDouble() ?? 40.0,
      rating: json['rating'] as String? ?? 'Good',
      description: json['description'] as String? ?? '',
    );
  }

  Color get ratingColor {
    switch (rating.toLowerCase()) {
      case 'excellent':
        return const Color(0xFF059669); // Emerald
      case 'good':
        return const Color(0xFF2563EB); // Blue
      case 'fair':
        return const Color(0xFFD97706); // Amber
      default:
        return const Color(0xFFDC2626); // Red
    }
  }
}

class ScoreTrendPointModel {
  final String period;
  final int score;
  final String grade;
  final double emissionsDailyKg;

  ScoreTrendPointModel({
    required this.period,
    required this.score,
    required this.grade,
    required this.emissionsDailyKg,
  });

  factory ScoreTrendPointModel.fromJson(Map<String, dynamic> json) {
    return ScoreTrendPointModel(
      period: json['period'] as String? ?? '',
      score: (json['score'] as num?)?.toInt() ?? 50,
      grade: json['grade'] as String? ?? 'C',
      emissionsDailyKg: (json['emissions_daily_kg'] as num?)?.toDouble() ?? 10.0,
    );
  }
}

class SustainabilityScoreModel {
  final int score;
  final String grade;
  final bool isProvisional;
  final String periodDate;
  final String headline;
  final String explanation;
  final String primaryStrength;
  final String primaryImprovementArea;
  final List<ScoreFactorModel> factors;
  final List<ScoreTrendPointModel> historicalTrend;
  final int trackedDaysCount;
  final double dataConfidencePercentage;
  final String recalculatedAt;

  SustainabilityScoreModel({
    required this.score,
    required this.grade,
    required this.isProvisional,
    required this.periodDate,
    required this.headline,
    required this.explanation,
    required this.primaryStrength,
    required this.primaryImprovementArea,
    required this.factors,
    required this.historicalTrend,
    required this.trackedDaysCount,
    required this.dataConfidencePercentage,
    required this.recalculatedAt,
  });

  factory SustainabilityScoreModel.fromJson(Map<String, dynamic> json) {
    final factorsList = <ScoreFactorModel>[];
    if (json['factors'] is List) {
      for (final f in json['factors']) {
        if (f is Map<String, dynamic>) {
          factorsList.add(ScoreFactorModel.fromJson(f));
        }
      }
    }

    final trendsList = <ScoreTrendPointModel>[];
    if (json['historical_trend'] is List) {
      for (final t in json['historical_trend']) {
        if (t is Map<String, dynamic>) {
          trendsList.add(ScoreTrendPointModel.fromJson(t));
        }
      }
    }

    return SustainabilityScoreModel(
      score: (json['score'] as num?)?.toInt() ?? 68,
      grade: json['grade'] as String? ?? 'B',
      isProvisional: json['is_provisional'] as bool? ?? false,
      periodDate: json['period_date'] as String? ?? '',
      headline: json['headline'] as String? ?? 'Sustainability Performance',
      explanation: json['explanation'] as String? ?? '',
      primaryStrength: json['primary_strength'] as String? ?? 'Consistent Tracking',
      primaryImprovementArea: json['primary_improvement_area'] as String? ?? 'Reduce Car Driving',
      factors: factorsList,
      historicalTrend: trendsList,
      trackedDaysCount: (json['tracked_days_count'] as num?)?.toInt() ?? 14,
      dataConfidencePercentage: (json['data_confidence_percentage'] as num?)?.toDouble() ?? 85.0,
      recalculatedAt: json['recalculated_at'] as String? ?? '',
    );
  }

  Color get gradeColor {
    if (score >= 80) return const Color(0xFF059669); // Emerald A
    if (score >= 65) return const Color(0xFF2563EB); // Royal Blue B
    if (score >= 50) return const Color(0xFFD97706); // Amber C
    return const Color(0xFFDC2626); // Coral Red D/F
  }
}
