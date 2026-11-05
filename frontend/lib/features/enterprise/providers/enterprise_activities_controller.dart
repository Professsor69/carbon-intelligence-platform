import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/enterprise_activities_api.dart';
import '../models/activity_record_model.dart';
import '../models/import_batch_model.dart';

class EnterpriseActivitiesState {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;
  final List<ActivityRecordModel> activities;
  final List<ImportBatchModel> batches;
  final String selectedCategory;
  final String selectedReviewStatus;
  final ImportUploadResponse? currentUpload;
  final IngestionValidationResult? currentValidation;
  final Map<String, String> currentMapping;

  const EnterpriseActivitiesState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
    this.activities = const [],
    this.batches = const [],
    this.selectedCategory = 'ALL',
    this.selectedReviewStatus = 'ALL',
    this.currentUpload,
    this.currentValidation,
    this.currentMapping = const {},
  });

  EnterpriseActivitiesState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    List<ActivityRecordModel>? activities,
    List<ImportBatchModel>? batches,
    String? selectedCategory,
    String? selectedReviewStatus,
    ImportUploadResponse? currentUpload,
    bool clearUpload = false,
    IngestionValidationResult? currentValidation,
    bool clearValidation = false,
    Map<String, String>? currentMapping,
  }) {
    return EnterpriseActivitiesState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
      successMessage: successMessage,
      activities: activities ?? this.activities,
      batches: batches ?? this.batches,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedReviewStatus: selectedReviewStatus ?? this.selectedReviewStatus,
      currentUpload: clearUpload ? null : (currentUpload ?? this.currentUpload),
      currentValidation: clearValidation ? null : (currentValidation ?? this.currentValidation),
      currentMapping: currentMapping ?? this.currentMapping,
    );
  }
}

class EnterpriseActivitiesController extends StateNotifier<EnterpriseActivitiesState> {
  final EnterpriseActivitiesApi _api;

  EnterpriseActivitiesController([EnterpriseActivitiesApi? api])
      : _api = api ?? EnterpriseActivitiesApi(),
        super(const EnterpriseActivitiesState());

  void setCategoryFilter(String category, String orgId) {
    state = state.copyWith(selectedCategory: category);
    loadActivities(orgId);
  }

  void setReviewStatusFilter(String status, String orgId) {
    state = state.copyWith(selectedReviewStatus: status);
    loadActivities(orgId);
  }

  void updateMapping(String field, String column) {
    final updated = Map<String, String>.from(state.currentMapping);
    updated[field] = column;
    state = state.copyWith(currentMapping: updated);
  }

  Future<void> loadActivities(String orgId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final category = state.selectedCategory == 'ALL' ? null : state.selectedCategory;
      final status = state.selectedReviewStatus == 'ALL' ? null : state.selectedReviewStatus;

      final records = await _api.getActivities(
        orgId: orgId,
        category: category,
        reviewStatus: status,
      );
      state = state.copyWith(
        isLoading: false,
        activities: records,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load activity records: ${e.toString()}',
      );
    }
  }

  Future<void> loadBatches(String orgId) async {
    try {
      final batches = await _api.getIngestionBatches(orgId: orgId);
      state = state.copyWith(batches: batches);
    } catch (_) {
      // Background load, fail gracefully
    }
  }

  Future<bool> createManualActivity({
    required String orgId,
    required Map<String, dynamic> data,
  }) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null, successMessage: null);
    try {
      await _api.createManualActivity(orgId: orgId, data: data);
      state = state.copyWith(
        isSubmitting: false,
        successMessage: 'Activity record recorded successfully.',
      );
      await loadActivities(orgId);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to record activity: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> uploadFile({
    required String orgId,
    required String fileName,
    required List<int> bytes,
    String? unitId,
  }) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null, clearValidation: true);
    try {
      final res = await _api.uploadIngestionFile(
        orgId: orgId,
        fileName: fileName,
        bytes: bytes,
        unitId: unitId,
      );
      state = state.copyWith(
        isSubmitting: false,
        currentUpload: res,
        currentMapping: res.suggestedMapping,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'File upload failed: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> validateCurrentBatch({
    required String orgId,
    String? unitId,
  }) async {
    if (state.currentUpload == null) return false;
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final valRes = await _api.validateBatch(
        orgId: orgId,
        batchId: state.currentUpload!.batchId,
        mapping: state.currentMapping,
        unitId: unitId,
      );
      state = state.copyWith(
        isSubmitting: false,
        currentValidation: valRes,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Validation failed: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> commitCurrentBatch({
    required String orgId,
    String? unitId,
  }) async {
    if (state.currentUpload == null) return false;
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final res = await _api.commitBatch(
        orgId: orgId,
        batchId: state.currentUpload!.batchId,
        unitId: unitId,
      );
      final count = res['committed_records'] ?? 0;
      state = state.copyWith(
        isSubmitting: false,
        successMessage: 'Successfully committed $count activity records.',
        clearUpload: true,
        clearValidation: true,
      );
      await loadActivities(orgId);
      await loadBatches(orgId);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to commit batch: ${e.toString()}',
      );
      return false;
    }
  }

  Future<void> cancelCurrentBatch(String orgId) async {
    if (state.currentUpload == null) return;
    try {
      await _api.cancelBatch(
        orgId: orgId,
        batchId: state.currentUpload!.batchId,
      );
    } catch (_) {}
    state = state.copyWith(
      clearUpload: true,
      clearValidation: true,
      currentMapping: {},
    );
  }

  void clearAlerts() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }
}

final enterpriseActivitiesApiProvider = Provider<EnterpriseActivitiesApi>((ref) {
  return EnterpriseActivitiesApi();
});

final enterpriseActivitiesControllerProvider =
    StateNotifierProvider<EnterpriseActivitiesController, EnterpriseActivitiesState>((ref) {
  final api = ref.watch(enterpriseActivitiesApiProvider);
  return EnterpriseActivitiesController(api);
});
