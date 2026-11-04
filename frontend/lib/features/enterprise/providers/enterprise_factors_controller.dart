import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/enterprise_factors_api.dart';
import '../models/emission_factor_model.dart';

class EnterpriseFactorsState {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;
  final List<EmissionFactorModel> factors;
  final String selectedGeography;
  final String selectedCategory;
  final String searchQuery;

  const EnterpriseFactorsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
    this.factors = const [],
    this.selectedGeography = 'ALL',
    this.selectedCategory = 'ALL',
    this.searchQuery = '',
  });

  EnterpriseFactorsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    List<EmissionFactorModel>? factors,
    String? selectedGeography,
    String? selectedCategory,
    String? searchQuery,
  }) {
    return EnterpriseFactorsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
      successMessage: successMessage,
      factors: factors ?? this.factors,
      selectedGeography: selectedGeography ?? this.selectedGeography,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class EnterpriseFactorsController extends StateNotifier<EnterpriseFactorsState> {
  final EnterpriseFactorsApi _api;

  EnterpriseFactorsController([EnterpriseFactorsApi? api])
      : _api = api ?? EnterpriseFactorsApi(),
        super(const EnterpriseFactorsState());

  void setGeography(String geo) {
    state = state.copyWith(selectedGeography: geo);
    loadFactors();
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
    loadFactors();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    loadFactors();
  }

  Future<void> loadFactors() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final geo = state.selectedGeography == 'ALL' ? null : state.selectedGeography;
      final cat = state.selectedCategory == 'ALL' ? null : state.selectedCategory;
      final search = state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim();

      final factors = await _api.getFactors(
        geography: geo,
        category: cat,
        search: search,
        currentOnly: true,
      );
      state = state.copyWith(
        isLoading: false,
        factors: factors,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load emission factors: ${e.toString()}',
      );
    }
  }

  Future<bool> createCustomFactor(Map<String, dynamic> data) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null, successMessage: null);
    try {
      await _api.createCustomFactor(data);
      state = state.copyWith(
        isSubmitting: false,
        successMessage: 'Custom emission factor published successfully.',
      );
      await loadFactors();
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to create factor: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> versionFactor(String factorId, Map<String, dynamic> data) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null, successMessage: null);
    try {
      await _api.versionFactor(factorId, data);
      state = state.copyWith(
        isSubmitting: false,
        successMessage: 'New emission factor version created successfully.',
      );
      await loadFactors();
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to create new version: ${e.toString()}',
      );
      return false;
    }
  }

  void clearAlerts() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }
}

final enterpriseFactorsApiProvider = Provider<EnterpriseFactorsApi>((ref) {
  return EnterpriseFactorsApi();
});

final enterpriseFactorsControllerProvider =
    StateNotifierProvider<EnterpriseFactorsController, EnterpriseFactorsState>((ref) {
  final api = ref.watch(enterpriseFactorsApiProvider);
  return EnterpriseFactorsController(api);
});
