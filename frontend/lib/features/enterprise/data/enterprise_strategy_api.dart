import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/strategy_models.dart';

class EnterpriseStrategyApi {
  final ApiClient _client;

  EnterpriseStrategyApi([ApiClient? client]) : _client = client ?? ApiClient();

  /// Retrieve enterprise reduction targets
  Future<List<ReductionTargetModel>> getTargets({
    required String orgId,
    String? unitId,
    String? status,
  }) async {
    final queryParams = <String, dynamic>{};
    if (unitId != null && unitId.isNotEmpty) {
      queryParams['unit_id'] = unitId;
    }
    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }

    final response = await _client.dio.get(
      ApiEndpoints.orgStrategyTargets(orgId),
      queryParameters: queryParams,
    );
    final data = response.data as Map<String, dynamic>;
    final targets = data['targets'] as List<dynamic>? ?? [];
    return targets
        .map((t) => ReductionTargetModel.fromJson(t as Map<String, dynamic>))
        .toList();
  }

  /// Create a new enterprise reduction target
  Future<ReductionTargetModel> createTarget({
    required String orgId,
    required Map<String, dynamic> data,
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgStrategyTargets(orgId),
      data: data,
    );
    return ReductionTargetModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve target progress tracked against verified Phase 3 ledger
  Future<TargetProgressModel> getTargetProgress({
    required String orgId,
    required String targetId,
    int? evalYear,
  }) async {
    final queryParams = <String, dynamic>{};
    if (evalYear != null) {
      queryParams['eval_year'] = evalYear;
    }

    final response = await _client.dio.get(
      ApiEndpoints.orgStrategyTargetProgress(orgId, targetId),
      queryParameters: queryParams,
    );
    return TargetProgressModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Delete reduction target
  Future<void> deleteTarget({
    required String orgId,
    required String targetId,
  }) async {
    await _client.dio.delete(
      ApiEndpoints.orgStrategyTargetDetail(orgId, targetId),
    );
  }

  /// Retrieve decarbonization scenarios
  Future<List<DecarbonizationScenarioModel>> getScenarios({
    required String orgId,
    String? unitId,
    String? status,
  }) async {
    final queryParams = <String, dynamic>{};
    if (unitId != null && unitId.isNotEmpty) {
      queryParams['unit_id'] = unitId;
    }
    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }

    final response = await _client.dio.get(
      ApiEndpoints.orgStrategyScenarios(orgId),
      queryParameters: queryParams,
    );
    final data = response.data as Map<String, dynamic>;
    final list = data['scenarios'] as List<dynamic>? ?? [];
    return list
        .map((s) => DecarbonizationScenarioModel.fromJson(s as Map<String, dynamic>))
        .toList();
  }

  /// Retrieve single scenario details with pathway simulation and financial assessment
  Future<DecarbonizationScenarioModel> getScenario({
    required String orgId,
    required String scenarioId,
  }) async {
    final response = await _client.dio.get(
      ApiEndpoints.orgStrategyScenarioDetail(orgId, scenarioId),
    );
    return DecarbonizationScenarioModel.fromJson(
        Map<String, dynamic>.from(response.data as Map));
  }

  /// Create decarbonization scenario
  Future<DecarbonizationScenarioModel> createScenario({
    required String orgId,
    required Map<String, dynamic> data,
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgStrategyScenarios(orgId),
      data: data,
    );
    return DecarbonizationScenarioModel.fromJson(
        Map<String, dynamic>.from(response.data as Map));
  }

  /// Delete scenario
  Future<void> deleteScenario({
    required String orgId,
    required String scenarioId,
  }) async {
    await _client.dio.delete(
      ApiEndpoints.orgStrategyScenarioDetail(orgId, scenarioId),
    );
  }

  /// Add intervention to scenario
  Future<ScenarioInterventionModel> addIntervention({
    required String orgId,
    required String scenarioId,
    required Map<String, dynamic> data,
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgStrategyInterventions(orgId, scenarioId),
      data: data,
    );
    return ScenarioInterventionModel.fromJson(
        Map<String, dynamic>.from(response.data as Map));
  }

  /// Remove intervention from scenario
  Future<void> deleteIntervention({
    required String orgId,
    required String scenarioId,
    required String interventionId,
  }) async {
    await _client.dio.delete(
      ApiEndpoints.orgStrategyInterventionDetail(orgId, scenarioId, interventionId),
    );
  }

  /// Freeze scenario version snapshot
  Future<Map<String, dynamic>> createVersion({
    required String orgId,
    required String scenarioId,
    required String name,
    String? description,
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgStrategyScenarioVersions(orgId, scenarioId),
      data: {
        'name': name,
        'description': ?description,
      },
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  /// Compare multiple scenarios side-by-side
  Future<Map<String, dynamic>> compareScenarios({
    required String orgId,
    required List<String> scenarioIds,
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgStrategyScenariosCompare(orgId),
      data: {'scenario_ids': scenarioIds},
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  /// Get vetted intervention templates library
  Future<List<InterventionTemplateItemModel>> getInterventionLibrary({
    required String orgId,
  }) async {
    final response = await _client.dio.get(
      ApiEndpoints.orgStrategyInterventionLibrary(orgId),
    );
    final list = response.data as List<dynamic>? ?? [];
    return list
        .map((i) => InterventionTemplateItemModel.fromJson(i as Map<String, dynamic>))
        .toList();
  }
}
