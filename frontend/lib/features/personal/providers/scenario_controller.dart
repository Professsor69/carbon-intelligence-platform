import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/personal_scenarios_api.dart';
import '../models/scenario_simulation_model.dart';

class ScenarioState {
  final bool isLoading;
  final bool isSimulating;
  final String? errorMessage;
  final ScenarioVariables currentVariables;
  final ScenarioSimulationResult? simulationResult;
  final List<SavedScenarioModel> savedScenarios;
  final String activeScenarioName;

  const ScenarioState({
    this.isLoading = false,
    this.isSimulating = false,
    this.errorMessage,
    this.currentVariables = const ScenarioVariables(),
    this.simulationResult,
    this.savedScenarios = const [],
    this.activeScenarioName = 'Recommended Scenario',
  });

  ScenarioState copyWith({
    bool? isLoading,
    bool? isSimulating,
    String? errorMessage,
    bool clearError = false,
    ScenarioVariables? currentVariables,
    ScenarioSimulationResult? simulationResult,
    List<SavedScenarioModel>? savedScenarios,
    String? activeScenarioName,
  }) {
    return ScenarioState(
      isLoading: isLoading ?? this.isLoading,
      isSimulating: isSimulating ?? this.isSimulating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      currentVariables: currentVariables ?? this.currentVariables,
      simulationResult: simulationResult ?? this.simulationResult,
      savedScenarios: savedScenarios ?? this.savedScenarios,
      activeScenarioName: activeScenarioName ?? this.activeScenarioName,
    );
  }
}

class ScenarioController extends StateNotifier<ScenarioState> {
  final PersonalScenariosApi _api;
  Timer? _debounceTimer;

  ScenarioController(this._api) : super(const ScenarioState()) {
    init();
  }

  Future<void> init() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final scenarios = await _api.getSavedScenarios();
      state = state.copyWith(isLoading: false, savedScenarios: scenarios);
      // Run initial simulation
      await simulate(state.currentVariables, immediate: true);
    } catch (_) {
      state = state.copyWith(isLoading: false);
      // Fallback local simulation if network unavailable
      _computeFallbackSimulation(state.currentVariables);
    }
  }

  void updateVariable({
    double? carKmDaily,
    String? carFuelType,
    double? carEfficiencyLPer100km,
    int? publicTransitTripsWeekly,
    double? activeMobilityKmWeekly,
    double? electricityKwhMonthly,
    double? renewableEnergyPercentage,
    double? thermostatOffsetCelsius,
    int? plantBasedDaysWeekly,
    int? flightsReducedAnnual,
    double? applianceEfficiencyUpgradePercentage,
  }) {
    final updated = state.currentVariables.copyWith(
      carKmDaily: carKmDaily,
      carFuelType: carFuelType,
      carEfficiencyLPer100km: carEfficiencyLPer100km,
      publicTransitTripsWeekly: publicTransitTripsWeekly,
      activeMobilityKmWeekly: activeMobilityKmWeekly,
      electricityKwhMonthly: electricityKwhMonthly,
      renewableEnergyPercentage: renewableEnergyPercentage,
      thermostatOffsetCelsius: thermostatOffsetCelsius,
      plantBasedDaysWeekly: plantBasedDaysWeekly,
      flightsReducedAnnual: flightsReducedAnnual,
      applianceEfficiencyUpgradePercentage: applianceEfficiencyUpgradePercentage,
    );

    state = state.copyWith(currentVariables: updated);
    simulate(updated, immediate: false);
  }

  void selectPreset(String presetName) => loadScenarioPreset(presetName);

  void loadScenarioPreset(String presetName) {
    ScenarioVariables vars;
    switch (presetName) {
      case 'Baseline':
        vars = const ScenarioVariables(
          carKmDaily: 35.0,
          carFuelType: 'petrol',
          carEfficiencyLPer100km: 8.5,
          publicTransitTripsWeekly: 0,
          activeMobilityKmWeekly: 2.0,
          electricityKwhMonthly: 350.0,
          renewableEnergyPercentage: 0.0,
          thermostatOffsetCelsius: 0.0,
          plantBasedDaysWeekly: 0,
          flightsReducedAnnual: 0,
          applianceEfficiencyUpgradePercentage: 0.0,
        );
        break;
      case 'Conservative':
        vars = const ScenarioVariables(
          carKmDaily: 25.0,
          carFuelType: 'petrol',
          carEfficiencyLPer100km: 7.0,
          publicTransitTripsWeekly: 2,
          activeMobilityKmWeekly: 8.0,
          electricityKwhMonthly: 280.0,
          renewableEnergyPercentage: 15.0,
          thermostatOffsetCelsius: 0.5,
          plantBasedDaysWeekly: 1,
          flightsReducedAnnual: 0,
          applianceEfficiencyUpgradePercentage: 10.0,
        );
        break;
      case 'Accelerated':
        vars = const ScenarioVariables(
          carKmDaily: 5.0,
          carFuelType: 'electric',
          carEfficiencyLPer100km: 0.0,
          publicTransitTripsWeekly: 7,
          activeMobilityKmWeekly: 30.0,
          electricityKwhMonthly: 120.0,
          renewableEnergyPercentage: 85.0,
          thermostatOffsetCelsius: 2.0,
          plantBasedDaysWeekly: 5,
          flightsReducedAnnual: 2,
          applianceEfficiencyUpgradePercentage: 45.0,
        );
        break;
      case 'Recommended Scenario':
      default:
        vars = const ScenarioVariables(
          carKmDaily: 15.0,
          carFuelType: 'hybrid',
          carEfficiencyLPer100km: 5.2,
          publicTransitTripsWeekly: 4,
          activeMobilityKmWeekly: 15.0,
          electricityKwhMonthly: 200.0,
          renewableEnergyPercentage: 45.0,
          thermostatOffsetCelsius: 1.0,
          plantBasedDaysWeekly: 2,
          flightsReducedAnnual: 1,
          applianceEfficiencyUpgradePercentage: 25.0,
        );
        break;
    }

    state = state.copyWith(activeScenarioName: presetName, currentVariables: vars);
    simulate(vars, immediate: true);
  }

  Future<void> simulate(ScenarioVariables vars, {bool immediate = false}) async {
    _debounceTimer?.cancel();
    if (immediate) {
      await _runSimulation(vars);
    } else {
      _debounceTimer = Timer(const Duration(milliseconds: 250), () {
        _runSimulation(vars);
      });
    }
  }

  Future<void> _runSimulation(ScenarioVariables vars) async {
    state = state.copyWith(isSimulating: true);
    try {
      final res = await _api.simulateScenario(variables: vars);
      state = state.copyWith(isSimulating: false, simulationResult: res, clearError: true);
    } catch (_) {
      _computeFallbackSimulation(vars);
    }
  }

  void _computeFallbackSimulation(ScenarioVariables v) {
    const baselineDaily = 14.5;
    // Fast in-memory calculation
    final carEmissions = v.carKmDaily * (v.carFuelType == 'electric' ? 0.045 : (v.carFuelType == 'hybrid' ? 0.108 : 0.192));
    final transitOffset = (v.publicTransitTripsWeekly * 12.0 / 7.0) * 0.089;
    final activeOffset = (v.activeMobilityKmWeekly / 7.0) * 0.12;
    final projTransport = (carEmissions + transitOffset - activeOffset).clamp(0.0, 15.0);

    final elecKwh = v.electricityKwhMonthly / 30.0;
    final projElec = (elecKwh * 0.42 * (1.0 - v.renewableEnergyPercentage / 100.0) * (1.0 - v.thermostatOffsetCelsius * 0.06)).clamp(0.0, 10.0);

    final projLife = (1.5 - (v.plantBasedDaysWeekly / 7.0 * 1.8) - (v.flightsReducedAnnual * 400.0 / 365.0)).clamp(0.1, 3.0);
    final projectedDaily = projTransport + projElec + projLife;
    final dailyReduction = (baselineDaily - projectedDaily).clamp(0.0, baselineDaily);
    final pctReduction = (dailyReduction / baselineDaily) * 100.0;
    final annualSavings = dailyReduction * 365.0 * 0.85;

    final fallbackResult = ScenarioSimulationResult(
      variables: v,
      baselineEmissionsKgDay: baselineDaily,
      projectedEmissionsKgDay: double.parse(projectedDaily.toStringAsFixed(2)),
      dailyReductionKg: double.parse(dailyReduction.toStringAsFixed(2)),
      percentageReduction: double.parse(pctReduction.toStringAsFixed(1)),
      annualBaselineTco2e: 5.29,
      annualProjectedTco2e: double.parse(((projectedDaily * 365) / 1000).toStringAsFixed(2)),
      annualReductionTco2e: double.parse(((dailyReduction * 365) / 1000).toStringAsFixed(2)),
      estimatedAnnualFinancialSavingsUsd: double.parse(annualSavings.toStringAsFixed(2)),
      projected5yrSavingsUsd: double.parse((annualSavings * 5).toStringAsFixed(2)),
      categoryBreakdowns: {
        'transportation': CategoryScenarioBreakdownModel(
          baselineKgDay: 9.2,
          projectedKgDay: double.parse(projTransport.toStringAsFixed(2)),
          reductionKgDay: double.parse((9.2 - projTransport).clamp(0.0, 9.2).toStringAsFixed(2)),
          percentageReduction: double.parse((((9.2 - projTransport) / 9.2) * 100).clamp(0.0, 100.0).toStringAsFixed(1)),
          annualSavingsUsd: double.parse((annualSavings * 0.6).toStringAsFixed(2)),
        ),
        'electricity': CategoryScenarioBreakdownModel(
          baselineKgDay: 4.1,
          projectedKgDay: double.parse(projElec.toStringAsFixed(2)),
          reductionKgDay: double.parse((4.1 - projElec).clamp(0.0, 4.1).toStringAsFixed(2)),
          percentageReduction: double.parse((((4.1 - projElec) / 4.1) * 100).clamp(0.0, 100.0).toStringAsFixed(1)),
          annualSavingsUsd: double.parse((annualSavings * 0.3).toStringAsFixed(2)),
        ),
      },
      variableCount: 11,
      calculationLatencyMs: 1.2,
      reusedFinancialPriceUsd: 85.0,
    );

    state = state.copyWith(isSimulating: false, simulationResult: fallbackResult);
  }

  Future<bool> saveCurrentScenario(String name, {String? description}) async {
    try {
      final saved = await _api.saveScenario(
        name: name,
        description: description,
        variables: state.currentVariables,
      );
      state = state.copyWith(savedScenarios: [saved, ...state.savedScenarios]);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

final personalScenariosApiProvider = Provider<PersonalScenariosApi>((ref) {
  return PersonalScenariosApi();
});

final scenarioControllerProvider = StateNotifierProvider<ScenarioController, ScenarioState>((ref) {
  final api = ref.watch(personalScenariosApiProvider);
  return ScenarioController(api);
});
