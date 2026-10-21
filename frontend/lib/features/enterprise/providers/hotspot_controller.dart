import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/hotspots_api.dart';
import '../models/hotspot_detection_model.dart';

class HotspotDetectionState {
  final bool isLoading;
  final bool isUploading;
  final bool isSeeding;
  final HotspotAnalysisModel? analysis;
  final DepartmentHotspotModel? selectedHotspot;
  final String? errorMessage;
  final String? successMessage;
  final String searchFilter;
  final String scopeFilter;

  const HotspotDetectionState({
    this.isLoading = false,
    this.isUploading = false,
    this.isSeeding = false,
    this.analysis,
    this.selectedHotspot,
    this.errorMessage,
    this.successMessage,
    this.searchFilter = '',
    this.scopeFilter = 'All',
  });

  HotspotDetectionState copyWith({
    bool? isLoading,
    bool? isUploading,
    bool? isSeeding,
    HotspotAnalysisModel? analysis,
    DepartmentHotspotModel? selectedHotspot,
    bool clearSelectedHotspot = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? successMessage,
    bool clearSuccessMessage = false,
    String? searchFilter,
    String? scopeFilter,
  }) {
    return HotspotDetectionState(
      isLoading: isLoading ?? this.isLoading,
      isUploading: isUploading ?? this.isUploading,
      isSeeding: isSeeding ?? this.isSeeding,
      analysis: analysis ?? this.analysis,
      selectedHotspot: clearSelectedHotspot
          ? null
          : (selectedHotspot ?? this.selectedHotspot),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccessMessage ? null : (successMessage ?? this.successMessage),
      searchFilter: searchFilter ?? this.searchFilter,
      scopeFilter: scopeFilter ?? this.scopeFilter,
    );
  }

  List<DepartmentHotspotModel> get filteredDepartments {
    if (analysis == null) return [];
    var list = analysis!.allDepartmentsRanked;

    if (searchFilter.isNotEmpty) {
      final q = searchFilter.toLowerCase();
      list = list.where((d) {
        final nameMatch = d.department.toLowerCase().contains(q);
        final facilityMatch = (d.facility ?? '').toLowerCase().contains(q);
        final actMatch = d.topContributingActivity.toLowerCase().contains(q);
        return nameMatch || facilityMatch || actMatch;
      }).toList();
    }

    if (scopeFilter != 'All') {
      list = list.where((d) {
        if (scopeFilter == 'Scope 1') return d.scope1Tco2e > 0;
        if (scopeFilter == 'Scope 2') return d.scope2Tco2e > 0;
        if (scopeFilter == 'Scope 3') return d.scope3Tco2e > 0;
        return true;
      }).toList();
    }

    return list;
  }
}

class HotspotDetectionController extends StateNotifier<HotspotDetectionState> {
  final HotspotsApi _api;

  HotspotDetectionController([HotspotsApi? api])
      : _api = api ?? HotspotsApi(),
        super(const HotspotDetectionState()) {
    loadAnalysis();
  }

  Future<void> loadAnalysis({String? period}) async {
    state = state.copyWith(isLoading: true, clearErrorMessage: true);
    try {
      final result = await _api.getHotspotsAnalysis(period: period);
      state = state.copyWith(
        isLoading: false,
        analysis: result,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load hotspot analysis: ${e.toString()}',
      );
    }
  }

  Future<bool> uploadOperationalCsv(String csvText, {String period = '2026'}) async {
    state = state.copyWith(isUploading: true, clearErrorMessage: true, clearSuccessMessage: true);
    try {
      final uploadRes = await _api.uploadOperationalCsv(csvText: csvText, period: period);
      final refreshed = await _api.getHotspotsAnalysis(period: period);
      state = state.copyWith(
        isUploading: false,
        analysis: refreshed,
        successMessage: uploadRes.message,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        errorMessage: 'CSV Upload Failed: ${e.toString()}',
      );
      return false;
    }
  }

  Future<void> seedBenchmarkData() async {
    state = state.copyWith(isSeeding: true, clearErrorMessage: true, clearSuccessMessage: true);
    try {
      final seedRes = await _api.seedBenchmarkData();
      final refreshed = await _api.getHotspotsAnalysis();
      state = state.copyWith(
        isSeeding: false,
        analysis: refreshed,
        successMessage: seedRes.message,
      );
    } catch (e) {
      state = state.copyWith(
        isSeeding: false,
        errorMessage: 'Failed to seed benchmark data: ${e.toString()}',
      );
    }
  }

  void selectHotspot(DepartmentHotspotModel? hotspot) {
    state = state.copyWith(selectedHotspot: hotspot, clearSelectedHotspot: hotspot == null);
  }

  void setSearchFilter(String query) {
    state = state.copyWith(searchFilter: query);
  }

  void setScopeFilter(String scope) {
    state = state.copyWith(scopeFilter: scope);
  }

  void clearMessages() {
    state = state.copyWith(clearErrorMessage: true, clearSuccessMessage: true);
  }
}

final hotspotsApiProvider = Provider<HotspotsApi>((ref) => HotspotsApi());

final hotspotDetectionControllerProvider =
    StateNotifierProvider<HotspotDetectionController, HotspotDetectionState>((ref) {
  final api = ref.watch(hotspotsApiProvider);
  return HotspotDetectionController(api);
});
