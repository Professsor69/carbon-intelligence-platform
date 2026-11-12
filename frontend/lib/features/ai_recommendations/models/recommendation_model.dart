/// Recommendation Model — Dart
/// ============================
/// Task-702 / US-7
///
/// Maps exactly to the backend schemas in `app/schemas/ai.py`:
///   - [RecommendationItem]         → RecommendationsResponse.recommendations[]
///   - [RecommendationsResponse]    → GET /api/v1/ai/recommendations
///   - [ApplyRecommendationResult]  → POST /api/v1/ai/recommendations/{key}/apply
///   - [AppliedRecommendationItem]  → GET /api/v1/ai/recommendations/applied
library;

class RecommendationItem {
  final String key;
  final String title;
  final String description;
  final String category;
  final String icon;
  final double estimatedSavingKgCo2ePerYear;
  final String effortLevel;
  final double? estimatedCostSavingUsdPerYear;
  final bool isApplied;
  final DateTime? appliedAt;
  final bool? userFeedbackIsRelevant;
  final int? userRating;

  const RecommendationItem({
    required this.key,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.estimatedSavingKgCo2ePerYear,
    required this.effortLevel,
    this.estimatedCostSavingUsdPerYear,
    this.isApplied = false,
    this.appliedAt,
    this.userFeedbackIsRelevant,
    this.userRating,
  });

  RecommendationItem copyWith({
    bool? isApplied,
    DateTime? appliedAt,
    bool? userFeedbackIsRelevant,
    int? userRating,
  }) {
    return RecommendationItem(
      key: key,
      title: title,
      description: description,
      category: category,
      icon: icon,
      estimatedSavingKgCo2ePerYear: estimatedSavingKgCo2ePerYear,
      effortLevel: effortLevel,
      estimatedCostSavingUsdPerYear: estimatedCostSavingUsdPerYear,
      isApplied: isApplied ?? this.isApplied,
      appliedAt: appliedAt ?? this.appliedAt,
      userFeedbackIsRelevant:
          userFeedbackIsRelevant ?? this.userFeedbackIsRelevant,
      userRating: userRating ?? this.userRating,
    );
  }

  factory RecommendationItem.fromJson(Map<String, dynamic> json) {
    return RecommendationItem(
      key: json['key'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      icon: json['icon'] as String,
      estimatedSavingKgCo2ePerYear:
          (json['estimated_saving_kg_co2e_per_year'] as num).toDouble(),
      effortLevel: json['effort_level'] as String,
      estimatedCostSavingUsdPerYear:
          (json['estimated_cost_saving_usd_per_year'] as num?)?.toDouble(),
      isApplied: json['is_applied'] as bool? ?? false,
      appliedAt: json['applied_at'] != null
          ? DateTime.tryParse(json['applied_at'] as String)
          : null,
      userFeedbackIsRelevant:
          (json['user_feedback_is_relevant'] ?? json['is_relevant']) as bool?,
      userRating:
          ((json['user_rating'] ?? json['user_feedback_rating']) as num?)
              ?.toInt(),
    );
  }

  int? get userFeedbackRating => userRating;
  bool? get isRelevant => userFeedbackIsRelevant;
}

class RecommendationsResponse {
  final List<RecommendationItem> recommendations;
  final int dataDaysAnalyzed;
  final bool isPersonalized;
  final DateTime generatedAt;
  final double overallRelevanceRatePercentage;

  const RecommendationsResponse({
    required this.recommendations,
    required this.dataDaysAnalyzed,
    required this.isPersonalized,
    required this.generatedAt,
    this.overallRelevanceRatePercentage = 85.0,
  });

  factory RecommendationsResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['recommendations'] as List<dynamic>)
        .map((e) => RecommendationItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return RecommendationsResponse(
      recommendations: list,
      dataDaysAnalyzed: json['data_days_analyzed'] as int? ?? 0,
      isPersonalized: json['is_personalized'] as bool? ?? false,
      generatedAt:
          DateTime.tryParse(json['generated_at'] as String? ?? '') ??
          DateTime.now(),
      overallRelevanceRatePercentage:
          (json['overall_relevance_rate_percentage'] as num?)?.toDouble() ??
          85.0,
    );
  }
}

class ApplyRecommendationResult {
  final String logId;
  final String recommendationKey;
  final String recommendationTitle;
  final String? category;
  final double? estimatedSavingKgCo2e;
  final String status;
  final DateTime appliedAt;
  final String message;
  final String? linkedInitiativeId;

  const ApplyRecommendationResult({
    required this.logId,
    required this.recommendationKey,
    required this.recommendationTitle,
    this.category,
    this.estimatedSavingKgCo2e,
    required this.status,
    required this.appliedAt,
    required this.message,
    this.linkedInitiativeId,
  });

  factory ApplyRecommendationResult.fromJson(Map<String, dynamic> json) {
    return ApplyRecommendationResult(
      logId: json['log_id'] as String,
      recommendationKey: json['recommendation_key'] as String,
      recommendationTitle: json['recommendation_title'] as String,
      category: json['category'] as String?,
      estimatedSavingKgCo2e: (json['estimated_saving_kg_co2e'] as num?)
          ?.toDouble(),
      status: json['status'] as String,
      appliedAt:
          DateTime.tryParse(json['applied_at'] as String? ?? '') ??
          DateTime.now(),
      message: json['message'] as String,
      linkedInitiativeId: json['linked_initiative_id'] as String?,
    );
  }
}

class AppliedRecommendationItem {
  final String id;
  final String recommendationKey;
  final String recommendationTitle;
  final String? category;
  final double? estimatedSavingKgCo2e;
  final String status;
  final DateTime appliedAt;
  final String? notes;

  const AppliedRecommendationItem({
    required this.id,
    required this.recommendationKey,
    required this.recommendationTitle,
    this.category,
    this.estimatedSavingKgCo2e,
    required this.status,
    required this.appliedAt,
    this.notes,
  });

  factory AppliedRecommendationItem.fromJson(Map<String, dynamic> json) {
    return AppliedRecommendationItem(
      id: json['id'] as String,
      recommendationKey: json['recommendation_key'] as String,
      recommendationTitle: json['recommendation_title'] as String,
      category: json['category'] as String?,
      estimatedSavingKgCo2e: (json['estimated_saving_kg_co2e'] as num?)
          ?.toDouble(),
      status: json['status'] as String,
      appliedAt:
          DateTime.tryParse(json['applied_at'] as String? ?? '') ??
          DateTime.now(),
      notes: json['notes'] as String?,
    );
  }
}
