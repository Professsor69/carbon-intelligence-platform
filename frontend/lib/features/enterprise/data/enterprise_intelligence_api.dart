import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/intelligence_models.dart';

class EnterpriseIntelligenceApi {
  final ApiClient _client;

  EnterpriseIntelligenceApi([ApiClient? client]) : _client = client ?? ApiClient();

  /// Retrieve deterministic emissions hotspots and concentration metrics
  Future<HotspotsResponseModel> getHotspots({
    required String orgId,
    String? reportingPeriod,
    String? unitId,
    String? scope2Method,
  }) async {
    final queryParams = <String, dynamic>{};
    if (reportingPeriod != null && reportingPeriod.isNotEmpty) {
      queryParams['reporting_period'] = reportingPeriod;
    }
    if (unitId != null && unitId.isNotEmpty) {
      queryParams['unit_id'] = unitId;
    }
    if (scope2Method != null && scope2Method.isNotEmpty) {
      queryParams['scope2_method'] = scope2Method;
    }

    final response = await _client.dio.get(
      ApiEndpoints.orgIntelligenceHotspots(orgId),
      queryParameters: queryParams,
    );
    return HotspotsResponseModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve historical trends and intensity metrics
  Future<TrendsResponseModel> getTrends({
    required String orgId,
    String frequency = 'monthly',
    String? scope,
    String? unitId,
    String? scope2Method,
    String? reportingPeriod,
  }) async {
    final queryParams = <String, dynamic>{
      'frequency': frequency,
    };
    if (scope != null && scope.isNotEmpty) {
      queryParams['scope'] = scope;
    }
    if (unitId != null && unitId.isNotEmpty) {
      queryParams['unit_id'] = unitId;
    }
    if (scope2Method != null && scope2Method.isNotEmpty) {
      queryParams['scope2_method'] = scope2Method;
    }
    if (reportingPeriod != null && reportingPeriod.isNotEmpty) {
      queryParams['reporting_period'] = reportingPeriod;
    }

    final response = await _client.dio.get(
      ApiEndpoints.orgIntelligenceTrends(orgId),
      queryParameters: queryParams,
    );
    return TrendsResponseModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve emissions forecast with confidence intervals and backtesting
  Future<ForecastResponseModel> getForecasts({
    required String orgId,
    String? unitId,
    String? scope,
    int periodsAhead = 4,
    String? scope2Method,
  }) async {
    final queryParams = <String, dynamic>{
      'periods_ahead': periodsAhead,
    };
    if (unitId != null && unitId.isNotEmpty) {
      queryParams['unit_id'] = unitId;
    }
    if (scope != null && scope.isNotEmpty) {
      queryParams['scope'] = scope;
    }
    if (scope2Method != null && scope2Method.isNotEmpty) {
      queryParams['scope2_method'] = scope2Method;
    }

    final response = await _client.dio.get(
      ApiEndpoints.orgIntelligenceForecasts(orgId),
      queryParameters: queryParams,
    );
    return ForecastResponseModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Explicitly refresh/retrain the forecasting model
  Future<ForecastResponseModel> refreshForecasts({
    required String orgId,
    String? unitId,
    String? scope,
    int periodsAhead = 4,
    bool forceRetrain = true,
    String? scope2Method,
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgIntelligenceForecastsRefresh(orgId),
      data: {
        if (unitId != null && unitId.isNotEmpty) 'unit_id': unitId,
        if (scope != null && scope.isNotEmpty) 'scope': scope,
        if (scope2Method != null && scope2Method.isNotEmpty) 'scope2_method': scope2Method,
        'periods_ahead': periodsAhead,
        'force_retrain': forceRetrain,
      },
    );
    return ForecastResponseModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve detected statistical anomalies
  Future<AnomaliesResponseModel> getAnomalies({
    required String orgId,
    String? reportingPeriod,
    String? unitId,
  }) async {
    final queryParams = <String, dynamic>{};
    if (reportingPeriod != null && reportingPeriod.isNotEmpty) {
      queryParams['reporting_period'] = reportingPeriod;
    }
    if (unitId != null && unitId.isNotEmpty) {
      queryParams['unit_id'] = unitId;
    }

    final response = await _client.dio.get(
      ApiEndpoints.orgIntelligenceAnomalies(orgId),
      queryParameters: queryParams,
    );
    return AnomaliesResponseModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve explainable carbon reduction recommendations
  Future<RecommendationsResponseModel> getRecommendations({
    required String orgId,
    String? unitId,
    String? scope2Method,
  }) async {
    final queryParams = <String, dynamic>{};
    if (unitId != null && unitId.isNotEmpty) {
      queryParams['unit_id'] = unitId;
    }
    if (scope2Method != null && scope2Method.isNotEmpty) {
      queryParams['scope2_method'] = scope2Method;
    }

    final response = await _client.dio.get(
      ApiEndpoints.orgIntelligenceRecommendations(orgId),
      queryParameters: queryParams,
    );
    return RecommendationsResponseModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve high-level executive summary KPIs
  Future<IntelligenceSummaryModel> getSummary({
    required String orgId,
    String? scope2Method,
  }) async {
    final queryParams = <String, dynamic>{};
    if (scope2Method != null && scope2Method.isNotEmpty) {
      queryParams['scope2_method'] = scope2Method;
    }
    final response = await _client.dio.get(
      ApiEndpoints.orgIntelligenceSummary(orgId),
      queryParameters: queryParams,
    );
    return IntelligenceSummaryModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }
}
