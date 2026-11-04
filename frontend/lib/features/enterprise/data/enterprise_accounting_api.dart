import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/emissions_ledger_model.dart';

class EnterpriseAccountingApi {
  final ApiClient _client;

  EnterpriseAccountingApi([ApiClient? client]) : _client = client ?? ApiClient();

  /// Trigger calculation run for a reporting period
  Future<CalculationRunModel> calculateEmissions({
    required String orgId,
    required String reportingPeriod,
    String gwpVersion = 'AR6',
    bool includeUnverified = false,
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgAccountingCalculate(orgId),
      data: {
        'reporting_period': reportingPeriod,
        'gwp_version': gwpVersion,
        'include_unverified': includeUnverified,
      },
    );
    return CalculationRunModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Trigger recalculation with audit superseding
  Future<CalculationRunModel> recalculateEmissions({
    required String orgId,
    required String reportingPeriod,
    required String recalculationReason,
    String gwpVersion = 'AR6',
  }) async {
    final response = await _client.dio.post(
      ApiEndpoints.orgAccountingRecalculate(orgId),
      data: {
        'reporting_period': reportingPeriod,
        'recalculation_reason': recalculationReason,
        'gwp_version': gwpVersion,
      },
    );
    return CalculationRunModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve canonical emissions ledger entries
  Future<List<EmissionsLedgerEntryModel>> getEmissionsLedger({
    required String orgId,
    String? scope,
    String? category,
    String? unitId,
    String? period,
    bool? officialOnly,
    bool activeOnly = true,
    int limit = 200,
    int offset = 0,
  }) async {
    final queryParams = <String, dynamic>{
      'active_only': activeOnly,
      'limit': limit,
      'offset': offset,
    };
    if (scope != null && scope.isNotEmpty) queryParams['scope'] = scope;
    if (category != null && category.isNotEmpty) queryParams['category'] = category;
    if (unitId != null && unitId.isNotEmpty) queryParams['unit_id'] = unitId;
    if (period != null && period.isNotEmpty) queryParams['period'] = period;
    if (officialOnly != null) queryParams['official_only'] = officialOnly;

    final response = await _client.dio.get(
      ApiEndpoints.orgAccountingLedger(orgId),
      queryParameters: queryParams,
    );

    final list = response.data as List<dynamic>;
    return list
        .map((item) => EmissionsLedgerEntryModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  /// Retrieve provenance detail for a specific ledger entry
  Future<EmissionsLedgerEntryModel> getLedgerEntryDetail({
    required String orgId,
    required String entryId,
  }) async {
    final response = await _client.dio.get(
      ApiEndpoints.orgAccountingLedgerDetail(orgId, entryId),
    );
    return EmissionsLedgerEntryModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve aggregated emissions summary with boundary consolidation
  Future<EmissionsSummaryModel> getEmissionsSummary({
    required String orgId,
    String? period,
    String? unitId,
    String? consolidation,
    bool officialOnly = true,
  }) async {
    final queryParams = <String, dynamic>{
      'official_only': officialOnly,
    };
    if (period != null && period.isNotEmpty) queryParams['period'] = period;
    if (unitId != null && unitId.isNotEmpty) queryParams['unit_id'] = unitId;
    if (consolidation != null && consolidation.isNotEmpty) queryParams['consolidation'] = consolidation;

    final response = await _client.dio.get(
      ApiEndpoints.orgAccountingSummary(orgId),
      queryParameters: queryParams,
    );
    return EmissionsSummaryModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve Scope 2 dual-reporting comparison
  Future<Scope2ComparisonModel> getScope2Comparison({
    required String orgId,
    String? period,
  }) async {
    final queryParams = <String, dynamic>{};
    if (period != null && period.isNotEmpty) queryParams['period'] = period;

    final response = await _client.dio.get(
      ApiEndpoints.orgAccountingScope2Comparison(orgId),
      queryParameters: queryParams,
    );
    return Scope2ComparisonModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  /// Retrieve calculation runs history
  Future<List<CalculationRunModel>> getCalculationRuns({
    required String orgId,
    String? period,
    int limit = 50,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
    };
    if (period != null && period.isNotEmpty) queryParams['period'] = period;

    final response = await _client.dio.get(
      ApiEndpoints.orgAccountingRuns(orgId),
      queryParameters: queryParams,
    );

    final list = response.data as List<dynamic>;
    return list
        .map((item) => CalculationRunModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
