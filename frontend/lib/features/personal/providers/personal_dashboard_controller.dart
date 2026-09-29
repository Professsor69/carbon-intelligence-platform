import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/personal_api.dart';
import '../models/activity_model.dart';
import '../models/carbon_models.dart';
import '../../../core/api/api_exceptions.dart';

class PersonalDashboardState {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final TodayCarbonModel? todayCarbon;
  final HistoryCarbonModel? history;
  final int historyDays;
  final BreakdownCarbonModel? breakdown;
  final List<PersonalActivityModel> activities;
  final List<EmissionFactorModel> emissionFactors;

  const PersonalDashboardState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.todayCarbon,
    this.history,
    this.historyDays = 7,
    this.breakdown,
    this.activities = const [],
    this.emissionFactors = const [],
  });

  bool get isEmpty =>
      (todayCarbon == null || todayCarbon!.activityCount == 0) && activities.isEmpty;

  PersonalDashboardState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    TodayCarbonModel? todayCarbon,
    HistoryCarbonModel? history,
    int? historyDays,
    BreakdownCarbonModel? breakdown,
    List<PersonalActivityModel>? activities,
    List<EmissionFactorModel>? emissionFactors,
  }) {
    return PersonalDashboardState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
      todayCarbon: todayCarbon ?? this.todayCarbon,
      history: history ?? this.history,
      historyDays: historyDays ?? this.historyDays,
      breakdown: breakdown ?? this.breakdown,
      activities: activities ?? this.activities,
      emissionFactors: emissionFactors ?? this.emissionFactors,
    );
  }
}

final personalApiProvider = Provider<PersonalApi>((ref) {
  return PersonalApi();
});

class PersonalDashboardController extends StateNotifier<PersonalDashboardState> {
  final PersonalApi _api;

  PersonalDashboardController(this._api) : super(const PersonalDashboardState()) {
    loadDashboardData();
  }

  Future<void> loadDashboardData({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }
    try {
      final results = await Future.wait([
        _api.getTodayCarbon(),
        _api.getCarbonHistory(days: state.historyDays),
        _api.getCarbonBreakdown(),
        _api.getActivities(limit: 50),
        _api.getEmissionFactors(),
      ]);

      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        todayCarbon: results[0] as TodayCarbonModel,
        history: results[1] as HistoryCarbonModel,
        breakdown: results[2] as BreakdownCarbonModel,
        activities: results[3] as List<PersonalActivityModel>,
        emissionFactors: results[4] as List<EmissionFactorModel>,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load personal carbon data. Please retry.',
      );
    }
  }

  Future<void> setHistoryDays(int days) async {
    if (state.historyDays == days) return;
    state = state.copyWith(historyDays: days);
    try {
      final history = await _api.getCarbonHistory(days: days);
      state = state.copyWith(history: history);
    } catch (_) {}
  }

  Future<bool> addActivity({
    required DateTime activityDate,
    required String category,
    required String activityType,
    required double amount,
    required String unit,
    Map<String, dynamic>? metadata,
  }) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      await _api.createActivity(
        activityDate: activityDate,
        category: category,
        activityType: activityType,
        amount: amount,
        unit: unit,
        metadata: metadata,
      );
      state = state.copyWith(isSubmitting: false);
      await loadDashboardData(silent: true);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to save activity.',
      );
      return false;
    }
  }

  Future<bool> editActivity({
    required String id,
    DateTime? activityDate,
    String? activityType,
    double? amount,
    String? unit,
    Map<String, dynamic>? metadata,
  }) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      await _api.updateActivity(
        id,
        activityDate: activityDate,
        activityType: activityType,
        amount: amount,
        unit: unit,
        metadata: metadata,
      );
      state = state.copyWith(isSubmitting: false);
      await loadDashboardData(silent: true);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to update activity.',
      );
      return false;
    }
  }

  Future<bool> deleteActivity(String id) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      await _api.deleteActivity(id);
      state = state.copyWith(isSubmitting: false);
      await loadDashboardData(silent: true);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to delete activity.',
      );
      return false;
    }
  }

  double calculateLocalEstimate(String category, String activityType, double amount) {
    if (amount <= 0) return 0.0;
    final cat = category.toLowerCase().trim();
    final type = activityType.toLowerCase().trim();

    final ef = state.emissionFactors.firstWhere(
      (f) =>
          f.category.toLowerCase() == cat &&
          f.activityType.toLowerCase() == type,
      orElse: () => state.emissionFactors.firstWhere(
        (f) => f.category.toLowerCase() == cat,
        orElse: () => EmissionFactorModel(
          id: '',
          category: cat,
          activityType: type,
          unit: cat == 'electricity' ? 'kWh' : 'km',
          factor: cat == 'electricity' ? 0.385 : 0.170,
          factorUnit: '',
          source: '',
          region: '',
        ),
      ),
    );
    return double.parse((amount * ef.factor).toStringAsFixed(2));
  }
}

final personalDashboardProvider =
    StateNotifierProvider<PersonalDashboardController, PersonalDashboardState>((ref) {
  final api = ref.watch(personalApiProvider);
  return PersonalDashboardController(api);
});
