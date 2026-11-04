import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/activity_record_model.dart';
import '../models/import_batch_model.dart';

class EnterpriseActivitiesApi {
  final ApiClient _client;

  EnterpriseActivitiesApi([ApiClient? client]) : _client = client ?? ApiClient();

  Future<List<ActivityRecordModel>> getActivities({
    required String orgId,
    String? category,
    String? reviewStatus,
    String? unitId,
    String? period,
    int limit = 100,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
    };
    if (category != null && category.isNotEmpty) {
      queryParams['category'] = category;
    }
    if (reviewStatus != null && reviewStatus.isNotEmpty) {
      queryParams['review_status'] = reviewStatus;
    }
    if (unitId != null && unitId.isNotEmpty) {
      queryParams['unit_id'] = unitId;
    }
    if (period != null && period.isNotEmpty) {
      queryParams['period'] = period;
    }

    final response = await _client.dio.get(
      ApiEndpoints.orgActivities(orgId),
      queryParameters: queryParams,
    );

    final list = response.data as List<dynamic>;
    return list
        .map((item) => ActivityRecordModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<ActivityRecordModel> createManualActivity({
    required String orgId,
    required Map<String, dynamic> data,
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgActivities(orgId),
      data: data,
    );
    return ActivityRecordModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<ActivityRecordModel> updateActivity({
    required String orgId,
    required String activityId,
    required Map<String, dynamic> data,
  }) async {
    final response = await _client.dio.patch(
      ApiEndpoints.orgActivityDetail(orgId, activityId),
      data: data,
    );
    return ActivityRecordModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<ImportUploadResponse> uploadIngestionFile({
    required String orgId,
    required String fileName,
    required List<int> bytes,
    String? unitId,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
      if (unitId != null && unitId.isNotEmpty) 'unit_id': unitId,
    });

    final response = await _client.dio.post(
      ApiEndpoints.orgIngestionUpload(orgId),
      data: formData,
      options: Options(
        headers: {
          'Content-Type': 'multipart/form-data',
        },
      ),
    );

    return ImportUploadResponse.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<IngestionValidationResult> validateBatch({
    required String orgId,
    required String batchId,
    required Map<String, String> mapping,
    String? unitId,
  }) async {
    final body = <String, dynamic>{
      'mapping': mapping,
      if (unitId != null && unitId.isNotEmpty) 'unit_id': unitId,
    };

    final response = await _client.dio.post(
      ApiEndpoints.orgIngestionValidate(orgId, batchId),
      data: body,
    );

    return IngestionValidationResult.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<Map<String, dynamic>> commitBatch({
    required String orgId,
    required String batchId,
    String? unitId,
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgIngestionCommit(orgId, batchId),
      queryParameters: unitId != null ? {'unit_id': unitId} : null,
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<void> cancelBatch({
    required String orgId,
    required String batchId,
  }) async {
    await _client.dio.post(
      ApiEndpoints.orgIngestionCancel(orgId, batchId),
    );
  }

  Future<List<ImportBatchModel>> getIngestionBatches({
    required String orgId,
    int limit = 50,
  }) async {
    final response = await _client.dio.get(
      ApiEndpoints.orgIngestionBatches(orgId),
      queryParameters: {'limit': limit},
    );

    final list = response.data as List<dynamic>;
    return list
        .map((item) => ImportBatchModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
