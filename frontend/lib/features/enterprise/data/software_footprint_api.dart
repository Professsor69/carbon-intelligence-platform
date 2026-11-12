import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/software_footprint_model.dart';

class SoftwareFootprintApi {
  final ApiClient _client;

  SoftwareFootprintApi([ApiClient? client]) : _client = client ?? ApiClient();

  Future<SoftwareFootprintSummaryModel> getSummary(String orgId) async {
    final response = await _client.dio.get(
      ApiEndpoints.orgSoftwareFootprintSummary(orgId),
    );
    return SoftwareFootprintSummaryModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<SoftwareResourceModel>> getResources(String orgId) async {
    final response = await _client.dio.get(
      ApiEndpoints.orgSoftwareFootprintResources(orgId),
    );
    final data = response.data as List<dynamic>? ?? [];
    return data
        .map((e) => SoftwareResourceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SoftwareResourceModel> createResource(
    String orgId,
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgSoftwareFootprintResources(orgId),
      data: payload,
    );
    return SoftwareResourceModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> updateResource(
    String orgId,
    String resourceId,
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.dio.put(
      ApiEndpoints.orgSoftwareFootprintResourceDetail(orgId, resourceId),
      data: payload,
    );
    final data = response.data as Map<String, dynamic>;
    return {
      'resource': SoftwareResourceModel.fromJson(data['resource'] as Map<String, dynamic>),
      'comparison': MeasurementComparisonModel.fromJson(
          data['comparison'] as Map<String, dynamic>),
    };
  }

  Future<void> deleteResource(String orgId, String resourceId) async {
    await _client.dio.delete(
      ApiEndpoints.orgSoftwareFootprintResourceDetail(orgId, resourceId),
    );
  }

  Future<List<HistoricalDataPointModel>> getHistory(String orgId) async {
    final response = await _client.dio.get(
      ApiEndpoints.orgSoftwareFootprintHistory(orgId),
    );
    final data = response.data as Map<String, dynamic>? ?? {};
    final list = data['history'] as List<dynamic>? ?? [];
    return list
        .map((e) => HistoricalDataPointModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> recalculateAll(String orgId) async {
    await _client.dio.post(
      ApiEndpoints.orgSoftwareFootprintRecalculateAll(orgId),
    );
  }
}

