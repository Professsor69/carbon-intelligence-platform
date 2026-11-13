import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/ci_card.dart';
import '../../models/hotspot_detection_model.dart';
import '../../providers/hotspot_controller.dart';
import '../widgets/csv_upload_dialog.dart';
import '../widgets/heatmap_grid_widget.dart';
import '../widgets/hotspot_drilldown_dialog.dart';

class HotspotDetectionTabView extends ConsumerStatefulWidget {
  const HotspotDetectionTabView({super.key});

  @override
  ConsumerState<HotspotDetectionTabView> createState() =>
      _HotspotDetectionTabViewState();
}

class _HotspotDetectionTabViewState
    extends ConsumerState<HotspotDetectionTabView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(hotspotDetectionControllerProvider);
    final controller = ref.read(hotspotDetectionControllerProvider.notifier);
    final numFmt = NumberFormat('#,##0.1');
    final isDesktop = context.isDesktop;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 28 : 16,
        vertical: 20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header Card ──────────────────────────────────────────────────
              _buildHeaderCard(context, state, controller),
              const SizedBox(height: 18),

              // ── Quick Status / Messages ──────────────────────────────────────
              if (state.errorMessage != null) ...[
                _buildMessageBanner(
                  state.errorMessage!,
                  isError: true,
                  onDismiss: controller.clearMessages,
                ),
                const SizedBox(height: 14),
              ],
              if (state.successMessage != null) ...[
                _buildMessageBanner(
                  state.successMessage!,
                  isError: false,
                  onDismiss: controller.clearMessages,
                ),
                const SizedBox(height: 14),
              ],

              // ── KPI Summary Cards ────────────────────────────────────────────
              _buildKpiRow(state, numFmt),
              const SizedBox(height: 22),

              // ── Top 3 Hotspot Spotlight Cards (AC-01) ────────────────────────
              _buildTop3HotspotsSection(context, state, numFmt),
              const SizedBox(height: 24),

              // ── Interactive Heatmap (Functional Requirement) ─────────────────
              _buildHeatmapSection(context, state),
              const SizedBox(height: 24),

              // ── Ranked Departments Ledger & Activity Table ───────────────────
              _buildDepartmentRankingsTable(context, state, controller, numFmt),
            ],
          ),
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // 1. HEADER & ACTION TOOLBAR
  // ═════════════════════════════════════════════════════════════════════════════
  Widget _buildHeaderCard(
    BuildContext context,
    HotspotDetectionState state,
    HotspotDetectionController controller,
  ) {
    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFDC2626),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Enterprise Emission Hotspot Detection',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111827),
                            letterSpacing: -0.3,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: const Text(
                            'US-03 ACTIVE',
                            style: TextStyle(
                              color: Color(0xFF047857),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Identifies high-emission enterprise departments and operational activities to focus reduction strategies where impact is highest.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 14),

          // Action Toolbar
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: () => CsvUploadDialog.show(context),
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: const Text('Upload Operational CSV'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: CIColors.forest800,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: state.isLoading
                    ? null
                    : () => controller.loadAnalysis(),
                icon: state.isLoading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: CIColors.forest800,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Re-run Analysis'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: CIColors.forest800,
                  side: const BorderSide(color: Color(0xFFD1D5DB)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: state.isSeeding
                    ? null
                    : () => controller.seedBenchmarkData(),
                icon: const Icon(
                  Icons.dataset_rounded,
                  size: 16,
                  color: Color(0xFF2563EB),
                ),
                label: const Text(
                  'Load 12-Dept Benchmark',
                  style: TextStyle(color: Color(0xFF1D4ED8)),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFBFDBFE)),
                  backgroundColor: const Color(0xFFEFF6FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),
              if (state.analysis != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: Color(0xFF047857),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Analyzed in ${state.analysis!.analysisExecutionTimeMs}ms • Under 5s SLA',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // 2. KPI SUMMARY METRIC CARDS
  // ═════════════════════════════════════════════════════════════════════════════
  Widget _buildKpiRow(HotspotDetectionState state, NumberFormat numFmt) {
    final a = state.analysis;
    final totalEmissions = a?.totalEnterpriseEmissionsTco2e ?? 0.0;
    final deptCount = a?.totalDepartmentsAnalyzed ?? 0;

    double top3Total = 0.0;
    if (a != null && a.top3Hotspots.isNotEmpty) {
      top3Total = a.top3Hotspots.fold(
        0.0,
        (sum, h) => sum + h.totalEmissionsTco2e,
      );
    }
    final top3Share = totalEmissions > 0
        ? (top3Total / totalEmissions * 100.0)
        : 0.0;

    return Builder(
      builder: (context) {
        final isNarrow = MediaQuery.sizeOf(context).width < 800;
        final cards = [
          _buildKpiCard(
            title: 'TOTAL ENTERPRISE EMISSIONS',
            value: '${numFmt.format(totalEmissions)} tCO₂e',
            subtitle: 'Operational footprint across all sites',
            icon: Icons.cloud_outlined,
            iconColor: const Color(0xFF047857),
            iconBg: const Color(0xFFECFDF5),
          ),
          _buildKpiCard(
            title: 'DEPARTMENTS ANALYZED',
            value: '$deptCount Departments',
            subtitle: 'Multi-department operational matrix',
            icon: Icons.apartment_rounded,
            iconColor: const Color(0xFF2563EB),
            iconBg: const Color(0xFFEFF6FF),
          ),
          _buildKpiCard(
            title: 'TOP 3 HOTSPOTS CONCENTRATION',
            value: '${top3Share.toStringAsFixed(1)}%',
            subtitle: '${numFmt.format(top3Total)} tCO₂e in top 3 facilities',
            icon: Icons.local_fire_department_rounded,
            iconColor: const Color(0xFFDC2626),
            iconBg: const Color(0xFFFEF2F2),
          ),
          _buildKpiCard(
            title: 'ANALYSIS LATENCY SLA',
            value: '${a?.analysisExecutionTimeMs ?? 15.0} ms',
            subtitle: 'Real-time performance (< 5s target)',
            icon: Icons.bolt_rounded,
            iconColor: const Color(0xFFD97706),
            iconBg: const Color(0xFFFEFCE8),
          ),
        ];

        if (isNarrow) {
          return Column(
            children: cards
                .map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: c,
                  ),
                )
                .toList(),
          );
        }

        return Row(
          children: cards
              .map(
                (c) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: c,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6B7280),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // 3. TOP 3 HOTSPOTS SPOTLIGHT CARDS (AC-01)
  // ═════════════════════════════════════════════════════════════════════════════
  Widget _buildTop3HotspotsSection(
    BuildContext context,
    HotspotDetectionState state,
    NumberFormat numFmt,
  ) {
    final top3 = state.analysis?.top3Hotspots ?? [];
    if (top3.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFDC2626),
              size: 20,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Top 3 Emission Hotspots — Primary Reduction Priorities (AC-01)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) {
            final isNarrow = MediaQuery.sizeOf(context).width < 900;
            final cards = top3
                .map((h) => _buildHotspotSpotlightCard(context, h, numFmt))
                .toList();

            if (isNarrow) {
              return Column(
                children: cards
                    .map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: c,
                      ),
                    )
                    .toList(),
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: cards
                  .map(
                    (c) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: c,
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHotspotSpotlightCard(
    BuildContext context,
    DepartmentHotspotModel hotspot,
    NumberFormat numFmt,
  ) {
    Color badgeColor;
    Color badgeBg;
    if (hotspot.rank == 1) {
      badgeColor = const Color(0xFFDC2626);
      badgeBg = const Color(0xFFFEF2F2);
    } else if (hotspot.rank == 2) {
      badgeColor = const Color(0xFFEA580C);
      badgeBg = const Color(0xFFFFF7ED);
    } else {
      badgeColor = const Color(0xFF7C3AED);
      badgeBg = const Color(0xFFF5F3FF);
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: badgeColor.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Rank Tag
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  hotspot.hotspotBadge ?? 'Hotspot #${hotspot.rank}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ),
              Text(
                '${hotspot.percentageOfTotal.toStringAsFixed(1)}% of total',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B5563),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Department Name
          Text(
            hotspot.department,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          if (hotspot.facility != null) ...[
            const SizedBox(height: 2),
            Text(
              hotspot.facility!,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
          const SizedBox(height: 12),

          // Emission Total
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                numFmt.format(hotspot.totalEmissionsTco2e),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: badgeColor,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                'tCO₂e',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Top Contributing Activity
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TOP CONTRIBUTING ACTIVITY:',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hotspot.topContributingActivity,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // AC-02 Drill-down button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => HotspotDrillDownDialog.show(context, hotspot),
              icon: const Icon(Icons.arrow_forward_rounded, size: 14),
              label: const Text('View Activity Breakdown (AC-02)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: badgeColor,
                side: BorderSide(color: badgeColor.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // 4. INTERACTIVE HEATMAP MATRIX
  // ═════════════════════════════════════════════════════════════════════════════
  Widget _buildHeatmapSection(
    BuildContext context,
    HotspotDetectionState state,
  ) {
    final depts = state.analysis?.allDepartmentsRanked ?? [];

    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              const heading = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Operational Emissions Heatmap',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Visual heat matrix ranked by emission intensity. Click any tile to inspect contributing activities.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              );
              final responsiveBadge = Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                  border: Border.fromBorderSide(
                    BorderSide(color: Color(0xFFBFDBFE)),
                  ),
                ),
                child: Text(
                  'Desktop & Tablet Responsive',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
              );

              if (constraints.maxWidth < 600) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    const SizedBox(height: 8),
                    responsiveBadge,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(child: heading),
                  const SizedBox(width: 8),
                  responsiveBadge,
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          HeatmapGridWidget(departments: depts),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // 5. DEPARTMENT RANKINGS LEDGER TABLE
  // ═════════════════════════════════════════════════════════════════════════════
  Widget _buildDepartmentRankingsTable(
    BuildContext context,
    HotspotDetectionState state,
    HotspotDetectionController controller,
    NumberFormat numFmt,
  ) {
    final filtered = state.filteredDepartments;

    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Department Rankings & Operational Ledger',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${filtered.length} departments ranked by emission volume.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              // Search & Filter
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 180,
                    height: 36,
                    child: TextField(
                      controller: _searchController,
                      onChanged: controller.setSearchFilter,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: 'Search department...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 16,
                          color: Color(0xFF9CA3AF),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 0,
                          horizontal: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: CIColors.forest800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  DropdownButton<String>(
                    value: state.scopeFilter,
                    underline: const SizedBox(),
                    items: ['All', 'Scope 1', 'Scope 2', 'Scope 3']
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(
                              s,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) controller.setScopeFilter(val);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Table
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: const Text(
                'No departments matched your search filter.',
                style: TextStyle(color: Color(0xFF6B7280)),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 900),
                child: DataTable(
                  headingRowHeight: 40,
                  dataRowMinHeight: 46,
                  dataRowMaxHeight: 52,
                  horizontalMargin: 12,
                  columnSpacing: 18,
                  headingRowColor: WidgetStateProperty.all(
                    const Color(0xFFF9FAFB),
                  ),
                  columns: const [
                    DataColumn(
                      label: Text(
                        'RANK',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'DEPARTMENT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'FACILITY / SITE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'SCOPE 1',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'SCOPE 2',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'SCOPE 3',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'TOTAL EMISSIONS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'SHARE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'ACTION',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ],
                  rows: filtered.map((d) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: d.isTop3Hotspot
                                  ? d.intensityColor
                                  : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '#${d.rank}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: d.isTop3Hotspot
                                    ? Colors.white
                                    : const Color(0xFF374151),
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            children: [
                              Text(
                                d.department,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              if (d.isTop3Hotspot) ...[
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 14,
                                  color: Color(0xFFDC2626),
                                ),
                              ],
                            ],
                          ),
                        ),
                        DataCell(
                          Text(
                            d.facility ?? '—',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${numFmt.format(d.scope1Tco2e)} t',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF047857),
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${numFmt.format(d.scope2Tco2e)} t',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${numFmt.format(d.scope3Tco2e)} t',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF7C3AED),
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${numFmt.format(d.totalEmissionsTco2e)} tCO₂e',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: d.intensityColor,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${d.percentageOfTotal.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF374151),
                            ),
                          ),
                        ),
                        DataCell(
                          InkWell(
                            onTap: () =>
                                HotspotDrillDownDialog.show(context, d),
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text(
                                    'Drill-down',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: CIColors.forest800,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.open_in_new_rounded,
                                    size: 12,
                                    color: CIColors.forest800,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageBanner(
    String message, {
    required bool isError,
    required VoidCallback onDismiss,
  }) {
    final bg = isError ? const Color(0xFFFEF2F2) : const Color(0xFFECFDF5);
    final fg = isError ? const Color(0xFFDC2626) : const Color(0xFF047857);
    final border = isError ? const Color(0xFFFECACA) : const Color(0xFFA7F3D0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
            size: 18,
            color: fg,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, size: 16, color: fg),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
