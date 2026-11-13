import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/ci_card.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../models/software_footprint_model.dart';
import '../../providers/software_footprint_controller.dart';

class SoftwareFootprintTabView extends ConsumerStatefulWidget {
  const SoftwareFootprintTabView({super.key});

  @override
  ConsumerState<SoftwareFootprintTabView> createState() =>
      _SoftwareFootprintTabViewState();
}

class _SoftwareFootprintTabViewState
    extends ConsumerState<SoftwareFootprintTabView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final authState = ref.read(authControllerProvider);
    final user = authState.user;
    final primaryMembership = user?.memberships.isNotEmpty ?? false
        ? user!.memberships.first
        : null;
    final orgId = primaryMembership?.organizationId ?? '';
    if (orgId.isNotEmpty) {
      ref.read(softwareFootprintProvider.notifier).loadData(orgId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(softwareFootprintProvider);
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final primaryMembership = user?.memberships.isNotEmpty ?? false
        ? user!.memberships.first
        : null;
    final orgId = primaryMembership?.organizationId ?? '';
    final isDesktop = context.isDesktop;

    return RefreshIndicator(
      onRefresh: () async {
        if (orgId.isNotEmpty) {
          await ref.read(softwareFootprintProvider.notifier).loadData(orgId);
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(isDesktop ? 24 : 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header & Actions
                _buildHeader(context, isDesktop, state, orgId),
                const SizedBox(height: 16),

                // Messages
                if (state.errorMessage != null) ...[
                  _buildMessageBanner(
                    message: state.errorMessage!,
                    isError: true,
                    onClose: () => ref
                        .read(softwareFootprintProvider.notifier)
                        .clearMessages(),
                  ),
                  const SizedBox(height: 14),
                ],
                if (state.successMessage != null) ...[
                  _buildMessageBanner(
                    message: state.successMessage!,
                    isError: false,
                    onClose: () => ref
                        .read(softwareFootprintProvider.notifier)
                        .clearMessages(),
                  ),
                  const SizedBox(height: 14),
                ],

                // Before and After Comparison Card
                if (state.latestComparison != null) ...[
                  _buildComparisonCard(context, state.latestComparison!),
                  const SizedBox(height: 16),
                ],

                // Methodology & Estimates Disclaimer Box
                _buildMethodologyBanner(),
                const SizedBox(height: 20),

                // KPI Metrics Row
                if (state.isLoading && state.summary == null)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(
                        color: CIColors.forest800,
                      ),
                    ),
                  )
                else ...[
                  _buildKpiMetrics(isDesktop, state.summary),
                  const SizedBox(height: 20),

                  // Historical Emissions Chart
                  _buildHistoricalEmissionsSection(isDesktop, state.history),
                  const SizedBox(height: 20),

                  // Software Resources List / Table
                  _buildResourcesSection(
                    context,
                    isDesktop,
                    state.resources,
                    orgId,
                    state.isSaving,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Header & Action Buttons ─────────────────────────────────────────────────
  Widget _buildHeader(
    BuildContext context,
    bool isDesktop,
    SoftwareFootprintState state,
    String orgId,
  ) {
    final syncTimeStr = state.summary?.lastSyncTimestamp != null
        ? '${state.summary!.lastSyncTimestamp!.hour.toString().padLeft(2, '0')}:${state.summary!.lastSyncTimestamp!.minute.toString().padLeft(2, '0')} UTC'
        : 'Daily active';

    final titleSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              'Software Infrastructure Footprint',
              style: isDesktop ? CITypography.h1 : CITypography.h2,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF86EFAC)),
              ),
              child: const Text(
                'US-04 ACTIVE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: CIColors.forest800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 14,
              color: Color(0xFF6B7280),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'Daily Background Recalculation Scheduled • Last Sync: $syncTimeStr',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    final actionButtons = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: state.isRecalculating
              ? null
              : () {
                  if (orgId.isNotEmpty) {
                    ref
                        .read(softwareFootprintProvider.notifier)
                        .recalculateAll(orgId);
                  }
                },
          icon: state.isRecalculating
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
            state.isRecalculating ? 'Recalculating...' : 'Recalculate All',
            style: const TextStyle(fontSize: 12.5),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: CIColors.forest800,
            side: const BorderSide(color: Color(0xFFD1D5DB)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
        ElevatedButton.icon(
          onPressed: () => _openAddResourceModal(context, orgId),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('Add Resource', style: TextStyle(fontSize: 12.5)),
          style: ElevatedButton.styleFrom(
            backgroundColor: CIColors.forest800,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ],
    );

    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [titleSection, const SizedBox(height: 12), actionButtons],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: titleSection),
        const SizedBox(width: 12),
        actionButtons,
      ],
    );
  }

  // ── Methodology Note ────────────────────────────────────────────────────────
  Widget _buildMethodologyBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.info_outline_rounded, color: CIColors.forest800, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Transparent Carbon Methodology: Software carbon emissions are calculated from SPECpower server dynamic curves, memory wattage, cloud provider PUE averages (AWS: 1.15, GCP: 1.10, Azure: 1.18), and authoritative regional grid emission factors. Manually entered measurements are explicitly designated as operational estimates.',
              style: TextStyle(
                fontSize: 11.5,
                color: Color(0xFF166534),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Comparison Banner (Before & After) ──────────────────────────────────────
  Widget _buildComparisonCard(
    BuildContext context,
    MeasurementComparisonModel comp,
  ) {
    final isReduction = comp.deltaAnnualTco2e <= 0;
    final badgeColor = isReduction
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);
    final badgeBg = isReduction
        ? const Color(0xFFDCFCE7)
        : const Color(0xFFFEE2E2);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF86EFAC), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  isReduction
                      ? Icons.trending_down_rounded
                      : Icons.trending_up_rounded,
                  color: badgeColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Before-and-After Recalculation Comparison: "${comp.resourceName}"',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    Text(
                      'Impact of updated CPU utilization, RAM, or storage measurements.',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                tooltip: 'Dismiss comparison',
                onPressed: () => ref
                    .read(softwareFootprintProvider.notifier)
                    .clearComparison(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 10,
            children: [
              _buildDeltaPill(
                label: 'Daily Energy',
                beforeStr: '${comp.beforeDailyKwh.toStringAsFixed(2)} kWh',
                afterStr: '${comp.afterDailyKwh.toStringAsFixed(2)} kWh',
                deltaStr:
                    '${comp.deltaDailyKwh >= 0 ? "+" : ""}${comp.deltaDailyKwh.toStringAsFixed(2)} kWh/day',
                isPositiveBetter: false,
                isBetter: comp.deltaDailyKwh <= 0,
              ),
              _buildDeltaPill(
                label: 'Annual Carbon Emissions',
                beforeStr: '${comp.beforeAnnualTco2e.toStringAsFixed(3)} tCO2e',
                afterStr: '${comp.afterAnnualTco2e.toStringAsFixed(3)} tCO2e',
                deltaStr:
                    '${comp.deltaAnnualTco2e >= 0 ? "+" : ""}${comp.deltaAnnualTco2e.toStringAsFixed(3)} tCO2e (${comp.pctChange >= 0 ? "+" : ""}${comp.pctChange.toStringAsFixed(1)}%)',
                isPositiveBetter: false,
                isBetter: isReduction,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeltaPill({
    required String label,
    required String beforeStr,
    required String afterStr,
    required String deltaStr,
    required bool isPositiveBetter,
    required bool isBetter,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 2),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Text(
                beforeStr,
                style: const TextStyle(
                  fontSize: 12,
                  decoration: TextDecoration.lineThrough,
                  color: Color(0xFF9CA3AF),
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: Color(0xFF6B7280),
              ),
              Text(
                afterStr,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isBetter
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  deltaStr,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isBetter
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── KPI Metrics Cards ───────────────────────────────────────────────────────
  Widget _buildKpiMetrics(
    bool isDesktop,
    SoftwareFootprintSummaryModel? summary,
  ) {
    final totalTco2e = summary?.totalAnnualTco2e ?? 0.0;
    final totalDailyKwh = summary?.totalDailyKwh ?? 0.0;
    final computeTco2e = summary?.computeEmissionsTco2e ?? 0.0;
    final computePct = summary?.computeSharePct ?? 0.0;
    final memTco2e = summary?.memoryEmissionsTco2e ?? 0.0;
    final memPct = summary?.memorySharePct ?? 0.0;
    final storageTco2e = summary?.storageEmissionsTco2e ?? 0.0;
    final storagePct = summary?.storageSharePct ?? 0.0;
    final count = summary?.activeResourcesCount ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = isDesktop
            ? (constraints.maxWidth - (16 * 3)) / 4
            : (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 16,
          runSpacing: 14,
          children: [
            SizedBox(
              width: cardWidth,
              child: _buildMetricCard(
                title: 'Total Software Carbon',
                value: '${totalTco2e.toStringAsFixed(2)} tCO2e',
                subtitle: 'Annualized estimate',
                icon: Icons.cloud_done_rounded,
                iconColor: CIColors.forest800,
                bgColor: const Color(0xFFF0FDF4),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildMetricCard(
                title: 'Daily Energy Consumption',
                value: '${totalDailyKwh.toStringAsFixed(1)} kWh/d',
                subtitle: 'SPECpower + PUE curve',
                icon: Icons.electric_bolt_rounded,
                iconColor: const Color(0xFFD97706),
                bgColor: const Color(0xFFFEF3C7),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildMetricCard(
                title: 'Compute Breakdown',
                value: '${computePct.toStringAsFixed(0)}%',
                subtitle: '${computeTco2e.toStringAsFixed(2)} tCO2e (vCPU)',
                icon: Icons.memory_rounded,
                iconColor: const Color(0xFF2563EB),
                bgColor: const Color(0xFFEFF6FF),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildMetricCard(
                title: 'Memory & Storage',
                value: '${(memPct + storagePct).toStringAsFixed(0)}%',
                subtitle:
                    'RAM: ${memPct.toStringAsFixed(0)}% • Disk: ${storagePct.toStringAsFixed(0)}%',
                icon: Icons.storage_rounded,
                iconColor: const Color(0xFF7C3AED),
                bgColor: const Color(0xFFF5F3FF),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return CICard(
      padding: const EdgeInsets.all(16),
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
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }

  // ── Historical Emissions Chart ──────────────────────────────────────────────
  Widget _buildHistoricalEmissionsSection(
    bool isDesktop,
    List<HistoricalDataPointModel> history,
  ) {
    return CICard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 650;
              final titleSection = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Software Carbon Emissions Trajectory',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Monthly annualized trend showing Compute, Memory and Storage components (tCO2e)',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
                  ),
                ],
              );

              final legendSection = Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _buildLegendIndicator('Compute', const Color(0xFF2563EB)),
                  _buildLegendIndicator('Memory', const Color(0xFF7C3AED)),
                  _buildLegendIndicator('Storage', const Color(0xFF10B981)),
                ],
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleSection,
                    const SizedBox(height: 10),
                    legendSection,
                  ],
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: titleSection),
                  const SizedBox(width: 16),
                  legendSection,
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          if (history.isEmpty)
            Container(
              height: 160,
              alignment: Alignment.center,
              child: const Text(
                'Add software resources to generate historical emissions trajectory.',
                style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
              ),
            )
          else
            _buildCustomHistoryBarChart(history),
        ],
      ),
    );
  }

  Widget _buildLegendIndicator(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF4B5563)),
        ),
      ],
    );
  }

  Widget _buildCustomHistoryBarChart(List<HistoricalDataPointModel> points) {
    double maxVal = 0.0;
    for (final p in points) {
      if (p.totalTco2e > maxVal) maxVal = p.totalTco2e;
    }
    if (maxVal == 0) maxVal = 1.0;

    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points.map((pt) {
          final barHeightFraction = (pt.totalTco2e / maxVal).clamp(0.05, 1.0);
          final computeFrac = pt.totalTco2e > 0
              ? (pt.computeTco2e / pt.totalTco2e)
              : 0.6;
          final memFrac = pt.totalTco2e > 0
              ? (pt.memoryTco2e / pt.totalTco2e)
              : 0.25;
          final storageFrac = pt.totalTco2e > 0
              ? (pt.storageTco2e / pt.totalTco2e)
              : 0.15;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${pt.totalTco2e.toStringAsFixed(2)}t',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: barHeightFraction,
                        child: Container(
                          width: 32,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              // Storage top slice
                              Expanded(
                                flex: (storageFrac * 100).toInt().clamp(1, 100),
                                child: Container(
                                  color: const Color(0xFF10B981),
                                ),
                              ),
                              // Memory middle slice
                              Expanded(
                                flex: (memFrac * 100).toInt().clamp(1, 100),
                                child: Container(
                                  color: const Color(0xFF7C3AED),
                                ),
                              ),
                              // Compute bottom slice
                              Expanded(
                                flex: (computeFrac * 100).toInt().clamp(1, 100),
                                child: Container(
                                  color: const Color(0xFF2563EB),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pt.date,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Resources Section ───────────────────────────────────────────────────────
  Widget _buildResourcesSection(
    BuildContext context,
    bool isDesktop,
    List<SoftwareResourceModel> resources,
    String orgId,
    bool isSaving,
  ) {
    return CICard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Configured Infrastructure Resources',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${resources.length} active resources being monitored and calculated',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () => _openAddResourceModal(context, orgId),
                icon: const Icon(Icons.add, size: 14),
                label: const Text(
                  'Add Resource',
                  style: TextStyle(fontSize: 12),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: CIColors.forest800,
                  side: const BorderSide(color: Color(0xFFD1D5DB)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (resources.isEmpty)
            Container(
              padding: const EdgeInsets.all(36),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.cloud_off_rounded,
                      size: 32,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No Software Resources Configured',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Add your cloud servers, databases or storage buckets to calculate their carbon footprint.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _openAddResourceModal(context, orgId),
                    icon: const Icon(Icons.add, size: 15),
                    label: const Text('Add Infrastructure Resource'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CIColors.forest800,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: resources.length,
              separatorBuilder: (context, index) =>
                  const Divider(color: Color(0xFFE5E7EB), height: 1),
              itemBuilder: (context, index) {
                final res = resources[index];
                return _buildResourceRow(context, isDesktop, res, orgId);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildResourceRow(
    BuildContext context,
    bool isDesktop,
    SoftwareResourceModel res,
    String orgId,
  ) {
    final meas = res.latestMeasurement;
    final dailyKwh = meas?.dailyTotalKwh ?? 0.0;
    final annualTco2e = meas?.annualEmissionsTco2e ?? 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: isDesktop
          ? Row(
              children: [
                _buildResourceTypeIcon(res.resourceType),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        res.name,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _buildBadge(
                            res.cloudProvider,
                            const Color(0xFF1E293B),
                          ),
                          const SizedBox(width: 6),
                          _buildBadge(res.region, const Color(0xFF475569)),
                          const SizedBox(width: 6),
                          _buildBadge(res.resourceType, CIColors.forest800),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${res.cpuCores} vCPUs • ${res.memoryGb.toStringAsFixed(0)}GB RAM • ${res.storageGb.toStringAsFixed(0)}GB ${res.storageType}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'CPU: ${res.cpuUtilizationPct.toStringAsFixed(0)}% • RAM: ${res.memoryUtilizationPct.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${annualTco2e.toStringAsFixed(3)} tCO2e/yr',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${dailyKwh.toStringAsFixed(2)} kWh/day',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.edit_note_rounded,
                        color: CIColors.forest800,
                        size: 20,
                      ),
                      tooltip: 'Update Measurements',
                      onPressed: () =>
                          _openUpdateResourceModal(context, orgId, res),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFDC2626),
                        size: 18,
                      ),
                      tooltip: 'Delete Resource',
                      onPressed: () => _confirmDelete(context, orgId, res),
                    ),
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildResourceTypeIcon(res.resourceType),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        res.name,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.edit_note_rounded,
                        color: CIColors.forest800,
                        size: 18,
                      ),
                      tooltip: 'Update Measurements',
                      onPressed: () =>
                          _openUpdateResourceModal(context, orgId, res),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFDC2626),
                        size: 18,
                      ),
                      tooltip: 'Delete',
                      onPressed: () => _confirmDelete(context, orgId, res),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _buildBadge(res.cloudProvider, const Color(0xFF1E293B)),
                    _buildBadge(res.region, const Color(0xFF475569)),
                    _buildBadge(res.resourceType, CIColors.forest800),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'CPU: ${res.cpuUtilizationPct.toStringAsFixed(0)}% • RAM: ${res.memoryUtilizationPct.toStringAsFixed(0)}% • ${res.storageGb.toStringAsFixed(0)}GB',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${annualTco2e.toStringAsFixed(3)} tCO2e/yr',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildResourceTypeIcon(String type) {
    IconData icon;
    Color color;
    Color bg;

    switch (type.toUpperCase()) {
      case 'DATABASE':
        icon = Icons.dns_rounded;
        color = const Color(0xFF7C3AED);
        bg = const Color(0xFFF5F3FF);
        break;
      case 'STORAGE':
        icon = Icons.folder_zip_rounded;
        color = const Color(0xFF059669);
        bg = const Color(0xFFECFDF5);
        break;
      case 'SERVER':
      default:
        icon = Icons.computer_rounded;
        color = const Color(0xFF2563EB);
        bg = const Color(0xFFEFF6FF);
        break;
    }

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildMessageBanner({
    required String message,
    required bool isError,
    required VoidCallback onClose,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isError ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isError ? const Color(0xFFFECACA) : const Color(0xFFBBF7D0),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: isError ? CIColors.error : CIColors.success,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: isError
                    ? const Color(0xFF991B1B)
                    : const Color(0xFF166534),
                fontSize: 12.5,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }

  // ── Add Resource Modal ──────────────────────────────────────────────────────
  void _openAddResourceModal(BuildContext context, String orgId) {
    showDialog(
      context: context,
      builder: (dialogCtx) => _AddResourceDialog(
        orgId: orgId,
        onSubmit: (payload) async {
          final success = await ref
              .read(softwareFootprintProvider.notifier)
              .addResource(orgId, payload);
          if (success && dialogCtx.mounted) {
            Navigator.of(dialogCtx).pop();
          }
        },
      ),
    );
  }

  // ── Update Resource Modal ───────────────────────────────────────────────────
  void _openUpdateResourceModal(
    BuildContext context,
    String orgId,
    SoftwareResourceModel resource,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => _UpdateResourceDialog(
        resource: resource,
        onSubmit: (payload) async {
          final success = await ref
              .read(softwareFootprintProvider.notifier)
              .updateResource(orgId, resource.id, payload);
          if (success && dialogCtx.mounted) {
            Navigator.of(dialogCtx).pop();
          }
        },
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    String orgId,
    SoftwareResourceModel resource,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Software Resource?'),
        content: Text(
          'Are you sure you want to remove "${resource.name}" from active carbon tracking? Historical audit records will be preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(softwareFootprintProvider.notifier)
                  .deleteResource(orgId, resource.id);
              Navigator.of(dialogCtx).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: CIColors.error),
            child: const Text(
              'Delete Resource',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add Resource Modal Dialog with Live Preview
// ─────────────────────────────────────────────────────────────────────────────
class _AddResourceDialog extends StatefulWidget {
  final String orgId;
  final Future<void> Function(Map<String, dynamic> payload) onSubmit;

  const _AddResourceDialog({required this.orgId, required this.onSubmit});

  @override
  State<_AddResourceDialog> createState() => _AddResourceDialogState();
}

class _AddResourceDialogState extends State<_AddResourceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  String _resourceType = 'SERVER';
  String _cloudProvider = 'AWS';
  String _region = 'us-east-1';
  int _cpuCores = 4;
  double _cpuUtil = 40.0;
  double _memoryGb = 16.0;
  double _memoryUtil = 50.0;
  double _storageGb = 250.0;
  String _storageType = 'SSD';
  bool _isSubmitting = false;

  final List<String> _commonRegions = [
    'us-east-1',
    'us-east-2',
    'us-west-2',
    'eu-west-1',
    'eu-central-1',
    'ap-south-1',
    'ap-southeast-1',
  ];

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final maxDialogHeight = screenSize.height - viewInsets.bottom - 48;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: screenSize.width < 600 ? 12 : 24,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenSize.width < 612 ? screenSize.width - 32 : 580,
          maxHeight: maxDialogHeight.clamp(0.0, 720.0).toDouble(),
        ),
        child: Padding(
          padding: EdgeInsets.all(screenSize.width < 600 ? 16 : 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Add Infrastructure Resource',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Register a cloud or on-premise infrastructure resource to calculate estimated energy consumption and carbon emissions.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
                const Divider(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Resource Name
                        const Text(
                          'Resource Name',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Production Web Application Cluster',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Name is required'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        // Resource Type & Cloud Provider
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = screenSize.width < 600;
                            final fieldWidth = isNarrow
                                ? constraints.maxWidth
                                : (constraints.maxWidth - 12) / 2;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                SizedBox(
                                  width: fieldWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Resource Type',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      DropdownButtonFormField<String>(
                                        value: _resourceType,
                                        decoration: const InputDecoration(
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                        ),
                                        items: const [
                                          DropdownMenuItem(
                                            value: 'SERVER',
                                            child: Text('Server / VM'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'DATABASE',
                                            child: Text('Database'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'STORAGE',
                                            child: Text('Storage'),
                                          ),
                                        ],
                                        onChanged: (v) => setState(
                                          () => _resourceType = v ?? 'SERVER',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Cloud Provider',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      DropdownButtonFormField<String>(
                                        value: _cloudProvider,
                                        decoration: const InputDecoration(
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                        ),
                                        items: const [
                                          DropdownMenuItem(
                                            value: 'AWS',
                                            child: Text('AWS (PUE 1.15)'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'GCP',
                                            child: Text(
                                              'Google Cloud (PUE 1.10)',
                                            ),
                                          ),
                                          DropdownMenuItem(
                                            value: 'AZURE',
                                            child: Text('Azure (PUE 1.18)'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'ON_PREMISE',
                                            child: Text(
                                              'On-Premise (PUE 1.55)',
                                            ),
                                          ),
                                        ],
                                        onChanged: (v) => setState(
                                          () => _cloudProvider = v ?? 'AWS',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        // Region
                        const Text(
                          'Region',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: _region,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          items: _commonRegions
                              .map(
                                (r) =>
                                    DropdownMenuItem(value: r, child: Text(r)),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _region = v ?? 'us-east-1'),
                        ),
                        const SizedBox(height: 16),

                        // Hardware specifications: Cores & Memory GB
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = screenSize.width < 600;
                            final fieldWidth = isNarrow
                                ? constraints.maxWidth
                                : (constraints.maxWidth - 12) / 2;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                SizedBox(
                                  width: fieldWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'vCPU Cores: $_cpuCores',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Slider(
                                        value: _cpuCores.toDouble(),
                                        min: 1,
                                        max: 64,
                                        divisions: 63,
                                        activeColor: CIColors.forest800,
                                        onChanged: (v) => setState(
                                          () => _cpuCores = v.toInt(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Memory (RAM): ${_memoryGb.toStringAsFixed(0)} GB',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Slider(
                                        value: _memoryGb,
                                        min: 2,
                                        max: 256,
                                        divisions: 127,
                                        activeColor: CIColors.forest800,
                                        onChanged: (v) =>
                                            setState(() => _memoryGb = v),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 10),

                        // Operational Measurements: CPU & Memory Utilization
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = screenSize.width < 600;
                            final fieldWidth = isNarrow
                                ? constraints.maxWidth
                                : (constraints.maxWidth - 12) / 2;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                SizedBox(
                                  width: fieldWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'CPU Utilization: ${_cpuUtil.toStringAsFixed(0)}%',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Slider(
                                        value: _cpuUtil,
                                        min: 0,
                                        max: 100,
                                        divisions: 100,
                                        activeColor: const Color(0xFF2563EB),
                                        onChanged: (v) =>
                                            setState(() => _cpuUtil = v),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Memory Utilization: ${_memoryUtil.toStringAsFixed(0)}%',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Slider(
                                        value: _memoryUtil,
                                        min: 0,
                                        max: 100,
                                        divisions: 100,
                                        activeColor: const Color(0xFF7C3AED),
                                        onChanged: (v) =>
                                            setState(() => _memoryUtil = v),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 10),

                        // Storage Usage
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = screenSize.width < 600;
                            final fieldWidth = isNarrow
                                ? constraints.maxWidth
                                : (constraints.maxWidth - 12) / 2;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                SizedBox(
                                  width: fieldWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Storage Usage: ${_storageGb.toStringAsFixed(0)} GB',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Slider(
                                        value: _storageGb,
                                        min: 10,
                                        max: 5000,
                                        divisions: 100,
                                        activeColor: const Color(0xFF059669),
                                        onChanged: (v) =>
                                            setState(() => _storageGb = v),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Media Type',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      DropdownButtonFormField<String>(
                                        value: _storageType,
                                        decoration: const InputDecoration(
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 8,
                                          ),
                                        ),
                                        items: const [
                                          DropdownMenuItem(
                                            value: 'SSD',
                                            child: Text('SSD'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'HDD',
                                            child: Text('HDD'),
                                          ),
                                        ],
                                        onChanged: (v) => setState(
                                          () => _storageType = v ?? 'SSD',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () async {
                              if (_formKey.currentState?.validate() ?? false) {
                                setState(() => _isSubmitting = true);
                                await widget.onSubmit({
                                  'name': _nameController.text.trim(),
                                  'resource_type': _resourceType,
                                  'cloud_provider': _cloudProvider,
                                  'region': _region,
                                  'cpu_cores': _cpuCores,
                                  'cpu_utilization_pct': _cpuUtil,
                                  'memory_gb': _memoryGb,
                                  'memory_utilization_pct': _memoryUtil,
                                  'storage_gb': _storageGb,
                                  'storage_type': _storageType,
                                });
                                if (mounted)
                                  setState(() => _isSubmitting = false);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CIColors.forest800,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save Resource & Calculate'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Update Resource Measurements Modal Dialog with Before & After Preview
// ─────────────────────────────────────────────────────────────────────────────
class _UpdateResourceDialog extends StatefulWidget {
  final SoftwareResourceModel resource;
  final Future<void> Function(Map<String, dynamic> payload) onSubmit;

  const _UpdateResourceDialog({required this.resource, required this.onSubmit});

  @override
  State<_UpdateResourceDialog> createState() => _UpdateResourceDialogState();
}

class _UpdateResourceDialogState extends State<_UpdateResourceDialog> {
  late double _cpuUtil;
  late double _memUtil;
  late double _storageGb;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _cpuUtil = widget.resource.cpuUtilizationPct;
    _memUtil = widget.resource.memoryUtilizationPct;
    _storageGb = widget.resource.storageGb;
  }

  @override
  Widget build(BuildContext context) {
    final oldCpu = widget.resource.cpuUtilizationPct;
    final oldMem = widget.resource.memoryUtilizationPct;
    final oldDisk = widget.resource.storageGb;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Update Measurements: ${widget.resource.name}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Update measured utilization rates to recalculate software carbon emissions and compare before-and-after results.',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
              ),
              const Divider(height: 20),

              // CPU Utilization Slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'CPU Utilization',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${oldCpu.toStringAsFixed(0)}%  ➔  ${_cpuUtil.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
              Slider(
                value: _cpuUtil,
                min: 0,
                max: 100,
                divisions: 100,
                activeColor: const Color(0xFF2563EB),
                onChanged: (v) => setState(() => _cpuUtil = v),
              ),
              const SizedBox(height: 10),

              // Memory Utilization Slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Memory Utilization',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${oldMem.toStringAsFixed(0)}%  ➔  ${_memUtil.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                ],
              ),
              Slider(
                value: _memUtil,
                min: 0,
                max: 100,
                divisions: 100,
                activeColor: const Color(0xFF7C3AED),
                onChanged: (v) => setState(() => _memUtil = v),
              ),
              const SizedBox(height: 10),

              // Storage Usage Slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Storage Usage',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${oldDisk.toStringAsFixed(0)} GB  ➔  ${_storageGb.toStringAsFixed(0)} GB',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF059669),
                    ),
                  ),
                ],
              ),
              Slider(
                value: _storageGb,
                min: 10,
                max: 5000,
                divisions: 100,
                activeColor: const Color(0xFF059669),
                onChanged: (v) => setState(() => _storageGb = v),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            setState(() => _isSubmitting = true);
                            await widget.onSubmit({
                              'cpu_utilization_pct': _cpuUtil,
                              'memory_utilization_pct': _memUtil,
                              'storage_gb': _storageGb,
                            });
                            if (mounted) setState(() => _isSubmitting = false);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CIColors.forest800,
                      foregroundColor: Colors.white,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Recalculate & Compare'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
