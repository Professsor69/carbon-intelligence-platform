import 'package:flutter/material.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../models/personal_initiative_model.dart';

/// Modal Dialog displaying Attribution Report (US-10-P: AC-10-02, AC-10-03, AC-10-06)
class InitiativeAttributionDialog extends StatelessWidget {
  final InitiativeAttributionReportModel report;

  const InitiativeAttributionDialog({super.key, required this.report});

  static void show(
    BuildContext context,
    InitiativeAttributionReportModel report,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => InitiativeAttributionDialog(report: report),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
      ),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 780),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ──────────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.analytics_outlined,
                      color: Color(0xFF059669),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.title,
                          style: CITypography.h3.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                report.category.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF4B5563),
                                ),
                              ),
                            ),
                            Text(
                              'Started: ${report.startDate} (${report.daysSinceStart} days ago)',
                              style: const TextStyle(
                                fontSize: 12,
                                color: CIColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),

              const SizedBox(height: 18),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              const SizedBox(height: 16),

              // ── Scrollable Body ─────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Data sufficiency banner (AC-10-06)
                      if (!report.hasSufficientData)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.hourglass_empty_rounded,
                                color: Color(0xFFD97706),
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  report.dataSufficiencyMessage,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                color: Color(0xFF059669),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  report.dataSufficiencyMessage,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF065F46),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 18),

                      // Metrics Grid (FR-10-07)
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 520;
                          final tile1 = _buildMetricTile(
                            label: 'Baseline Emissions',
                            sublabel: report.baselinePeriodLabel,
                            value:
                                '${report.baselineDailyEmissionsKg.toStringAsFixed(1)} kg',
                            unit: 'CO₂e / day',
                            color: const Color(0xFF4B5563),
                          );
                          final tile2 = _buildMetricTile(
                            label: 'Post-Initiative',
                            sublabel: report.postPeriodLabel,
                            value:
                                '${report.postDailyEmissionsKg.toStringAsFixed(1)} kg',
                            unit: 'CO₂e / day',
                            color: const Color(0xFF0F291E),
                          );
                          final tile3 = _buildMetricTile(
                            label: 'Estimated Reduction',
                            sublabel: report.hasSufficientData
                                ? 'Target: ${report.targetReductionPercentage.toStringAsFixed(0)}%'
                                : 'Pending logs',
                            value: report.hasSufficientData
                                ? '−${report.estimatedDailyReductionKg.toStringAsFixed(1)} kg'
                                : 'N/A',
                            unit: report.hasSufficientData
                                ? '(${report.actualPercentageReduction.toStringAsFixed(1)}%)'
                                : '',
                            color: report.hasSufficientData
                                ? const Color(0xFF059669)
                                : const Color(0xFF9CA3AF),
                          );

                          if (isNarrow) {
                            return Column(
                              children: [
                                tile1,
                                const SizedBox(height: 10),
                                tile2,
                                const SizedBox(height: 10),
                                tile3,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: tile1),
                              const SizedBox(width: 12),
                              Expanded(child: tile2),
                              const SizedBox(width: 12),
                              Expanded(child: tile3),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Before-and-After Trend Chart (AC-10-03, FR-10-05)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Before vs After Implementation Trend Chart',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                                Row(
                                  children: [
                                    _buildLegendChip(
                                      const Color(0xFF9CA3AF),
                                      'Pre-Initiative',
                                    ),
                                    const SizedBox(width: 8),
                                    _buildLegendChip(
                                      const Color(0xFF059669),
                                      'Post-Initiative',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 150,
                              child: _buildTrendChart(report.trendSeries),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Methodology & Non-Causality Disclaimer (FR-10-09)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 15,
                                  color: CIColors.textSecondary,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Calculation Methodology & Attribution Confidence',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              report.methodologyStatement,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Text(
                                  'Attribution Statistical Confidence: ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF4B5563),
                                  ),
                                ),
                                Text(
                                  '${report.attributionConfidencePercentage.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF059669),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              // Footer close button
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F291E),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Close Report',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String sublabel,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sublabel,
            style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          if (unit.isNotEmpty)
            Text(
              unit,
              style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
            ),
        ],
      ),
    );
  }

  Widget _buildLegendChip(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF6B7280)),
        ),
      ],
    );
  }

  Widget _buildTrendChart(List<TrendPointModel> points) {
    if (points.isEmpty) {
      return const Center(child: Text('No trend data available.'));
    }

    final maxVal = points.fold<double>(
      1.0,
      (prev, p) => p.emissionsKg > prev ? p.emissionsKg : prev,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = (constraints.maxWidth / points.length - 3).clamp(
          3.0,
          16.0,
        );

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: points.map((p) {
            final h = (p.emissionsKg / maxVal * (constraints.maxHeight - 24))
                .clamp(6.0, constraints.maxHeight - 24);
            return Tooltip(
              message:
                  '${p.date}: ${p.emissionsKg.toStringAsFixed(1)} kg (${p.isPostImplementation ? 'Post' : 'Pre'})',
              child: Container(
                width: barWidth,
                height: h,
                decoration: BoxDecoration(
                  color: p.isPostImplementation
                      ? const Color(0xFF10B981)
                      : const Color(0xFF9CA3AF),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(2),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
