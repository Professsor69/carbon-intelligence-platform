import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exceptions.dart';
import '../models/personal_initiative_model.dart';

class PersonalInitiativesApi {
  final ApiClient _client;

  PersonalInitiativesApi({ApiClient? client}) : _client = client ?? ApiClient();

  /// GET /personal/initiatives
  Future<List<InitiativeSummaryModel>> getInitiatives() async {
    try {
      final response = await _client.dio.get(ApiEndpoints.personalInitiatives);
      final list = (response.data as List<dynamic>)
          .map(
            (e) => InitiativeSummaryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
      return list;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// POST /personal/initiatives (AC-10-01)
  Future<InitiativeSummaryModel> createInitiative({
    required String title,
    String? description,
    required DateTime startDate,
    required String category,
    String? recommendationKey,
    double targetReductionPercentage = 20.0,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiEndpoints.personalInitiatives,
        data: {
          'title': title,
          'description': ?description,
          'start_date':
              "${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}",
          'category': category.toLowerCase(),
          'recommendation_key': ?recommendationKey,
          'target_reduction_percentage': targetReductionPercentage,
        },
      );
      return InitiativeSummaryModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// GET /personal/initiatives/{id}/attribution (AC-10-02, AC-10-03)
  Future<InitiativeAttributionReportModel> getAttributionReport(
    String initiativeId,
  ) async {
    try {
      final response = await _client.dio.get(
        ApiEndpoints.personalInitiativeAttribution(initiativeId),
      );
      return InitiativeAttributionReportModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// PATCH /personal/initiatives/{id}/status
  Future<void> updateStatus(String initiativeId, String status) async {
    try {
      await _client.dio.patch(
        ApiEndpoints.personalInitiativeStatus(initiativeId),
        data: {'status': status},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// DELETE /personal/initiatives/{id}
  Future<void> deleteInitiative(String initiativeId) async {
    try {
      await _client.dio.delete(
        ApiEndpoints.personalInitiativeDelete(initiativeId),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
