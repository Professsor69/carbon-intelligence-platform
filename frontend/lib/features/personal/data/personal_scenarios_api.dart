import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exceptions.dart';
import '../models/scenario_simulation_model.dart';

class PersonalScenariosApi {
  final ApiClient _client;

  PersonalScenariosApi({ApiClient? client}) : _client = client ?? ApiClient();

  /// POST /personal/scenarios/simulate
  Future<ScenarioSimulationResult> simulateScenario({
    required ScenarioVariables variables,
    double? baselineOverride,
    String? targetRegion,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiEndpoints.personalScenariosSimulate,
        data: {
          'variables': variables.toJson(),
          if (baselineOverride != null) 'baseline_emissions_override_kg_day': baselineOverride,
          'target_region': targetRegion ?? 'GLOBAL',
        },
      );
      return ScenarioSimulationResult.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// GET /personal/scenarios
  Future<List<SavedScenarioModel>> getSavedScenarios() async {
    try {
      final response = await _client.dio.get(ApiEndpoints.personalScenarios);
      final list = (response.data as List<dynamic>)
          .map((e) => SavedScenarioModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return list;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// POST /personal/scenarios
  Future<SavedScenarioModel> saveScenario({
    required String name,
    String? description,
    required ScenarioVariables variables,
    bool isFavorite = false,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiEndpoints.personalScenarios,
        data: {
          'name': name,
          if (description != null) 'description': description,
          'variables': variables.toJson(),
          'is_favorite': isFavorite,
        },
      );
      return SavedScenarioModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// DELETE /personal/scenarios/{id}
  Future<void> deleteScenario(String id) async {
    try {
      await _client.dio.delete(ApiEndpoints.personalScenarioDelete(id));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
