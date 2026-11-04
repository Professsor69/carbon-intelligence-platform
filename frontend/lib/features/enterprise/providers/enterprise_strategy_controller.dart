import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/enterprise_strategy_api.dart';
import '../models/strategy_models.dart';

class StrategyState {
  final bool isLoading;
  final String? errorMessage;
  final List<ReductionTargetModel> targets;
  final ReductionTargetModel? selectedTarget;
  final TargetProgressModel? targetProgress;
  final List<DecarbonizationScenarioModel> scenarios;
  final DecarbonizationScenarioModel? selectedScenario;
  final List<InterventionTemplateItemModel> interventionLibrary;
  final Map<String, dynamic>? comparisonResult;

  const StrategyState({
    this.isLoading = false,
    this.errorMessage,
    this.targets = const [],
    this.selectedTarget,
    this.targetProgress,
    this.scenarios = const [],
    this.selectedScenario,
    this.interventionLibrary = const [],
    this.comparisonResult,
  });

  StrategyState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<ReductionTargetModel>? targets,
    ReductionTargetModel? selectedTarget,
    TargetProgressModel? targetProgress,
    List<DecarbonizationScenarioModel>? scenarios,
    DecarbonizationScenarioModel? selectedScenario,
    List<InterventionTemplateItemModel>? interventionLibrary,
    Map<String, dynamic>? comparisonResult,
    bool clearError = false,
  }) {
    return StrategyState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      targets: targets ?? this.targets,
      selectedTarget: selectedTarget ?? this.selectedTarget,
      targetProgress: targetProgress ?? this.targetProgress,
      scenarios: scenarios ?? this.scenarios,
      selectedScenario: selectedScenario ?? this.selectedScenario,
      interventionLibrary: interventionLibrary ?? this.interventionLibrary,
      comparisonResult: comparisonResult ?? this.comparisonResult,
    );
  }
}

class EnterpriseStrategyController extends StateNotifier<StrategyState> {
  final EnterpriseStrategyApi _api;

  EnterpriseStrategyController([EnterpriseStrategyApi? api])
      : _api = api ?? EnterpriseStrategyApi(),
        super(const StrategyState());

  Future<void> loadStrategyData(String orgId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final targetsFuture = _api.getTargets(orgId: orgId);
      final scenariosFuture = _api.getScenarios(orgId: orgId);
      final libraryFuture = _api.getInterventionLibrary(orgId: orgId);

      final results = await Future.wait([targetsFuture, scenariosFuture, libraryFuture]);
      final targets = results[0] as List<ReductionTargetModel>;
      final scenarios = results[1] as List<DecarbonizationScenarioModel>;
      final library = results[2] as List<InterventionTemplateItemModel>;

      ReductionTargetModel? selTarget = state.selectedTarget;
      TargetProgressModel? prog = state.targetProgress;
      if (targets.isNotEmpty) {
        selTarget = targets.first;
        try {
          prog = await _api.getTargetProgress(orgId: orgId, targetId: selTarget.id);
        } catch (_) {}
      }

      DecarbonizationScenarioModel? selScenario = state.selectedScenario;
      if (scenarios.isNotEmpty) {
        try {
          selScenario = await _api.getScenario(orgId: orgId, scenarioId: scenarios.first.id);
        } catch (_) {
          selScenario = scenarios.first;
        }
      }

      state = state.copyWith(
        isLoading: false,
        targets: targets,
        selectedTarget: selTarget,
        targetProgress: prog,
        scenarios: scenarios,
        selectedScenario: selScenario,
        interventionLibrary: library,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load decarbonization strategy data: $e',
      );
    }
  }

  Future<void> selectTarget(String orgId, String targetId) async {
    final target = state.targets.firstWhere((t) => t.id == targetId, orElse: () => state.targets.first);
    state = state.copyWith(selectedTarget: target, isLoading: true);
    try {
      final prog = await _api.getTargetProgress(orgId: orgId, targetId: targetId);
      state = state.copyWith(isLoading: false, targetProgress: prog);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to load target progress: $e');
    }
  }

  Future<void> selectScenario(String orgId, String scenarioId) async {
    state = state.copyWith(isLoading: true);
    try {
      final fullScenario = await _api.getScenario(orgId: orgId, scenarioId: scenarioId);
      state = state.copyWith(isLoading: false, selectedScenario: fullScenario);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to load scenario details: $e');
    }
  }

  Future<void> createTarget(String orgId, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final newTarget = await _api.createTarget(orgId: orgId, data: data);
      final updated = [...state.targets, newTarget];
      state = state.copyWith(isLoading: false, targets: updated, selectedTarget: newTarget);
      await selectTarget(orgId, newTarget.id);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to create reduction target: $e');
      rethrow;
    }
  }

  Future<void> createScenario(String orgId, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final newSc = await _api.createScenario(orgId: orgId, data: data);
      final updated = [...state.scenarios, newSc];
      state = state.copyWith(isLoading: false, scenarios: updated, selectedScenario: newSc);
      await selectScenario(orgId, newSc.id);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to create scenario: $e');
      rethrow;
    }
  }

  Future<void> addIntervention(String orgId, String scenarioId, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _api.addIntervention(orgId: orgId, scenarioId: scenarioId, data: data);
      await selectScenario(orgId, scenarioId);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to add intervention: $e');
      rethrow;
    }
  }

  Future<void> deleteIntervention(String orgId, String scenarioId, String interventionId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _api.deleteIntervention(orgId: orgId, scenarioId: scenarioId, interventionId: interventionId);
      await selectScenario(orgId, scenarioId);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to delete intervention: $e');
      rethrow;
    }
  }

  Future<void> freezeVersion(String orgId, String scenarioId, String name, String? description) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _api.createVersion(orgId: orgId, scenarioId: scenarioId, name: name, description: description);
      await selectScenario(orgId, scenarioId);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to freeze version: $e');
      rethrow;
    }
  }

  Future<void> compareScenarios(String orgId, List<String> scenarioIds) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _api.compareScenarios(orgId: orgId, scenarioIds: scenarioIds);
      state = state.copyWith(isLoading: false, comparisonResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to compare scenarios: $e');
    }
  }
}

final enterpriseStrategyControllerProvider =
    StateNotifierProvider<EnterpriseStrategyController, StrategyState>((ref) {
  return EnterpriseStrategyController();
});

