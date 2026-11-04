import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/emission_factor_model.dart';

class EnterpriseFactorsApi {
  final ApiClient _client;

  EnterpriseFactorsApi([ApiClient? client]) : _client = client ?? ApiClient();

  Future<List<EmissionFactorModel>> getFactors({
    String? category,
    String? geography,
    int? year,
    String? search,
    bool currentOnly = true,
  }) async {
    final queryParams = <String, dynamic>{
      'current_only': currentOnly,
    };
    if (category != null && category.isNotEmpty) {
      queryParams['category'] = category;
    }
    if (geography != null && geography.isNotEmpty) {
      queryParams['geography'] = geography;
    }
    if (year != null) {
      queryParams['year'] = year;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final response = await _client.dio.get(
      ApiEndpoints.emissionFactors,
      queryParameters: queryParams,
    );

    final list = response.data as List<dynamic>;
    return list
        .map((item) => EmissionFactorModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<EmissionFactorModel> getFactorDetail(String factorId) async {
    final response = await _client.dio.get(
      ApiEndpoints.emissionFactorDetail(factorId),
    );
    return EmissionFactorModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<EmissionFactorModel> createCustomFactor(Map<String, dynamic> data) async {
    final response = await _client.dio.post(
      ApiEndpoints.emissionFactors,
      data: data,
    );
    return EmissionFactorModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<EmissionFactorModel> versionFactor(String factorId, Map<String, dynamic> data) async {
    final response = await _client.dio.post(
      ApiEndpoints.emissionFactorVersion(factorId),
      data: data,
    );
    return EmissionFactorModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }
}
