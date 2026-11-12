import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/software_footprint_api.dart';
import '../models/software_footprint_model.dart';

class SoftwareFootprintState {
  final bool isLoading;
  final bool isSaving;
  final bool isRecalculating;
  final SoftwareFootprintSummaryModel? summary;
  final List<SoftwareResourceModel> resources;
  final List<HistoricalDataPointModel> history;
  final MeasurementComparisonModel? latestComparison;
  final String? errorMessage;
  final String? successMessage;

  const SoftwareFootprintState({
    this.isLoading = false,
    this.isSaving = false,
    this.isRecalculating = false,
    this.summary,
    this.resources = const [],
    this.history = const [],
    this.latestComparison,
    this.errorMessage,
    this.successMessage,
  });

  SoftwareFootprintState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isRecalculating,
    SoftwareFootprintSummaryModel? summary,
    List<SoftwareResourceModel>? resources,
    List<HistoricalDataPointModel>? history,
    MeasurementComparisonModel? latestComparison,
    bool clearComparison = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? successMessage,
    bool clearSuccessMessage = false,
  }) {
    return SoftwareFootprintState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isRecalculating: isRecalculating ?? this.isRecalculating,
      summary: summary ?? this.summary,
      resources: resources ?? this.resources,
      history: history ?? this.history,
      latestComparison:
          clearComparison ? null : (latestComparison ?? this.latestComparison),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccessMessage ? null : (successMessage ?? this.successMessage),
    );
  }
}

class SoftwareFootprintNotifier extends StateNotifier<SoftwareFootprintState> {
  final SoftwareFootprintApi _api;

  SoftwareFootprintNotifier([SoftwareFootprintApi? api])
      : _api = api ?? SoftwareFootprintApi(),
        super(const SoftwareFootprintState());

  Future<void> loadData(String orgId) async {
    if (orgId.isEmpty) return;
    state = state.copyWith(isLoading: true, clearErrorMessage: true);
    try {
      final summary = await _api.getSummary(orgId);
      final resources = await _api.getResources(orgId);
      final history = await _api.getHistory(orgId);

      state = state.copyWith(
        isLoading: false,
        summary: summary,
        resources: resources,
        history: history,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load software footprint data: ${e.toString()}',
      );
    }
  }

  Future<bool> addResource(String orgId, Map<String, dynamic> payload) async {
    state = state.copyWith(isSaving: true, clearErrorMessage: true, clearSuccessMessage: true);
    try {
      await _api.createResource(orgId, payload);
      await loadData(orgId);
      state = state.copyWith(
        isSaving: false,
        successMessage: 'Infrastructure resource added and carbon calculated successfully.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to add infrastructure resource: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> updateResource(
    String orgId,
    String resourceId,
    Map<String, dynamic> payload,
  ) async {
    state = state.copyWith(
      isSaving: true,
      clearErrorMessage: true,
      clearSuccessMessage: true,
      clearComparison: true,
    );
    try {
      final result = await _api.updateResource(orgId, resourceId, payload);
      final comparison = result['comparison'] as MeasurementComparisonModel?;
      await loadData(orgId);
      state = state.copyWith(
        isSaving: false,
        latestComparison: comparison,
        successMessage: 'Resource measurements updated and recalculated successfully.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to update resource measurements: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> deleteResource(String orgId, String resourceId) async {
    state = state.copyWith(isSaving: true, clearErrorMessage: true);
    try {
      await _api.deleteResource(orgId, resourceId);
      await loadData(orgId);
      state = state.copyWith(
        isSaving: false,
        successMessage: 'Resource removed from active footprint calculations.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to delete resource: ${e.toString()}',
      );
      return false;
    }
  }

  Future<void> recalculateAll(String orgId) async {
    state = state.copyWith(isRecalculating: true, clearErrorMessage: true);
    try {
      await _api.recalculateAll(orgId);
      await loadData(orgId);
      state = state.copyWith(
        isRecalculating: false,
        successMessage: 'All infrastructure emissions recalculated with latest regional factors.',
      );
    } catch (e) {
      state = state.copyWith(
        isRecalculating: false,
        errorMessage: 'Failed to recalculate emissions: ${e.toString()}',
      );
    }
  }

  void clearComparison() {
    state = state.copyWith(clearComparison: true);
  }

  void clearMessages() {
    state = state.copyWith(clearErrorMessage: true, clearSuccessMessage: true);
  }
}

final softwareFootprintProvider =
    StateNotifierProvider<SoftwareFootprintNotifier, SoftwareFootprintState>((ref) {
  return SoftwareFootprintNotifier();
});

