import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../models/intelligence_models.dart';
import '../../providers/enterprise_intelligence_controller.dart';

class CarbonIntelligenceTabView extends ConsumerStatefulWidget {
  const CarbonIntelligenceTabView({super.key});

  @override
  ConsumerState<CarbonIntelligenceTabView> createState() =>
      _CarbonIntelligenceTabViewState();
}

class _CarbonIntelligenceTabViewState
    extends ConsumerState<CarbonIntelligenceTabView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final user = ref.read(authControllerProvider).user;
    final orgId = user?.memberships.isNotEmpty ?? false
        ? user!.memberships.first.organizationId
        : null;
    if (orgId != null) {
      ref.read(enterpriseIntelligenceProvider.notifier).loadAll(orgId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(enterpriseIntelligenceProvider);
    final user = ref.watch(authControllerProvider).user;
    final orgId = user?.memberships.isNotEmpty ?? false
        ? user!.memberships.first.organizationId
        : null;

    if (orgId == null) {
      return const Center(
        child: Text('No active enterprise organization membership found.'),
      );
    }

    if (state.isLoading && state.summary == null) {
      return const Center(
        child: CircularProgressIndicator(color: CIColors.forest800),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopHeader(context, state, orgId),
              const SizedBox(height: 16),
              if (state.errorMessage != null) ...[
                _buildErrorBanner(state.errorMessage!),
                const SizedBox(height: 16),
              ],
              _buildExecutiveKpiRow(state.summary),
              const SizedBox(height: 24),
              _buildHotspotSection(state.hotspots),
              const SizedBox(height: 24),
              _buildTrendSection(context, state, orgId),
              const SizedBox(height: 24),
              _buildForecastSection(context, state, orgId),
              const SizedBox(height: 24),
              _buildAnomalySection(state.anomalies),
              const SizedBox(height: 24),
              _buildRecommendationsSection(state.recommendations),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(
    BuildContext context,
    EnterpriseIntelligenceState state,
    String orgId,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 700;
        final titleSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                const Icon(
                  Icons.insights_rounded,
                  color: CIColors.forest800,
                  size: 24,
                ),
                Text(
                  'Carbon Intelligence & Predictive Analytics',
                  style: CITypography.h2,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: const Text(
                    'PHASE 4 ENGINE',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF166534),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Empirical insights, ML forecasts, explainable anomaly detection, and actionable decarbonization derived from verified GHG Protocol ledgers.',
              style: CITypography.bodyMuted,
            ),
          ],
        );

        final actionButtons = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: state.isRefreshingForecast
                  ? null
                  : () => ref
                        .read(enterpriseIntelligenceProvider.notifier)
                        .refreshForecast(orgId),
              icon: state.isRefreshingForecast
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: CIColors.forest800,
                      ),
                    )
                  : const Icon(Icons.sync_rounded, size: 16),
              label: Text(
                state.isRefreshingForecast
                    ? 'Retraining...'
                    : 'Refresh Forecast',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: CIColors.forest800,
                side: const BorderSide(color: Color(0xFFD1D5DB)),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => ref
                  .read(enterpriseIntelligenceProvider.notifier)
                  .loadAll(orgId),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reload Analytics'),
              style: ElevatedButton.styleFrom(
                backgroundColor: CIColors.forest800,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleSection, const SizedBox(height: 12), actionButtons],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: titleSection),
            const SizedBox(width: 16),
            actionButtons,
          ],
        );
      },
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFDC2626),
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExecutiveKpiRow(IntelligenceSummaryModel? summary) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SizedBox(
            width: 220,
            child: _buildKpiCard(
              title: 'Verified Inventory',
              value: summary != null
                  ? '${summary.totalOfficialEmissionsTco2e.toStringAsFixed(2)} t'
                  : '—',
              subtitle: 'Authoritative Phase 3 Ledger',
              icon: Icons.verified_rounded,
              accentColor: CIColors.forest800,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 220,
            child: _buildKpiCard(
              title: 'Primary Hotspot',
              value: summary?.topHotspotPercentage != null
                  ? '${summary!.topHotspotPercentage!.toStringAsFixed(1)}%'
                  : '—',
              subtitle: summary?.topHotspotCategory ?? 'None identified',
              icon: Icons.local_fire_department_rounded,
              accentColor: const Color(0xFFDC2626),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 220,
            child: _buildKpiCard(
              title: 'Forecast Outlook',
              value: summary?.forecastNextPredictedTco2e != null
                  ? '${summary!.forecastNextPredictedTco2e!.toStringAsFixed(2)} t'
                  : '—',
              subtitle: summary?.forecastNextPeriod != null
                  ? 'Period: ${summary!.forecastNextPeriod} (${summary.forecastReliability ?? "MODERATE"})'
                  : 'Historical baseline only',
              icon: Icons.trending_up_rounded,
              accentColor: const Color(0xFF2563EB),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 220,
            child: _buildKpiCard(
              title: 'Active Anomalies',
              value: summary != null ? '${summary.activeAnomaliesCount}' : '0',
              subtitle: summary != null && summary.criticalAnomaliesCount > 0
                  ? '${summary.criticalAnomaliesCount} CRITICAL deviations'
                  : 'Within standard thresholds',
              icon: Icons.warning_amber_rounded,
              accentColor: (summary?.criticalAnomaliesCount ?? 0) > 0
                  ? const Color(0xFFD97706)
                  : const Color(0xFF16A34A),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 220,
            child: _buildKpiCard(
              title: 'Abatement Potential',
              value: summary != null
                  ? '${summary.totalReductionPotentialTco2e.toStringAsFixed(2)} t'
                  : '0.0 t',
              subtitle: summary != null
                  ? '${summary.recommendationsCount} actionable rules'
                  : 'No interventions',
              icon: Icons.eco_rounded,
              accentColor: const Color(0xFF059669),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, size: 18, color: accentColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Color(0xFF4B5563)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ── Hotspot Analysis Section ──────────────────────────────────────────
  Widget _buildHotspotSection(HotspotsResponseModel? hotspots) {
    if (hotspots == null || !hotspots.hasSufficientData) {
      return CICard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFDC2626),
                  size: 20,
                ),
                Text('Emissions Hotspot Detection', style: CITypography.h3),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFFD97706),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hotspots?.dataNote ??
                          'Insufficient verified official emissions ledger entries for hotspot analysis.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFDC2626),
                    size: 20,
                  ),
                  Text(
                    'Emissions Hotspot Detection & Concentration',
                    style: CITypography.h3,
                  ),
                ],
              ),
              if (hotspots.concentration != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: hotspots.concentration!.isConcentrated
                        ? const Color(0xFFFEE2E2)
                        : const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: hotspots.concentration!.isConcentrated
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFF7DD3FC),
                    ),
                  ),
                  child: Text(
                    'Pareto Ratio: Top 20% sources generate ${hotspots.concentration!.top20PercentContribution.toStringAsFixed(1)}% of emissions',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: hotspots.concentration!.isConcentrated
                          ? const Color(0xFF991B1B)
                          : const Color(0xFF0369A1),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          // Hotspot Categories Table
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: constraints.maxWidth < 600
                      ? 680
                      : constraints.maxWidth,
                  child: Table(
                    columnWidths: const {
                      0: FixedColumnWidth(50),
                      1: FlexColumnWidth(2.5),
                      2: FlexColumnWidth(1.5),
                      3: FlexColumnWidth(1.5),
                      4: FlexColumnWidth(2.0),
                    },
                    children: [
                      TableRow(
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3F4F6),
                        ),
                        children: [
                          _tableHeader('#'),
                          _tableHeader('Category'),
                          _tableHeader('Scope'),
                          _tableHeader('Emissions (tCO2e)'),
                          _tableHeader('Contribution'),
                        ],
                      ),
                      ...hotspots.scopeHotspots.take(6).map((h) {
                        return TableRow(
                          children: [
                            _tableCell('${h.rank}', isBold: true),
                            _tableCell(h.category),
                            _tableCell(h.scope),
                            _tableCell(
                              '${h.emissionsTco2e.toStringAsFixed(2)} t',
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 8,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value: (h.percentageContribution / 100.0)
                                          .clamp(0.0, 1.0),
                                      backgroundColor: const Color(0xFFE5E7EB),
                                      color: CIColors.forest800,
                                      minHeight: 6,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${h.percentageContribution.toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),
          if (hotspots.periodVariance != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  const Icon(
                    Icons.compare_arrows_rounded,
                    color: CIColors.forest800,
                    size: 18,
                  ),
                  Text(
                    'Period-over-Period Variance: ${hotspots.periodVariance!.currentPeriod} vs ${hotspots.periodVariance!.previousPeriod ?? "Prior Period"} — ',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${hotspots.periodVariance!.absoluteChangeTco2e != null && hotspots.periodVariance!.absoluteChangeTco2e! >= 0 ? "+" : ""}${hotspots.periodVariance!.absoluteChangeTco2e?.toStringAsFixed(2) ?? "0"} tCO2e (${hotspots.periodVariance!.percentageChange?.toStringAsFixed(1) ?? "0"}%)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color:
                          (hotspots.periodVariance!.percentageChange ?? 0) > 0
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Historical Trend Analysis Section ───────────────────────────────────
  Widget _buildTrendSection(
    BuildContext context,
    EnterpriseIntelligenceState state,
    String orgId,
  ) {
    final trends = state.trends;

    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_graph_rounded,
                    color: Color(0xFF2563EB),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Historical Emissions Trends & Intensity',
                    style: CITypography.h3,
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _buildFrequencyChip(
                    'Monthly',
                    'monthly',
                    state.trendFrequency,
                    orgId,
                  ),
                  _buildFrequencyChip(
                    'Quarterly',
                    'quarterly',
                    state.trendFrequency,
                    orgId,
                  ),
                  _buildFrequencyChip(
                    'Annual',
                    'annual',
                    state.trendFrequency,
                    orgId,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (trends == null || trends.trends.isEmpty) ...[
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No verified historical ledger trends available yet.',
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
              ),
            ),
          ] else ...[
            // Trend bars
            Container(
              height: 140,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: trends.trends.take(12).map((pt) {
                  final maxEm = trends.trends
                      .map((t) => t.totalTco2e)
                      .reduce((a, b) => a > b ? a : b);
                  final barHeight = maxEm > 0
                      ? (pt.totalTco2e / maxEm) * 90
                      : 10.0;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${pt.totalTco2e.toStringAsFixed(1)}t',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 36,
                        height: barHeight.clamp(12.0, 90.0),
                        decoration: BoxDecoration(
                          color: CIColors.forest800,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pt.period,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            // Intensity Metrics
            if (trends.intensityMetrics.isNotEmpty) ...[
              const Text(
                'Emissions Intensity (Verified Denominators)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: trends.intensityMetrics.map((m) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.metricName,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${m.intensityValue.toStringAsFixed(4)} ${m.intensityUnit}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: CIColors.forest800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Denominator: ${m.denominatorValue} ${m.denominatorUnit}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Color(0xFF6B7280),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No physical denominators (revenue, headcount, floor area) configured. Missing denominators are never fabricated.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildFrequencyChip(
    String label,
    String value,
    String current,
    String orgId,
  ) {
    final isSelected = current == value;
    return InkWell(
      onTap: () => ref
          .read(enterpriseIntelligenceProvider.notifier)
          .setTrendFrequency(orgId, value),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? CIColors.forestBadgeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF86EFAC)
                : const Color(0xFFD1D5DB),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? CIColors.forest800 : const Color(0xFF4B5563),
          ),
        ),
      ),
    );
  }

  // ── ML Forecasting Section ─────────────────────────────────────────────
  Widget _buildForecastSection(
    BuildContext context,
    EnterpriseIntelligenceState state,
    String orgId,
  ) {
    final forecast = state.forecast;

    if (forecast == null || forecast.dataSufficiency == 'INSUFFICIENT') {
      return CICard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.model_training_rounded,
                  color: Color(0xFF7C3AED),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Time-Series Emissions Forecasting',
                  style: CITypography.h3,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFD97706),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Insufficient Historical Data for Predictive Modeling',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF92400E),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          forecast?.sufficiencyReason ??
                              'At least 3 verified historical reporting periods are required for statistical baseline forecasting. Training was avoided to prevent fabricated predictions.',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF78350F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.model_training_rounded,
                    color: Color(0xFF7C3AED),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Predictive Emissions Forecasting (ML)',
                    style: CITypography.h3,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8FF),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Model: ${forecast.modelType} v${forecast.modelVersion}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6B21A8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: forecast.modelReliability == 'HIGH'
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Reliability: ${forecast.modelReliability}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: forecast.modelReliability == 'HIGH'
                            ? const Color(0xFF166534)
                            : const Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Backtesting Evaluation Bar
          if (forecast.evaluationMetrics != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.science_rounded,
                    size: 16,
                    color: Color(0xFF475569),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Historical Holdout Backtesting: MAE = ${forecast.evaluationMetrics!.mae?.toStringAsFixed(2) ?? "—"} tCO2e | MAPE = ${forecast.evaluationMetrics!.mape?.toStringAsFixed(1) ?? "—"}% | Backtest Splits = ${forecast.evaluationMetrics!.backtestPeriods}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          // Forecast Points Table
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.5),
              1: FlexColumnWidth(2.0),
              2: FlexColumnWidth(2.5),
              3: FlexColumnWidth(2.5),
            },
            children: [
              TableRow(
                decoration: const BoxDecoration(color: Color(0xFFF3F4F6)),
                children: [
                  _tableHeader('Forecast Period'),
                  _tableHeader('Predicted tCO2e'),
                  _tableHeader('80% Prediction Interval'),
                  _tableHeader('95% Prediction Interval'),
                ],
              ),
              ...forecast.forecastPoints.map((pt) {
                return TableRow(
                  children: [
                    _tableCell(pt.forecastPeriod, isBold: true),
                    _tableCell(
                      '${pt.predictedTco2e.toStringAsFixed(2)} tCO2e',
                      isBold: true,
                    ),
                    _tableCell(
                      '[${pt.lowerBound80?.toStringAsFixed(2) ?? "0"} - ${pt.upperBound80?.toStringAsFixed(2) ?? "0"}] tCO2e',
                    ),
                    _tableCell(
                      '[${pt.lowerBound95?.toStringAsFixed(2) ?? "0"} - ${pt.upperBound95?.toStringAsFixed(2) ?? "0"}] tCO2e',
                    ),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  // ── Anomaly Detection Section ──────────────────────────────────────────
  Widget _buildAnomalySection(AnomaliesResponseModel? anomalies) {
    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFD97706),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text('Statistical Anomaly Alerts', style: CITypography.h3),
                ],
              ),
              if (anomalies != null && anomalies.totalCount > 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${anomalies.totalCount} Anomalies (${anomalies.criticalCount} Critical)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (anomalies == null || anomalies.anomalies.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'No statistical anomalies detected. All activity consumption and emission records conform within standard normal bounds.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF166534),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            ...anomalies.anomalies.take(5).map((a) {
              final isCrit = a.severity == 'CRITICAL';
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isCrit
                      ? const Color(0xFFFEF2F2)
                      : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isCrit
                        ? const Color(0xFFFECACA)
                        : const Color(0xFFFDE68A),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isCrit
                          ? Icons.crisis_alert_rounded
                          : Icons.warning_rounded,
                      color: isCrit
                          ? const Color(0xFFDC2626)
                          : const Color(0xFFD97706),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${a.scope} • ${a.category ?? "Activity"} (${a.reportingPeriod})',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isCrit
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFFD97706),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${a.severity} • ${a.detectionMethod}',
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            a.explanation,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF374151),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Observed: ${a.observedValue.toStringAsFixed(2)} tCO2e | Baseline: ${a.expectedBaseline.toStringAsFixed(2)} tCO2e | Deviation: ${a.deviationPercentage >= 0 ? "+" : ""}${a.deviationPercentage.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  // ── Reduction Recommendations Section ──────────────────────────────────
  Widget _buildRecommendationsSection(RecommendationsResponseModel? recs) {
    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.eco_rounded,
                    color: Color(0xFF059669),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Decarbonization Interventions & Abatement',
                    style: CITypography.h3,
                  ),
                ],
              ),
              if (recs != null) ...[
                Text(
                  'Total Potential Abatement: ${recs.totalPotentialReductionTco2e.toStringAsFixed(2)} tCO2e (Scenario Estimates)',
                  style: const TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF059669),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (recs == null || recs.recommendations.isEmpty) ...[
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No verified reduction recommendations available yet.',
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
              ),
            ),
          ] else ...[
            ...recs.recommendations.map((r) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            r.title,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '-${r.estimatedReductionTco2e.toStringAsFixed(2)} tCO2e (-${r.reductionPercentage.toStringAsFixed(0)}%)',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF166534),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'SCENARIO ESTIMATE',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1D4ED8),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Priority: ${r.priority}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      r.description,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Action steps
                    const Text(
                      'Actionable Interventions:',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...r.interventions.map(
                      (step) => Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '• ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: CIColors.forest800,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                step,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Calculation Basis: ${r.calculationBasis} • Assumptions: ${r.assumptions}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontStyle: FontStyle.italic,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _tableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _tableCell(String text, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
          color: const Color(0xFF1F2937),
        ),
      ),
    );
  }
}
