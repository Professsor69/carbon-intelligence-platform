import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exceptions.dart';
import '../models/sustainability_score_model.dart';

class SustainabilityScoreApi {
  final ApiClient _client;

  SustainabilityScoreApi({ApiClient? client}) : _client = client ?? ApiClient();

  /// GET /personal/sustainability-score
  Future<SustainabilityScoreModel> getSustainabilityScore() async {
    try {
      final response = await _client.dio.get(ApiEndpoints.personalSustainabilityScore);
      return SustainabilityScoreModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
