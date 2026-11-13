import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../models/sustainability_score_model.dart';
import '../../providers/sustainability_score_controller.dart';
import '../../providers/personal_dashboard_controller.dart';

class SustainabilityScoreCard extends ConsumerStatefulWidget {
  const SustainabilityScoreCard({super.key});

  @override
  ConsumerState<SustainabilityScoreCard> createState() =>
      _SustainabilityScoreCardState();
}

class _SustainabilityScoreCardState
    extends ConsumerState<SustainabilityScoreCard> {
  bool _showFactors = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sustainabilityScoreControllerProvider);

    if (state.isLoading && state.score == null) {
      return _buildLoadingSkeleton();
    }

    final scoreData = state.score;
    if (scoreData == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
        border: Border.all(
          color: scoreData.isProvisional
              ? const Color(0xFFFDE68A)
              : const Color(0xFFE5E7EB),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Bar ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        scoreData.gradeColor,
                        scoreData.gradeColor.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: scoreData.gradeColor.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shield_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Personal Sustainability Score',
                            style: CITypography.h3.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (scoreData.isProvisional)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFFDE68A),
                                ),
                              ),
                              child: const Text(
                                'Provisional (<7 days)',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFA7F3D0),
                                ),
                              ),
                              child: const Text(
                                'Verified Score',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF047857),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          Text(
                            'Normalized 0–100 index • ',
                            style: CITypography.caption.copyWith(
                              color: CIColors.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              state.calculationSource,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF374151),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Recalculate Dynamic Score',
                  icon: const Icon(
                    Icons.refresh_rounded,
                    size: 20,
                    color: CIColors.forest700,
                  ),
                  onPressed: () {
                    final activities = ref
                        .read(personalDashboardProvider)
                        .activities;
                    ref
                        .read(sustainabilityScoreControllerProvider.notifier)
                        .recalculateFromData(activities: activities);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Sustainability score dynamically recalculated from ${activities.isNotEmpty ? "${activities.length} logged activities" : "clean baseline"}.',
                        ),
                        duration: const Duration(seconds: 2),
                        backgroundColor: const Color(0xFF0F291E),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          // ── Main Hero Section (Score Gauge + Insights) ───────────────
          Padding(
            padding: const EdgeInsets.all(20),
            child: Builder(
              builder: (context) {
                final isWide = MediaQuery.sizeOf(context).width > 650;
                final detailsCol = Column(
                  crossAxisAlignment: isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  children: [
                    Text(
                      scoreData.headline,
                      textAlign: isWide ? TextAlign.left : TextAlign.center,
                      style: CITypography.body.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: CIColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      scoreData.explanation,
                      textAlign: isWide ? TextAlign.left : TextAlign.center,
                      style: CITypography.caption.copyWith(
                        fontSize: 12.5,
                        color: CIColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Highlight Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
                      children: [
                        _buildPill(
                          icon: Icons.eco_rounded,
                          label: 'Strength: ${scoreData.primaryStrength}',
                          color: const Color(0xFF059669),
                          bgColor: const Color(0xFFECFDF5),
                        ),
                        _buildPill(
                          icon: Icons.tips_and_updates_rounded,
                          label:
                              'Focus: ${scoreData.primaryImprovementArea}',
                          color: const Color(0xFF2563EB),
                          bgColor: const Color(0xFFEFF6FF),
                        ),
                      ],
                    ),
                  ],
                );

                if (!isWide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildRadialGauge(scoreData),
                      const SizedBox(height: 20),
                      detailsCol,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildRadialGauge(scoreData),
                    const SizedBox(width: 28),
                    Expanded(child: detailsCol),
                  ],
                );
              },
            ),
          ),

          // ── Toggle Factor Breakdown & Trend ─────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(CISpacing.radiusLg),
                bottomRight: Radius.circular(CISpacing.radiusLg),
              ),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      _showFactors = !_showFactors;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: LayoutBuilder(
                      builder: (ctx, constraints) {
                        final isMobile = constraints.maxWidth < 620;
                        final titleRow = Row(
                          children: [
                            Icon(
                              _showFactors
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 20,
                              color: CIColors.forest700,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _showFactors
                                    ? 'Hide Scoring Pillars & Historical Trend'
                                    : 'View 4-Pillar Score Breakdown & History (US-09-P)',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: CIColors.forest700,
                                ),
                              ),
                            ),
                          ],
                        );

                        final coverageText = Text(
                          'Coverage: ${scoreData.trackedDaysCount} days (${scoreData.dataConfidencePercentage.toStringAsFixed(0)}% confidence)',
                          style: const TextStyle(
                            fontSize: 11,
                            color: CIColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        );

                        if (isMobile) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              titleRow,
                              const SizedBox(height: 4),
                              Padding(
                                padding: const EdgeInsets.only(left: 26),
                                child: coverageText,
                              ),
                            ],
                          );
                        }

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: titleRow),
                            const SizedBox(width: 12),
                            coverageText,
                          ],
                        );
                      },
                    ),
                  ),
                ),

                if (_showFactors) ...[
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: Color(0xFFE5E7EB)),
                  const SizedBox(height: 14),
                  // 4 Pillars Breakdown
                  ...scoreData.factors.map((factor) => _buildFactorRow(factor)),
                  const SizedBox(height: 16),
                  // Historical Trend Mini Bar Chart
                  _buildHistoricalTrend(scoreData.historicalTrend),
                  const SizedBox(height: 12),
                  // Methodology Note
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 15,
                          color: CIColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Methodology Note: The score uses a multi-factor formula evaluating baseline intensity, rate of reduction, clean travel ratio, and tracking consistency. Users with complete tracking are rewarded with higher confidence, ensuring diligent loggers are never penalized.',
                            style: TextStyle(
                              fontSize: 11,
                              color: CIColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadialGauge(SustainabilityScoreModel scoreData) {
    return Container(
      width: 145,
      height: 145,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: scoreData.gradeColor.withValues(alpha: 0.06),
        border: Border.all(
          color: scoreData.gradeColor.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 125,
            height: 125,
            child: CircularProgressIndicator(
              value: scoreData.score / 100.0,
              strokeWidth: 9,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: AlwaysStoppedAnimation<Color>(scoreData.gradeColor),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${scoreData.score}',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: scoreData.gradeColor,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scoreData.gradeColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Grade ${scoreData.grade}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'out of 100',
                style: TextStyle(
                  fontSize: 9.5,
                  color: CIColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPill({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFactorRow(ScoreFactorModel factor) {
    final progress = (factor.achievedScore / factor.maxScore).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  factor.factorName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: CIColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: factor.ratingColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${factor.rating} (${factor.achievedScore.toStringAsFixed(1)} / ${factor.maxScore.toStringAsFixed(0)} pts)',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: factor.ratingColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: AlwaysStoppedAnimation<Color>(factor.ratingColor),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            factor.description,
            style: const TextStyle(fontSize: 11, color: CIColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoricalTrend(List<ScoreTrendPointModel> trend) {
    if (trend.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Historical Score Trend Across Reporting Periods (AC-09-02)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: CIColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: trend.map((pt) {
              final barHeight = (pt.score / 100.0 * 42).clamp(10.0, 42.0);
              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${pt.score}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: CIColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    width: 28,
                    height: barHeight,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [CIColors.forest600, CIColors.forest400],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pt.period,
                    style: const TextStyle(
                      fontSize: 10,
                      color: CIColors.textSecondary,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeleton() {
    return Container(
      width: double.infinity,
      height: 180,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}
