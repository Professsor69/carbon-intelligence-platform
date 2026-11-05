import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/enterprise_intelligence_api.dart';
import '../models/intelligence_models.dart';

class EnterpriseIntelligenceState {
  final bool isLoading;
  final bool isRefreshingForecast;
  final String? errorMessage;
  final String? selectedPeriod;
  final String? selectedScope;
  final String? selectedUnitId;
  final String trendFrequency;
  final HotspotsResponseModel? hotspots;
  final TrendsResponseModel? trends;
  final ForecastResponseModel? forecast;
  final AnomaliesResponseModel? anomalies;
  final RecommendationsResponseModel? recommendations;
  final IntelligenceSummaryModel? summary;

  const EnterpriseIntelligenceState({
    this.isLoading = false,
    this.isRefreshingForecast = false,
    this.errorMessage,
    this.selectedPeriod,
    this.selectedScope,
    this.selectedUnitId,
    this.trendFrequency = 'monthly',
    this.hotspots,
    this.trends,
    this.forecast,
    this.anomalies,
    this.recommendations,
    this.summary,
  });

  EnterpriseIntelligenceState copyWith({
    bool? isLoading,
    bool? isRefreshingForecast,
    String? errorMessage,
    bool clearError = false,
    String? selectedPeriod,
    bool clearPeriod = false,
    String? selectedScope,
    bool clearScope = false,
    String? selectedUnitId,
    bool clearUnitId = false,
    String? trendFrequency,
    HotspotsResponseModel? hotspots,
    TrendsResponseModel? trends,
    ForecastResponseModel? forecast,
    AnomaliesResponseModel? anomalies,
    RecommendationsResponseModel? recommendations,
    IntelligenceSummaryModel? summary,
  }) {
    return EnterpriseIntelligenceState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshingForecast: isRefreshingForecast ?? this.isRefreshingForecast,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedPeriod: clearPeriod ? null : (selectedPeriod ?? this.selectedPeriod),
      selectedScope: clearScope ? null : (selectedScope ?? this.selectedScope),
      selectedUnitId: clearUnitId ? null : (selectedUnitId ?? this.selectedUnitId),
      trendFrequency: trendFrequency ?? this.trendFrequency,
      hotspots: hotspots ?? this.hotspots,
      trends: trends ?? this.trends,
      forecast: forecast ?? this.forecast,
      anomalies: anomalies ?? this.anomalies,
      recommendations: recommendations ?? this.recommendations,
      summary: summary ?? this.summary,
    );
  }
}

class EnterpriseIntelligenceController extends StateNotifier<EnterpriseIntelligenceState> {
  final EnterpriseIntelligenceApi _api;

  EnterpriseIntelligenceController([EnterpriseIntelligenceApi? api])
      : _api = api ?? EnterpriseIntelligenceApi(),
        super(const EnterpriseIntelligenceState());

  /// Load all carbon intelligence modules in parallel
  Future<void> loadAll(String orgId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        _api.getHotspots(
          orgId: orgId,
          reportingPeriod: state.selectedPeriod,
          unitId: state.selectedUnitId,
        ),
        _api.getTrends(
          orgId: orgId,
          frequency: state.trendFrequency,
          scope: state.selectedScope,
          unitId: state.selectedUnitId,
        ),
        _api.getForecasts(
          orgId: orgId,
          unitId: state.selectedUnitId,
          scope: state.selectedScope,
        ),
        _api.getAnomalies(
          orgId: orgId,
          reportingPeriod: state.selectedPeriod,
          unitId: state.selectedUnitId,
        ),
        _api.getRecommendations(
          orgId: orgId,
          unitId: state.selectedUnitId,
        ),
        _api.getSummary(
          orgId: orgId,
        ),
      ]);

      state = state.copyWith(
        isLoading: false,
        hotspots: results[0] as HotspotsResponseModel,
        trends: results[1] as TrendsResponseModel,
        forecast: results[2] as ForecastResponseModel,
        anomalies: results[3] as AnomaliesResponseModel,
        recommendations: results[4] as RecommendationsResponseModel,
        summary: results[5] as IntelligenceSummaryModel,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load carbon intelligence analytics: ${e.toString()}',
      );
    }
  }

  Future<void> setPeriod(String orgId, String? period) async {
    state = state.copyWith(
      selectedPeriod: period,
      clearPeriod: period == null || period.isEmpty,
    );
    await loadAll(orgId);
  }

  Future<void> setScope(String orgId, String? scope) async {
    state = state.copyWith(
      selectedScope: scope,
      clearScope: scope == null || scope.isEmpty,
    );
    await loadAll(orgId);
  }

  Future<void> setUnitId(String orgId, String? unitId) async {
    state = state.copyWith(
      selectedUnitId: unitId,
      clearUnitId: unitId == null || unitId.isEmpty,
    );
    await loadAll(orgId);
  }

  Future<void> setTrendFrequency(String orgId, String frequency) async {
    state = state.copyWith(trendFrequency: frequency);
    try {
      final trends = await _api.getTrends(
        orgId: orgId,
        frequency: frequency,
        scope: state.selectedScope,
        unitId: state.selectedUnitId,
      );
      state = state.copyWith(trends: trends);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to reload trend frequency: $e');
    }
  }

  Future<void> refreshForecast(String orgId) async {
    state = state.copyWith(isRefreshingForecast: true, clearError: true);
    try {
      final updatedForecast = await _api.refreshForecasts(
        orgId: orgId,
        unitId: state.selectedUnitId,
        scope: state.selectedScope,
        forceRetrain: true,
      );
      final updatedSummary = await _api.getSummary(orgId: orgId);
      state = state.copyWith(
        isRefreshingForecast: false,
        forecast: updatedForecast,
        summary: updatedSummary,
      );
    } catch (e) {
      state = state.copyWith(
        isRefreshingForecast: false,
        errorMessage: 'Failed to refresh forecast model: $e',
      );
    }
  }
}

final enterpriseIntelligenceApiProvider = Provider<EnterpriseIntelligenceApi>((ref) {
  return EnterpriseIntelligenceApi();
});

final enterpriseIntelligenceProvider =
    StateNotifierProvider<EnterpriseIntelligenceController, EnterpriseIntelligenceState>((ref) {
  final api = ref.watch(enterpriseIntelligenceApiProvider);
  return EnterpriseIntelligenceController(api);
});
