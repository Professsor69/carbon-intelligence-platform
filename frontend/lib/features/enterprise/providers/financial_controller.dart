import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/financial_api.dart';
import '../models/financial_models.dart';

class FinancialState {
  final bool isLoading;
  final bool isRefreshing;
  final String selectedRegion;
  final int selectedMonths;
  final FinancialCorrelationResponse? correlationData;
  final List<CarbonPriceMetric> carbonPrices;
  final double simulationPct;
  final ScenarioSimulationResult? simulationResult;
  final String? errorMessage;
  final DateTime? lastUpdated;

  const FinancialState({
    this.isLoading = false,
    this.isRefreshing = false,
    this.selectedRegion = 'EU',
    this.selectedMonths = 12,
    this.correlationData,
    this.carbonPrices = const [],
    this.simulationPct = 20.0,
    this.simulationResult,
    this.errorMessage,
    this.lastUpdated,
  });

  FinancialState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    String? selectedRegion,
    int? selectedMonths,
    FinancialCorrelationResponse? correlationData,
    List<CarbonPriceMetric>? carbonPrices,
    double? simulationPct,
    ScenarioSimulationResult? simulationResult,
    String? errorMessage,
    DateTime? lastUpdated,
  }) {
    return FinancialState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      selectedRegion: selectedRegion ?? this.selectedRegion,
      selectedMonths: selectedMonths ?? this.selectedMonths,
      correlationData: correlationData ?? this.correlationData,
      carbonPrices: carbonPrices ?? this.carbonPrices,
      simulationPct: simulationPct ?? this.simulationPct,
      simulationResult: simulationResult ?? this.simulationResult,
      errorMessage: errorMessage,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class FinancialController extends StateNotifier<FinancialState> {
  final FinancialApi _api;

  FinancialController([FinancialApi? api])
      : _api = api ?? FinancialApi(),
        super(const FinancialState()) {
    loadData();
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final results = await Future.wait([
        _api.getFinancialCorrelation(
          region: state.selectedRegion,
          months: state.selectedMonths,
        ),
        _api.getCarbonPrices(),
        _api.simulateScenarioCost(
          reductionPercentage: state.simulationPct,
          region: state.selectedRegion,
        ),
      ]);

      final correlation = results[0] as FinancialCorrelationResponse;
      final prices = results[1] as List<CarbonPriceMetric>;
      final simulation = results[2] as ScenarioSimulationResult;

      state = state.copyWith(
        isLoading: false,
        correlationData: correlation,
        carbonPrices: prices,
        simulationResult: simulation,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load financial correlation data: $e',
      );
    }
  }

  Future<void> setRegion(String region) async {
    if (state.selectedRegion == region) return;
    state = state.copyWith(selectedRegion: region, isLoading: true, errorMessage: null);

    try {
      final results = await Future.wait([
        _api.getFinancialCorrelation(
          region: region,
          months: state.selectedMonths,
        ),
        _api.simulateScenarioCost(
          reductionPercentage: state.simulationPct,
          region: region,
        ),
      ]);

      state = state.copyWith(
        isLoading: false,
        correlationData: results[0] as FinancialCorrelationResponse,
        simulationResult: results[1] as ScenarioSimulationResult,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to switch region: $e',
      );
    }
  }

  Future<void> setMonths(int months) async {
    if (state.selectedMonths == months) return;
    state = state.copyWith(selectedMonths: months, isLoading: true, errorMessage: null);

    try {
      final correlation = await _api.getFinancialCorrelation(
        region: state.selectedRegion,
        months: months,
      );

      state = state.copyWith(
        isLoading: false,
        correlationData: correlation,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to update time horizon: $e',
      );
    }
  }

  Future<void> refreshCarbonPricesLive() async {
    state = state.copyWith(isRefreshing: true, errorMessage: null);
    try {
      final prices = await _api.refreshCarbonPrices();
      final correlation = await _api.getFinancialCorrelation(
        region: state.selectedRegion,
        months: state.selectedMonths,
      );
      final simulation = await _api.simulateScenarioCost(
        reductionPercentage: state.simulationPct,
        region: state.selectedRegion,
      );

      state = state.copyWith(
        isRefreshing: false,
        carbonPrices: prices,
        correlationData: correlation,
        simulationResult: simulation,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isRefreshing: false,
        errorMessage: 'Failed to refresh carbon prices: $e',
      );
    }
  }

  Future<void> updateSimulationPercentage(double pct) async {
    state = state.copyWith(simulationPct: pct);
    try {
      final sim = await _api.simulateScenarioCost(
        reductionPercentage: pct,
        region: state.selectedRegion,
      );
      state = state.copyWith(simulationResult: sim);
    } catch (e) {
      // Local fallback calculation if server is busy
      if (state.correlationData != null) {
        final baselineCost = state.correlationData!.summary.annualizedProjectedCostUsd;
        final baselineEmissions = state.correlationData!.summary.totalEmissions12mTco2e;
        final targetEmissions = baselineEmissions * (1 - pct / 100);
        final projCost = baselineCost * (1 - pct / 100);
        final savings = baselineCost - projCost;

        state = state.copyWith(
          simulationResult: ScenarioSimulationResult(
            reductionPercentage: pct,
            region: state.selectedRegion,
            effectivePricePerTco2eUsd: state.correlationData!.summary.effectiveCarbonPriceUsd,
            baselineEmissionsTco2e: baselineEmissions,
            baselineAnnualCostUsd: baselineCost,
            targetEmissionsTco2e: targetEmissions,
            projectedAnnualCostUsd: projCost,
            annualFinancialSavingsUsd: savings,
            monthlyFinancialSavingsUsd: savings / 12,
          ),
        );
      }
    }
  }
}

final financialApiProvider = Provider<FinancialApi>((ref) => FinancialApi());

final financialControllerProvider =
    StateNotifierProvider<FinancialController, FinancialState>((ref) {
  final api = ref.watch(financialApiProvider);
  return FinancialController(api);
});
