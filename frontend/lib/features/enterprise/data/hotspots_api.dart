import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/hotspot_detection_model.dart';

class HotspotsApi {
  final ApiClient _client;

  HotspotsApi([ApiClient? client]) : _client = client ?? ApiClient();

  Future<HotspotAnalysisModel> getHotspotsAnalysis({String? period}) async {
    final queryParams = <String, dynamic>{};
    if (period != null && period.isNotEmpty) {
      queryParams['period'] = period;
    }

    final response = await _client.dio.get(
      ApiEndpoints.enterpriseHotspotsAnalysis,
      queryParameters: queryParams,
    );

    return HotspotAnalysisModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CsvUploadResultModel> uploadOperationalCsv({
    required String csvText,
    String period = '2026',
  }) async {
    final formData = FormData.fromMap({
      'raw_csv': csvText,
      'period': period,
    });

    final response = await _client.dio.post(
      ApiEndpoints.enterpriseHotspotsUploadCsv,
      data: formData,
    );

    return CsvUploadResultModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CsvUploadResultModel> seedBenchmarkData() async {
    final response = await _client.dio.post(
      ApiEndpoints.enterpriseHotspotsSeedSample,
    );

    return CsvUploadResultModel.fromJson(response.data as Map<String, dynamic>);
  }
}
