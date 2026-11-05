import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/financial_models.dart';

class FinancialApi {
  final ApiClient _client;

  FinancialApi([ApiClient? client]) : _client = client ?? ApiClient();

  Future<FinancialCorrelationResponse> getFinancialCorrelation({
    String? orgId,
    String region = 'EU',
    int months = 12,
  }) async {
    final queryParams = <String, dynamic>{
      'region': region,
      'months': months,
    };
    if (orgId != null && orgId.isNotEmpty) {
      queryParams['org_id'] = orgId;
    }

    final response = await _client.dio.get(
      ApiEndpoints.enterpriseFinancialCorrelation,
      queryParameters: queryParams,
    );

    return FinancialCorrelationResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<CarbonPriceMetric>> getCarbonPrices() async {
    final response = await _client.dio.get(
      ApiEndpoints.enterpriseCarbonPrices,
    );

    final list = response.data as List<dynamic>;
    return list.map((item) => CarbonPriceMetric.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<List<CarbonPriceMetric>> refreshCarbonPrices() async {
    final response = await _client.dio.post(
      ApiEndpoints.enterpriseRefreshCarbonPrices,
    );

    final list = response.data['data'] as List<dynamic>;
    return list.map((item) => CarbonPriceMetric.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<ScenarioSimulationResult> simulateScenarioCost({
    required double reductionPercentage,
    String region = 'EU',
    double? customCarbonPrice,
    String? orgId,
  }) async {
    final body = <String, dynamic>{
      'reduction_percentage': reductionPercentage,
      'region': region,
    };
    if (customCarbonPrice != null) {
      body['custom_carbon_price_usd'] = customCarbonPrice;
    }
    if (orgId != null && orgId.isNotEmpty) {
      body['org_id'] = orgId;
    }

    final response = await _client.dio.post(
      ApiEndpoints.enterpriseSimulateCost,
      data: body,
    );

    return ScenarioSimulationResult.fromJson(response.data as Map<String, dynamic>);
  }
}
