/// Recommendations API — Dio layer
/// =================================
/// Task-702 / US-7
///
/// Mirrors the exact Dio pattern established in [PersonalApi]:
///   - Uses [ApiClient] singleton (injected or default)
///   - Throws typed [ApiException] on DioException
///   - No parsing logic outside of model factories

import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exceptions.dart';
import '../models/recommendation_model.dart';

class RecommendationsApi {
  final ApiClient _client;

  RecommendationsApi({ApiClient? client}) : _client = client ?? ApiClient();

  /// GET /api/v1/ai/recommendations
  ///
  /// Returns personalised AI-generated recommendations ranked by impact.
  /// At least 2 items guaranteed; up to [topN] (default 5).
  Future<RecommendationsResponse> getRecommendations({int topN = 5}) async {
    try {
      final response = await _client.dio.get(
        '/ai/recommendations',
        queryParameters: {'top_n': topN},
      );
      return RecommendationsResponse.fromJson(
          response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// POST /api/v1/ai/recommendations/{key}/apply
  ///
  /// Logs the user's intent to follow [recommendationKey].
  /// Idempotent — safe to call more than once for the same key.
  Future<ApplyRecommendationResult> applyRecommendation(
    String recommendationKey, {
    String? notes,
  }) async {
    try {
      final response = await _client.dio.post(
        '/ai/recommendations/$recommendationKey/apply',
        data: notes != null ? {'notes': notes} : {},
      );
      return ApplyRecommendationResult.fromJson(
          response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// GET /api/v1/ai/recommendations/applied
  ///
  /// Returns all recommendations the current user has applied,
  /// ordered most-recent first.
  Future<List<AppliedRecommendationItem>> getAppliedRecommendations() async {
    try {
      final response =
          await _client.dio.get('/ai/recommendations/applied');
      final list = (response.data as List<dynamic>)
          .map((e) =>
              AppliedRecommendationItem.fromJson(e as Map<String, dynamic>))
          .toList();
      return list;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// POST /api/v1/ai/recommendations/{key}/feedback (AC-07-05)
  Future<Map<String, dynamic>> submitFeedback(
    String recommendationKey, {
    required bool isRelevant,
    int? ratingScore,
    String? feedbackText,
  }) async {
    try {
      final response = await _client.dio.post(
        '/ai/recommendations/$recommendationKey/feedback',
        data: {
          'is_relevant': isRelevant,
          if (ratingScore != null) 'rating_score': ratingScore,
          if (feedbackText != null) 'feedback_text': feedbackText,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

