/// AI Recommendations Card — Dashboard Widget
/// ============================================
/// Task-702 / US-7  (FR-AI-001, FR-AI-003)
///
/// Displays a scrollable horizontal list of AI-generated recommendation cards
/// on the Personal Dashboard.  Each card shows:
///   - Category icon + colour-coded pill
///   - Recommendation title & 2-line description
///   - Estimated annual CO₂e saving badge
///   - Effort level chip (Low / Medium / High)
///   - Optional cost saving hint
///   - "Apply" / "Applied ✓" action button
///
/// Acceptance Criteria (US-7):
///   ✔ ≥ 2 cards shown when user has ≥ 1 week of data
///   ✔ Clicking "Apply" calls the controller which persists the intent
///   ✔ Applied cards show a confirmed state immediately (optimistic update)
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../models/recommendation_model.dart';
import '../../providers/recommendations_controller.dart';
import '../../../personal/providers/personal_initiatives_controller.dart';

// ── Colour palette for effort levels ────────────────────────────────────────
const _effortColors = {
  'Low': Color(0xFF16A34A),
  'Medium': Color(0xFFD97706),
  'High': Color(0xFFDC2626),
};

const _effortBgColors = {
  'Low': Color(0xFFDCFCE7),
  'Medium': Color(0xFFFEF3C7),
  'High': Color(0xFFFEE2E2),
};

// ── Category → icon + accent colour ─────────────────────────────────────────
IconData _categoryIcon(String category, String iconHint) {
  switch (iconHint) {
    case 'electric_car':
      return Icons.electric_car_rounded;
    case 'directions_bus':
      return Icons.directions_bus_rounded;
    case 'directions_bike':
      return Icons.directions_bike_rounded;
    case 'group':
      return Icons.group_rounded;
    case 'solar_power':
      return Icons.solar_power_rounded;
    case 'schedule':
      return Icons.schedule_rounded;
    case 'home_repair_service':
      return Icons.home_repair_service_rounded;
    case 'event_note':
      return Icons.event_note_rounded;
    case 'flag':
      return Icons.flag_rounded;
    default:
      return category == 'transportation'
          ? Icons.directions_car_rounded
          : Icons.bolt_rounded;
  }
}

Color _categoryAccent(String category) {
  switch (category) {
    case 'transportation':
      return const Color(0xFF0EA5E9);
    case 'electricity':
      return const Color(0xFFF59E0B);
    default:
      return CIColors.forest600;
  }
}

// ── Public widget ────────────────────────────────────────────────────────────

/// Drop-in dashboard section card for AI recommendations.
///
/// Usage in [PersonalDashboardPage]:
/// ```dart
/// const AiRecommendationsCard(),
/// ```
class AiRecommendationsCard extends ConsumerWidget {
  const AiRecommendationsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recommendationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section Header ────────────────────────────────────────────────
        _SectionHeader(isPersonalized: state.isPersonalized),
        const SizedBox(height: 12),

        // ── Content ───────────────────────────────────────────────────────
        if (state.isLoading)
          _LoadingShimmer()
        else if (state.errorMessage != null)
          _ErrorBanner(
            message: state.errorMessage!,
            onRetry: () => ref
                .read(recommendationsProvider.notifier)
                .loadRecommendations(),
          )
        else if (!state.hasData)
          _EmptyState()
        else
          _RecommendationsList(
            items: state.recommendations,
            applyingKey: state.applyingKey,
            isApplied: state.isApplied,
            onApply: (key) async {
              final success = await ref
                  .read(recommendationsProvider.notifier)
                  .applyRecommendation(key);
              if (success) {
                ref
                    .read(personalInitiativesControllerProvider.notifier)
                    .fetchInitiatives();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Recommendation applied! Initiative created and tracking started (US-10-P).',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: CIColors.forest700,
                      duration: const Duration(seconds: 3),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                }
              }
            },
            onRate: (key, isRelevant) async {
              await ref
                  .read(recommendationsProvider.notifier)
                  .rateRelevance(
                    key,
                    isRelevant: isRelevant,
                    ratingScore: isRelevant ? 5 : 1,
                  );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isRelevant
                          ? 'Thank you! Marked as relevant to your lifestyle (AC-07-05) 👍'
                          : 'Feedback noted: Marked as not relevant (AC-07-05) 👎',
                      style: const TextStyle(fontSize: 12),
                    ),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    margin: const EdgeInsets.all(16),
                  ),
                );
              }
            },
          ),
      ],
    );
  }
}

// ── Section header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final bool isPersonalized;
  const _SectionHeader({required this.isPersonalized});

  @override
  Widget build(BuildContext context) {
    final badge = !isPersonalized
        ? Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(
                  Icons.info_outline_rounded,
                  size: 11,
                  color: Color(0xFFD97706),
                ),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'General Suggestions (Provisional < 7 days)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFD97706),
                    ),
                  ),
                ),
              ],
            ),
          )
        : Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(
                  Icons.verified_rounded,
                  size: 10,
                  color: Color(0xFF16A34A),
                ),
                SizedBox(width: 3),
                Flexible(
                  child: Text(
                    'Personalised (Based on your history)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
              ],
            ),
          );

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [CIColors.forest600, CIColors.forest700],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: CIColors.forest600.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'AI-Driven Recommendations',
                      style: CITypography.h3.copyWith(fontSize: 15),
                    ),
                    Text(
                      isPersonalized
                          ? 'Personalised to your emission patterns'
                          : 'Log more data for personalised insights',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CITypography.caption.copyWith(
                        color: CIColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        badge,
      ],
    );
  }
}

// ── Recommendations horizontal scroll list ───────────────────────────────────

class _RecommendationsList extends StatelessWidget {
  final List<RecommendationItem> items;
  final String? applyingKey;
  final bool Function(String key) isApplied;
  final Future<void> Function(String key) onApply;
  final Future<void> Function(String key, bool isRelevant) onRate;

  const _RecommendationsList({
    required this.items,
    required this.applyingKey,
    required this.isApplied,
    required this.onApply,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 298,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final item = items[i];
          return _RecommendationCard(
            item: item,
            isApplying: applyingKey == item.key,
            isApplied: isApplied(item.key),
            onApply: () => onApply(item.key),
            onRate: (isRelevant) => onRate(item.key, isRelevant),
          );
        },
      ),
    );
  }
}

// ── Individual recommendation card ───────────────────────────────────────────

class _RecommendationCard extends StatelessWidget {
  final RecommendationItem item;
  final bool isApplying;
  final bool isApplied;
  final VoidCallback onApply;
  final Future<void> Function(bool isRelevant) onRate;

  const _RecommendationCard({
    required this.item,
    required this.isApplying,
    required this.isApplied,
    required this.onApply,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final accent = _categoryAccent(item.category);
    final icon = _categoryIcon(item.category, item.icon);
    final effortColor = _effortColors[item.effortLevel] ?? CIColors.forest600;
    final effortBg =
        _effortBgColors[item.effortLevel] ?? const Color(0xFFDCFCE7);

    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
        border: Border.all(
          color: isApplied
              ? CIColors.forest400.withValues(alpha: 0.6)
              : const Color(0xFFE5E7EB),
          width: isApplied ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
          if (isApplied)
            BoxShadow(
              color: CIColors.forest400.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.07),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(CISpacing.radiusLg),
                topRight: Radius.circular(CISpacing.radiusLg),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accent, size: 16),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: CITypography.bodyMedium.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: CIColors.textPrimary,
                      height: 1.3,
                    ),
                  ),
                ),
                if (isApplied)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF16A34A),
                      size: 16,
                    ),
                  ),
              ],
            ),
          ),

          // ── Description ────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 4),
              child: Text(
                item.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: CITypography.caption.copyWith(
                  color: CIColors.textSecondary,
                  fontSize: 11.5,
                  height: 1.45,
                ),
              ),
            ),
          ),

          // ── Metrics row ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                // CO₂e saving badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.co2_rounded,
                        size: 11,
                        color: Color(0xFF16A34A),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '−${item.estimatedSavingKgCo2ePerYear.toStringAsFixed(0)} kg/yr',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                // Effort chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: effortBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: effortColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    '${item.effortLevel} effort',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: effortColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ── Relevance rating (AC-07-05 / FR-07-08) ────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Relevant for you?',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: CIColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: () => onRate(true),
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color:
                              item.userFeedbackRating != null &&
                                  item.userFeedbackRating! >= 4
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color:
                                item.userFeedbackRating != null &&
                                    item.userFeedbackRating! >= 4
                                ? const Color(0xFF86EFAC)
                                : const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.thumb_up_alt_outlined,
                              size: 11,
                              color:
                                  item.userFeedbackRating != null &&
                                      item.userFeedbackRating! >= 4
                                  ? const Color(0xFF16A34A)
                                  : CIColors.textSecondary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Yes',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color:
                                    item.userFeedbackRating != null &&
                                        item.userFeedbackRating! >= 4
                                    ? const Color(0xFF16A34A)
                                    : CIColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => onRate(false),
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color:
                              item.userFeedbackRating != null &&
                                  item.userFeedbackRating! < 3
                              ? const Color(0xFFFEE2E2)
                              : const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color:
                                item.userFeedbackRating != null &&
                                    item.userFeedbackRating! < 3
                                ? const Color(0xFFFCA5A5)
                                : const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.thumb_down_alt_outlined,
                              size: 11,
                              color:
                                  item.userFeedbackRating != null &&
                                      item.userFeedbackRating! < 3
                                  ? const Color(0xFFDC2626)
                                  : CIColors.textSecondary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'No',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color:
                                    item.userFeedbackRating != null &&
                                        item.userFeedbackRating! < 3
                                    ? const Color(0xFFDC2626)
                                    : CIColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ── Apply button ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: SizedBox(
              width: double.infinity,
              height: 34,
              child: isApplied
                  ? OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Color(0xFF16A34A),
                      ),
                      label: const Text(
                        'Applied — Tracking Impact',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFF86EFAC),
                          width: 1.5,
                        ),
                        backgroundColor: const Color(0xFFF0FDF4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            CISpacing.radiusMd,
                          ),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    )
                  : ElevatedButton(
                      onPressed: isApplying ? null : onApply,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CIColors.forest700,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: CIColors.forest700.withValues(
                          alpha: 0.6,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            CISpacing.radiusMd,
                          ),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: isApplying
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Apply & Track Initiative',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty / loading / error states ───────────────────────────────────────────

class _LoadingShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 226,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (_, _) => Container(
          width: 272,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(CISpacing.radiusLg),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              Container(
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(CISpacing.radiusLg),
                    topRight: Radius.circular(CISpacing.radiusLg),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 10, color: const Color(0xFFF3F4F6)),
                    const SizedBox(height: 6),
                    Container(
                      height: 10,
                      width: 180,
                      color: const Color(0xFFF3F4F6),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 10,
                      width: 140,
                      color: const Color(0xFFF3F4F6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: Color(0xFFD1D5DB),
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Log at least 7 days of activity',
                  style: CITypography.bodyMedium.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Once you have a week of data, the AI will generate personalised recommendations for your biggest emission sources.',
                  style: CITypography.caption.copyWith(
                    color: CIColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(CISpacing.radiusMd),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: CIColors.error,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'Retry',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
