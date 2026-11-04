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
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load saved scenarios from server.',
      );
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
    } catch (e) {
      state = state.copyWith(
        isSimulating: false,
        errorMessage: 'Simulation failed. Please verify connection and try again.',
      );
    }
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
