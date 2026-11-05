/// Recommendations Controller — Riverpod State
/// =============================================
/// Task-702 / US-7
///
/// Follows the exact StateNotifier pattern established in
/// [PersonalDashboardController]:
///   - Immutable state class with copyWith
///   - Provider exported at the bottom of the file
///   - API calls delegated to [RecommendationsApi]
///   - Typed [ApiException] handling

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/recommendations_api.dart';
import '../models/recommendation_model.dart';
import '../../../core/api/api_exceptions.dart';

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class RecommendationsState {
  final bool isLoading;
  /// Key of the recommendation currently being applied (null if none)
  final String? applyingKey;
  final String? errorMessage;
  final RecommendationsResponse? response;
  /// Keys that were applied in this session (for optimistic UI update)
  final Set<String> appliedThisSession;

  const RecommendationsState({
    this.isLoading = false,
    this.applyingKey,
    this.errorMessage,
    this.response,
    this.appliedThisSession = const {},
  });

  List<RecommendationItem> get recommendations =>
      response?.recommendations ?? [];

  bool get hasData => response != null && recommendations.isNotEmpty;

  bool get isPersonalized => response?.isPersonalized ?? false;

  bool isApplied(String key) =>
      appliedThisSession.contains(key) ||
      (recommendations
          .any((r) => r.key == key && r.isApplied));

  RecommendationsState copyWith({
    bool? isLoading,
    String? applyingKey,
    bool clearApplyingKey = false,
    String? errorMessage,
    bool clearError = false,
    RecommendationsResponse? response,
    Set<String>? appliedThisSession,
  }) {
    return RecommendationsState(
      isLoading: isLoading ?? this.isLoading,
      applyingKey: clearApplyingKey ? null : (applyingKey ?? this.applyingKey),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      response: response ?? this.response,
      appliedThisSession: appliedThisSession ?? this.appliedThisSession,
    );
  }
}

// ---------------------------------------------------------------------------
// Controller
// ---------------------------------------------------------------------------

class RecommendationsController
    extends StateNotifier<RecommendationsState> {
  final RecommendationsApi _api;

  RecommendationsController(this._api)
      : super(const RecommendationsState()) {
    loadRecommendations();
  }

  /// Fetch (or refresh) recommendations from the backend.
  Future<void> loadRecommendations({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(isLoading: true, clearError: true);
    }
    try {
      final resp = await _api.getRecommendations(topN: 5);
      state = state.copyWith(
        isLoading: false,
        response: resp,
        clearError: true,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load recommendations. Please retry.',
      );
    }
  }

  /// Apply a recommendation (US-7 AC-2: log intent, begin tracking).
  ///
  /// Returns `true` on success so the UI can show a confirmation snackbar.
  Future<bool> applyRecommendation(String key) async {
    state = state.copyWith(applyingKey: key, clearError: true);
    try {
      await _api.applyRecommendation(key);

      // Optimistic update: mark as applied locally
      final updated = {...state.appliedThisSession, key};
      state = state.copyWith(
        clearApplyingKey: true,
        appliedThisSession: updated,
      );

      // Silently refresh to sync server state
      await loadRecommendations(silent: true);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        clearApplyingKey: true,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        clearApplyingKey: true,
        errorMessage: 'Failed to apply recommendation.',
      );
      return false;
    }
  }

  /// Rate recommendation relevance (AC-07-05 / FR-07-08).
  Future<bool> rateRelevance(
    String key, {
    required bool isRelevant,
    int? ratingScore,
  }) async {
    try {
      await _api.submitFeedback(
        key,
        isRelevant: isRelevant,
        ratingScore: ratingScore,
      );
      // Silently refresh to update local rating status
      await loadRecommendations(silent: true);
      return true;
    } catch (_) {
      return false;
    }
  }
}

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final recommendationsApiProvider = Provider<RecommendationsApi>((ref) {
  return RecommendationsApi();
});

final recommendationsProvider = StateNotifierProvider<
    RecommendationsController, RecommendationsState>((ref) {
  final api = ref.watch(recommendationsApiProvider);
  return RecommendationsController(api);
});
