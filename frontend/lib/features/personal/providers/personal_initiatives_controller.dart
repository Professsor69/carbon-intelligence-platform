import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/personal_initiatives_api.dart';
import '../models/personal_initiative_model.dart';

final personalInitiativesApiProvider = Provider<PersonalInitiativesApi>((ref) {
  return PersonalInitiativesApi();
});

class PersonalInitiativesState {
  final bool isLoading;
  final bool isLoadingReport;
  final List<InitiativeSummaryModel> initiatives;
  final InitiativeAttributionReportModel? selectedReport;
  final String? errorMessage;

  const PersonalInitiativesState({
    this.isLoading = false,
    this.isLoadingReport = false,
    this.initiatives = const [],
    this.selectedReport,
    this.errorMessage,
  });

  PersonalInitiativesState copyWith({
    bool? isLoading,
    bool? isLoadingReport,
    List<InitiativeSummaryModel>? initiatives,
    InitiativeAttributionReportModel? selectedReport,
    String? errorMessage,
  }) {
    return PersonalInitiativesState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingReport: isLoadingReport ?? this.isLoadingReport,
      initiatives: initiatives ?? this.initiatives,
      selectedReport: selectedReport ?? this.selectedReport,
      errorMessage: errorMessage,
    );
  }
}

class PersonalInitiativesNotifier extends StateNotifier<PersonalInitiativesState> {
  final PersonalInitiativesApi _api;

  PersonalInitiativesNotifier(this._api) : super(const PersonalInitiativesState()) {
    fetchInitiatives();
  }

  Future<void> fetchInitiatives() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final list = await _api.getInitiatives();
      state = state.copyWith(isLoading: false, initiatives: list, errorMessage: null);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        initiatives: [],
        errorMessage: 'Unable to load initiatives from server.',
      );
    }
  }

  Future<InitiativeSummaryModel?> createInitiative({
    required String title,
    String? description,
    required DateTime startDate,
    required String category,
    String? recommendationKey,
    double targetReductionPercentage = 20.0,
  }) async {
    try {
      final newInit = await _api.createInitiative(
        title: title,
        description: description,
        startDate: startDate,
        category: category,
        recommendationKey: recommendationKey,
        targetReductionPercentage: targetReductionPercentage,
      );
      state = state.copyWith(
        initiatives: [newInit, ...state.initiatives],
      );
      return newInit;
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Failed to create initiative. Please try again.',
      );
      return null;
    }
  }

  Future<void> loadAttributionReport(String initiativeId) async {
    state = state.copyWith(isLoadingReport: true);
    try {
      final report = await _api.getAttributionReport(initiativeId);
      state = state.copyWith(isLoadingReport: false, selectedReport: report);
    } catch (e) {
      state = state.copyWith(
        isLoadingReport: false,
        errorMessage: 'Failed to load attribution report from server.',
      );
    }
  }

  Future<void> updateStatus(String initiativeId, String status) async {
    try {
      await _api.updateStatus(initiativeId, status);
      await fetchInitiatives();
    } catch (e) {
      state = state.copyWith(
        initiatives: state.initiatives.map((i) {
          if (i.id == initiativeId) {
            return InitiativeSummaryModel(
              id: i.id,
              title: i.title,
              description: i.description,
              startDate: i.startDate,
              category: i.category,
              recommendationKey: i.recommendationKey,
              targetReductionPercentage: i.targetReductionPercentage,
              status: status,
              estimatedDailySavingKg: i.estimatedDailySavingKg,
              percentageReduction: i.percentageReduction,
              hasSufficientData: i.hasSufficientData,
            );
          }
          return i;
        }).toList(),
      );
    }
  }


}

final personalInitiativesControllerProvider =
    StateNotifierProvider<PersonalInitiativesNotifier, PersonalInitiativesState>((ref) {
  final api = ref.watch(personalInitiativesApiProvider);
  return PersonalInitiativesNotifier(api);
});
