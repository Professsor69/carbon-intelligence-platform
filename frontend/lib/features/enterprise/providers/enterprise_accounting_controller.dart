import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/enterprise_accounting_api.dart';
import '../data/enterprise_activities_api.dart';
import '../models/activity_record_model.dart';
import '../models/emissions_ledger_model.dart';

class EnterpriseAccountingState {
  final bool isLoading;
  final bool isCalculating;
  final String? errorMessage;
  final String? successMessage;
  final EmissionsSummaryModel? summary;
  final Scope2ComparisonModel? scope2Comparison;
  final List<EmissionsLedgerEntryModel> ledgerEntries;
  final List<ActivityRecordModel> activities;
  final List<CalculationRunModel> calculationRuns;
  final String selectedScope;
  final String selectedPeriod;
  final String selectedConsolidation;
  final String? selectedUnitId;
  final bool activeOnly;
  final bool? officialOnly;
  final EmissionsLedgerEntryModel? selectedEntryDetail;

  const EnterpriseAccountingState({
    this.isLoading = false,
    this.isCalculating = false,
    this.errorMessage,
    this.successMessage,
    this.summary,
    this.scope2Comparison,
    this.ledgerEntries = const [],
    this.activities = const [],
    this.calculationRuns = const [],
    this.selectedScope = 'ALL',
    this.selectedPeriod = 'ALL',
    this.selectedConsolidation = 'OPERATIONAL_CONTROL',
    this.selectedUnitId,
    this.activeOnly = true,
    this.officialOnly,
    this.selectedEntryDetail,
  });

  EnterpriseAccountingState copyWith({
    bool? isLoading,
    bool? isCalculating,
    String? errorMessage,
    String? successMessage,
    EmissionsSummaryModel? summary,
    Scope2ComparisonModel? scope2Comparison,
    List<EmissionsLedgerEntryModel>? ledgerEntries,
    List<ActivityRecordModel>? activities,
    List<CalculationRunModel>? calculationRuns,
    String? selectedScope,
    String? selectedPeriod,
    String? selectedConsolidation,
    String? selectedUnitId,
    bool? activeOnly,
    bool? officialOnly,
    EmissionsLedgerEntryModel? selectedEntryDetail,
    bool clearDetail = false,
  }) {
    return EnterpriseAccountingState(
      isLoading: isLoading ?? this.isLoading,
      isCalculating: isCalculating ?? this.isCalculating,
      errorMessage: errorMessage,
      successMessage: successMessage,
      summary: summary ?? this.summary,
      scope2Comparison: scope2Comparison ?? this.scope2Comparison,
      ledgerEntries: ledgerEntries ?? this.ledgerEntries,
      activities: activities ?? this.activities,
      calculationRuns: calculationRuns ?? this.calculationRuns,
      selectedScope: selectedScope ?? this.selectedScope,
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      selectedConsolidation: selectedConsolidation ?? this.selectedConsolidation,
      selectedUnitId: selectedUnitId ?? this.selectedUnitId,
      activeOnly: activeOnly ?? this.activeOnly,
      officialOnly: officialOnly ?? this.officialOnly,
      selectedEntryDetail: clearDetail ? null : (selectedEntryDetail ?? this.selectedEntryDetail),
    );
  }
}

class EnterpriseAccountingController extends StateNotifier<EnterpriseAccountingState> {
  final EnterpriseAccountingApi _api;
  final EnterpriseActivitiesApi _activitiesApi;

  EnterpriseAccountingController(this._api, [EnterpriseActivitiesApi? activitiesApi])
      : _activitiesApi = activitiesApi ?? EnterpriseActivitiesApi(),
        super(const EnterpriseAccountingState());

  /// Load complete carbon accounting dashboard data
  Future<void> loadDashboardData(String orgId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final periodParam = state.selectedPeriod == 'ALL' ? null : state.selectedPeriod;
      final scopeParam = state.selectedScope == 'ALL' ? null : state.selectedScope;

      final summaryFuture = _api.getEmissionsSummary(
        orgId: orgId,
        period: periodParam,
        unitId: state.selectedUnitId,
        consolidation: state.selectedConsolidation,
      );

      final scope2Future = _api.getScope2Comparison(
        orgId: orgId,
        period: periodParam,
      );

      final ledgerFuture = _api.getEmissionsLedger(
        orgId: orgId,
        scope: scopeParam,
        period: periodParam,
        unitId: state.selectedUnitId,
        activeOnly: state.activeOnly,
        officialOnly: state.officialOnly,
      );

      final runsFuture = _api.getCalculationRuns(
        orgId: orgId,
        period: periodParam,
      );

      final activitiesFuture = _activitiesApi.getActivities(
        orgId: orgId,
        period: periodParam,
      );

      final results = await Future.wait([
        summaryFuture,
        scope2Future,
        ledgerFuture,
        runsFuture,
        activitiesFuture,
      ]);

      state = state.copyWith(
        isLoading: false,
        summary: results[0] as EmissionsSummaryModel,
        scope2Comparison: results[1] as Scope2ComparisonModel,
        ledgerEntries: results[2] as List<EmissionsLedgerEntryModel>,
        calculationRuns: results[3] as List<CalculationRunModel>,
        activities: results[4] as List<ActivityRecordModel>,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load carbon accounting data: ${e.toString()}',
      );
    }
  }

  void setScopeFilter(String orgId, String scope) {
    state = state.copyWith(selectedScope: scope);
    loadDashboardData(orgId);
  }

  void setPeriodFilter(String orgId, String period) {
    state = state.copyWith(selectedPeriod: period);
    loadDashboardData(orgId);
  }

  void setConsolidationMethod(String orgId, String method) {
    state = state.copyWith(selectedConsolidation: method);
    loadDashboardData(orgId);
  }

  void setUnitFilter(String orgId, String? unitId) {
    state = state.copyWith(selectedUnitId: unitId);
    loadDashboardData(orgId);
  }

  void setActiveOnlyFilter(String orgId, bool activeOnly) {
    state = state.copyWith(activeOnly: activeOnly);
    loadDashboardData(orgId);
  }

  /// Trigger calculation run
  Future<bool> triggerCalculation({
    required String orgId,
    required String reportingPeriod,
    String gwpVersion = 'AR6',
    bool includeUnverified = false,
  }) async {
    state = state.copyWith(isCalculating: true, errorMessage: null, successMessage: null);
    try {
      final run = await _api.calculateEmissions(
        orgId: orgId,
        reportingPeriod: reportingPeriod,
        gwpVersion: gwpVersion,
        includeUnverified: includeUnverified,
      );
      state = state.copyWith(
        isCalculating: false,
        successMessage: 'Successfully calculated emissions for $reportingPeriod: ${run.totalEmissionsTco2e.toStringAsFixed(2)} tCO2e generated (${run.totalActivitiesProcessed} activities).',
      );
      await loadDashboardData(orgId);
      return true;
    } catch (e) {
      state = state.copyWith(
        isCalculating: false,
        errorMessage: 'Calculation failed: ${e.toString()}',
      );
      return false;
    }
  }

  /// Trigger recalculation with audit superseding
  Future<bool> triggerRecalculation({
    required String orgId,
    required String reportingPeriod,
    required String recalculationReason,
    String gwpVersion = 'AR6',
  }) async {
    state = state.copyWith(isCalculating: true, errorMessage: null, successMessage: null);
    try {
      await _api.recalculateEmissions(
        orgId: orgId,
        reportingPeriod: reportingPeriod,
        recalculationReason: recalculationReason,
        gwpVersion: gwpVersion,
      );
      state = state.copyWith(
        isCalculating: false,
        successMessage: 'Recalculation completed for $reportingPeriod. Historical entries preserved and superseded.',
      );
      await loadDashboardData(orgId);
      return true;
    } catch (e) {
      state = state.copyWith(
        isCalculating: false,
        errorMessage: 'Recalculation failed: ${e.toString()}',
      );
      return false;
    }
  }

  /// Fetch specific entry provenance details
  Future<void> selectEntryDetail(String orgId, String entryId) async {
    try {
      final detail = await _api.getLedgerEntryDetail(orgId: orgId, entryId: entryId);
      state = state.copyWith(selectedEntryDetail: detail);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to fetch provenance details: ${e.toString()}');
    }
  }

  void clearEntryDetail() {
    state = state.copyWith(clearDetail: true);
  }

  void clearAlerts() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }
}

final enterpriseAccountingApiProvider = Provider<EnterpriseAccountingApi>((ref) {
  return EnterpriseAccountingApi();
});

final enterpriseAccountingControllerProvider =
    StateNotifierProvider<EnterpriseAccountingController, EnterpriseAccountingState>((ref) {
  final api = ref.watch(enterpriseAccountingApiProvider);
  return EnterpriseAccountingController(api);
});
