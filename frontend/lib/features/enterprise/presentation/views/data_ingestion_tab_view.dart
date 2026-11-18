import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../providers/enterprise_activities_controller.dart';

class DataIngestionTabView extends ConsumerStatefulWidget {
  const DataIngestionTabView({super.key});

  @override
  ConsumerState<DataIngestionTabView> createState() =>
      _DataIngestionTabViewState();
}

class _DataIngestionTabViewState extends ConsumerState<DataIngestionTabView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() async {
    var user = ref.read(authControllerProvider).user;
    if (user?.memberships.isEmpty ?? true) {
      await ref.read(authControllerProvider.notifier).checkAuth();
      user = ref.read(authControllerProvider).user;
    }
    final orgId = user?.memberships.isNotEmpty == true
        ? user!.memberships.first.organizationId
        : '';
    ref
        .read(enterpriseActivitiesControllerProvider.notifier)
        .loadActivities(orgId);
    ref
        .read(enterpriseActivitiesControllerProvider.notifier)
        .loadBatches(orgId);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final orgId = user?.memberships.isNotEmpty == true
        ? user!.memberships.first.organizationId
        : '';
    final state = ref.watch(enterpriseActivitiesControllerProvider);
    final controller = ref.read(
      enterpriseActivitiesControllerProvider.notifier,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header & Action Controls ────────────────────────────────
              LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 750;

                  final titleSection = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Operational Activity Ingestion',
                            style: CITypography.h2,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: CIColors.forestBadgeBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'PHASE 2 FOUNDATION',
                              style: CITypography.badge.copyWith(fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Canonical ingestion pipeline: manual entry, CSV/Excel uploads, unit normalization, and audit provenance.',
                        style: CITypography.bodyMuted,
                      ),
                    ],
                  );

                  final buttonSection = Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('btn_import_history'),
                        onPressed: () =>
                            _showImportHistoryDialog(context, state.batches),
                        icon: const Icon(Icons.history_rounded, size: 16),
                        label: const Text('Import History'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: CIColors.forest800,
                          side: const BorderSide(color: CIColors.borderMedium),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        key: const Key('btn_data_import_wizard'),
                        onPressed: () =>
                            _showImportWizardDialog(context, orgId),
                        icon: const Icon(Icons.upload_file_rounded, size: 16),
                        label: const Text('Import CSV / Excel'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: CIColors.forest800,
                          side: const BorderSide(color: CIColors.forest800),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        key: const Key('btn_manual_activity_entry'),
                        onPressed: () => _showManualEntryDialog(context, orgId),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('Manual Entry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CIColors.forest800,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ],
                  );

                  if (isNarrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        titleSection,
                        const SizedBox(height: 14),
                        buttonSection,
                      ],
                    );
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: titleSection),
                      const SizedBox(width: 16),
                      buttonSection,
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // ── Notifications / Alerts ──────────────────────────────────
              if (state.errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.red,
                        ),
                        onPressed: controller.clearAlerts,
                      ),
                    ],
                  ),
                ),
              if (state.successMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF81C784)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: CIColors.forest800,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.successMessage!,
                          style: const TextStyle(
                            color: CIColors.forest800,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 16,
                          color: CIColors.forest800,
                        ),
                        onPressed: controller.clearAlerts,
                      ),
                    ],
                  ),
                ),

              // ── Summary Metrics KPI Cards ───────────────────────────────
              Builder(
                builder: (context) {
                  final screenWidth = MediaQuery.sizeOf(context).width;
                  final isNarrow = screenWidth < 700;
                  final itemWidth = screenWidth < 500
                      ? (screenWidth - 32).clamp(200.0, 500.0)
                      : (screenWidth - 64).clamp(200.0, 400.0) / 2;

                  final card1 = _buildMetricCard(
                    title: 'Total Activity Records',
                    value: '${state.activities.length}',
                    subtitle: 'Canonical normalized entries',
                    icon: Icons.table_chart_rounded,
                    color: CIColors.forest800,
                  );
                  final card2 = _buildMetricCard(
                    title: 'Pending Review',
                    value:
                        '${state.activities.where((a) => a.reviewStatus == 'PENDING_REVIEW').length}',
                    subtitle: 'Awaiting audit sign-off',
                    icon: Icons.pending_actions_rounded,
                    color: const Color(0xFFD97706),
                  );
                  final card3 = _buildMetricCard(
                    title: 'Verified Entries',
                    value:
                        '${state.activities.where((a) => a.reviewStatus == 'VERIFIED').length}',
                    subtitle: 'Ready for GHG calculations',
                    icon: Icons.verified_rounded,
                    color: const Color(0xFF059669),
                  );
                  final card4 = _buildMetricCard(
                    title: 'Ingestion Batches',
                    value: '${state.batches.length}',
                    subtitle: 'CSV/XLSX uploaded batches',
                    icon: Icons.cloud_done_rounded,
                    color: const Color(0xFF2563EB),
                  );

                  if (isNarrow) {
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(width: itemWidth, child: card1),
                        SizedBox(width: itemWidth, child: card2),
                        SizedBox(width: itemWidth, child: card3),
                        SizedBox(width: itemWidth, child: card4),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: card1),
                      const SizedBox(width: 16),
                      Expanded(child: card2),
                      const SizedBox(width: 16),
                      Expanded(child: card3),
                      const SizedBox(width: 16),
                      Expanded(child: card4),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // ── Filter Controls ─────────────────────────────────────────
              CICard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.filter_list_rounded,
                          size: 18,
                          color: CIColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Filter Activities',
                          style: CITypography.caption.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            'ALL',
                            'All Categories',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                          _buildFilterChip(
                            'ELECTRICITY',
                            'Electricity',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                          _buildFilterChip(
                            'STATIONARY_FUEL',
                            'Stationary Fuel',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                          _buildFilterChip(
                            'COMPANY_VEHICLES',
                            'Vehicles',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                          _buildFilterChip(
                            'REFRIGERANTS',
                            'Refrigerants',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                          _buildFilterChip(
                            'BUSINESS_TRAVEL',
                            'Business Travel',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                          _buildFilterChip(
                            'EMPLOYEE_COMMUTING',
                            'Commuting',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                          _buildFilterChip(
                            'PURCHASED_GOODS',
                            'Goods & Services',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                          _buildFilterChip(
                            'WASTE',
                            'Waste',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                          _buildFilterChip(
                            'FREIGHT_TRANSPORTATION',
                            'Freight',
                            state.selectedCategory,
                            (cat) {
                              controller.setCategoryFilter(cat, orgId);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Activity Records Table ──────────────────────────────────
              CICard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 4,
                            children: [
                              Text(
                                'Canonical Activity Records',
                                style: CITypography.h3,
                              ),
                              Text(
                                '(${state.activities.length} entries)',
                                style: CITypography.caption.copyWith(
                                  color: CIColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          if (state.activities.any(
                            (a) => a.reviewStatus == 'PENDING_REVIEW',
                          ))
                            ElevatedButton.icon(
                              key: const Key('btn_approve_all_pending'),
                              onPressed: state.isSubmitting
                                  ? null
                                  : () => controller.verifyAllActivities(orgId),
                              icon: const Icon(
                                Icons.done_all_rounded,
                                size: 16,
                              ),
                              label: Text(
                                'Approve All Pending (${state.activities.where((a) => a.reviewStatus == 'PENDING_REVIEW').length})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF059669),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: CIColors.borderLight,
                    ),
                    if (state.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: CIColors.forest800,
                          ),
                        ),
                      )
                    else if (state.activities.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No activity records found',
                              style: CITypography.h3,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Record manual consumption or import a CSV/XLSX file to populate activity data.',
                              style: CITypography.bodyMuted,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  _showManualEntryDialog(context, orgId),
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Add First Activity'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CIColors.forest800,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            const Color(0xFFF9FAFB),
                          ),
                          dataRowMaxHeight: 56,
                          columnSpacing: 24,
                          columns: const [
                            DataColumn(
                              label: Text(
                                'DATE / PERIOD',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'CATEGORY',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'RAW QUANTITY',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'CANONICAL NORMALIZED',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'SUPPLIER / SOURCE',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'SOURCE TYPE',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'REVIEW STATUS',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'ACTIONS',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ],
                          rows: state.activities.map((a) {
                            return DataRow(
                              cells: [
                                DataCell(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        a.activityDate,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                      if (a.reportingPeriod != null)
                                        Text(
                                          a.reportingPeriod!,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color: CIColors.textSecondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: CIColors.forestBadgeBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      a.category,
                                      style: const TextStyle(
                                        color: CIColors.forest800,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${a.quantity.toStringAsFixed(1)} ${a.unit}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${a.normalizedQuantity.toStringAsFixed(2)} ${a.normalizedUnit}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: CIColors.forest800,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    a.sourceSupplier ?? a.activityType ?? '—',
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    a.dataSource,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: CIColors.textSecondary,
                                    ),
                                  ),
                                ),
                                DataCell(_buildStatusBadge(a.reviewStatus)),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (a.reviewStatus ==
                                          'PENDING_REVIEW') ...[
                                        ElevatedButton.icon(
                                          onPressed: () => controller
                                              .verifyActivity(orgId, a.id),
                                          icon: const Icon(
                                            Icons.check,
                                            size: 14,
                                          ),
                                          label: const Text(
                                            'Approve',
                                            style: TextStyle(fontSize: 11),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF059669,
                                            ),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        OutlinedButton(
                                          onPressed: () => controller
                                              .rejectActivity(orgId, a.id),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                Colors.red.shade700,
                                            side: BorderSide(
                                              color: Colors.red.shade300,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          child: const Text(
                                            'Reject',
                                            style: TextStyle(fontSize: 11),
                                          ),
                                        ),
                                      ] else if (a.reviewStatus ==
                                          'VERIFIED') ...[
                                        const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.verified_rounded,
                                              color: Color(0xFF059669),
                                              size: 15,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Approved',
                                              style: TextStyle(
                                                color: Color(0xFF059669),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ] else ...[
                                        TextButton(
                                          onPressed: () => controller
                                              .verifyActivity(orgId, a.id),
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          child: const Text(
                                            'Re-approve',
                                            style: TextStyle(fontSize: 11),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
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

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return CICard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: CITypography.caption.copyWith(
                    color: CIColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: CITypography.h2.copyWith(color: color)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String key,
    String label,
    String selected,
    ValueChanged<String> onSelect,
  ) {
    final isSelected = selected == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelect(key),
        selectedColor: CIColors.forestBadgeBg,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? CIColors.forest800 : const Color(0xFF4B5563),
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: isSelected ? CIColors.forest800 : CIColors.borderMedium,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg = Colors.grey.shade100;
    Color fg = Colors.grey.shade700;
    if (status == 'VERIFIED') {
      bg = const Color(0xFFE8F5E9);
      fg = const Color(0xFF2E7D32);
    } else if (status == 'PENDING_REVIEW') {
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFFB45309);
    } else if (status == 'REJECTED') {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFFB91C1C);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 10.5,
        ),
      ),
    );
  }

  // ── Manual Activity Entry Dialog ──────────────────────────────────────────
  void _showManualEntryDialog(BuildContext context, String orgId) {
    final formKey = GlobalKey<FormState>();
    String category = 'ELECTRICITY';
    String dateStr = DateTime.now().toIso8601String().split('T').first;
    String quantityStr = '';
    String unit = 'kWh';
    String activityType = '';
    String supplier = '';
    String notes = '';
    bool autoApprove = true;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isSubmitting = ref
                .watch(enterpriseActivitiesControllerProvider)
                .isSubmitting;

            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Row(
                children: [
                  const Icon(
                    Icons.add_circle_outline,
                    color: CIColors.forest800,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Record Manual Activity',
                      style: CITypography.h3,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: MediaQuery.sizeOf(context).width < 550
                    ? double.maxFinite
                    : 500.0,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: category,
                          decoration: const InputDecoration(
                            labelText: 'Activity Category',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'ELECTRICITY',
                              child: Text('Electricity'),
                            ),
                            DropdownMenuItem(
                              value: 'STATIONARY_FUEL',
                              child: Text('Stationary Fuel'),
                            ),
                            DropdownMenuItem(
                              value: 'COMPANY_VEHICLES',
                              child: Text('Company Vehicles'),
                            ),
                            DropdownMenuItem(
                              value: 'REFRIGERANTS',
                              child: Text('Refrigerants'),
                            ),
                            DropdownMenuItem(
                              value: 'BUSINESS_TRAVEL',
                              child: Text('Business Travel'),
                            ),
                            DropdownMenuItem(
                              value: 'EMPLOYEE_COMMUTING',
                              child: Text('Employee Commuting'),
                            ),
                            DropdownMenuItem(
                              value: 'PURCHASED_GOODS',
                              child: Text('Purchased Goods'),
                            ),
                            DropdownMenuItem(
                              value: 'WASTE',
                              child: Text('Waste'),
                            ),
                            DropdownMenuItem(
                              value: 'FREIGHT_TRANSPORTATION',
                              child: Text('Freight Transportation'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() {
                                category = v;
                                if (v == 'ELECTRICITY') unit = 'kWh';
                                if (v == 'STATIONARY_FUEL') unit = 'liters';
                                if (v == 'BUSINESS_TRAVEL') unit = 'km';
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          initialValue: dateStr,
                          decoration: const InputDecoration(
                            labelText: 'Activity Date (YYYY-MM-DD)',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Date is required'
                              : null,
                          onSaved: (v) => dateStr = v?.trim() ?? '',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                decoration: const InputDecoration(
                                  labelText: 'Quantity',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty)
                                    return 'Required';
                                  final n = double.tryParse(v);
                                  if (n == null || n <= 0) return 'Must be > 0';
                                  return null;
                                },
                                onSaved: (v) => quantityStr = v?.trim() ?? '',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                initialValue: unit,
                                decoration: const InputDecoration(
                                  labelText: 'Unit',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                                onSaved: (v) => unit = v?.trim() ?? '',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Activity Type (e.g. Facility Grid)',
                            border: OutlineInputBorder(),
                          ),
                          onSaved: (v) => activityType = v?.trim() ?? '',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Supplier / Source (e.g. Tata Power)',
                            border: OutlineInputBorder(),
                          ),
                          onSaved: (v) => supplier = v?.trim() ?? '',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Notes / Audit Reference',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                          onSaved: (v) => notes = v?.trim() ?? '',
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: CIColors.forestBadgeBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: CIColors.forest800.withValues(alpha: 0.2),
                            ),
                          ),
                          child: SwitchListTile(
                            value: autoApprove,
                            title: const Text(
                              'Approve & Verify immediately',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: const Text(
                              'Directly marks activity as VERIFIED to immediately feed GHG Protocol Accounting and Intelligence.',
                              style: TextStyle(
                                fontSize: 11,
                                color: CIColors.textSecondary,
                              ),
                            ),
                            contentPadding: EdgeInsets.zero,
                            activeThumbColor: CIColors.forest800,
                            onChanged: (v) =>
                                setDialogState(() => autoApprove = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (formKey.currentState?.validate() == true) {
                            formKey.currentState?.save();
                            final activeUser = ref.read(authControllerProvider).user;
                            final resolvedOrgId = orgId.isNotEmpty
                                ? orgId
                                : (activeUser?.memberships.isNotEmpty == true
                                    ? activeUser!.memberships.first.organizationId
                                    : '');
                            final success = await ref
                                .read(
                                  enterpriseActivitiesControllerProvider
                                      .notifier,
                                )
                                .createManualActivity(
                                  orgId: resolvedOrgId,
                                  data: {
                                    'category': category,
                                    'activity_date': dateStr,
                                    'quantity': double.parse(quantityStr),
                                    'unit': unit,
                                    'review_status': autoApprove
                                        ? 'VERIFIED'
                                        : 'PENDING_REVIEW',
                                    if (activityType.isNotEmpty)
                                      'activity_type': activityType,
                                    if (supplier.isNotEmpty)
                                      'source_supplier': supplier,
                                    if (notes.isNotEmpty) 'notes': notes,
                                  },
                                );
                            if (success && dialogCtx.mounted) {
                              Navigator.of(dialogCtx).pop();
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CIColors.forest800,
                    foregroundColor: Colors.white,
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Record Activity'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ── Data Import Wizard (Upload, Mapping, Validation, Commit) ──────────────
  void _showImportWizardDialog(BuildContext context, String orgId) {
    int currentStep = 0;
    bool autoApproveBatch = true;
    String sampleCsv = '''Date,Type,Volume,Units,Vendor
2026-03-01,electricity,15000,kWh,National Grid
2026-03-02,diesel,450,liters,Shell Fuel Corp
2026-03-03,business_travel,1200,km,Delta Airlines
2026-03-04,natural_gas,820,m3,City Gas
2026-03-05,waste,250,kg,Municipal Waste''';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setWizardState) {
            final state = ref.watch(enterpriseActivitiesControllerProvider);
            final controller = ref.read(
              enterpriseActivitiesControllerProvider.notifier,
            );

            final screenWidth = MediaQuery.sizeOf(context).width;
            final screenHeight = MediaQuery.sizeOf(context).height;
            final isMobile = screenWidth < 760;
            final dialogWidth = isMobile ? screenWidth * 0.94 : 720.0;
            final dialogHeight = screenHeight < 680
                ? screenHeight * 0.85
                : 540.0;

            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cloud_upload_outlined,
                          color: CIColors.forest800,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Data Ingestion Wizard',
                            style: CITypography.h3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () {
                      controller.cancelCurrentBatch(orgId);
                      Navigator.of(dialogCtx).pop();
                    },
                  ),
                ],
              ),
              content: SizedBox(
                width: dialogWidth,
                height: dialogHeight,
                child: Column(
                  children: [
                    // Step indicators
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildWizardStepHeader(
                            0,
                            isMobile ? '1. Upload' : '1. Upload File',
                            currentStep,
                          ),
                          SizedBox(
                            width: isMobile ? 16 : 40,
                            child: const Divider(color: CIColors.borderMedium),
                          ),
                          _buildWizardStepHeader(
                            1,
                            isMobile ? '2. Mapping' : '2. Column Mapping',
                            currentStep,
                          ),
                          SizedBox(
                            width: isMobile ? 16 : 40,
                            child: const Divider(color: CIColors.borderMedium),
                          ),
                          _buildWizardStepHeader(
                            2,
                            isMobile ? '3. Review' : '3. Validation & Review',
                            currentStep,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Wizard Content based on currentStep
                    Expanded(
                      child: SingleChildScrollView(
                        child: () {
                          if (currentStep == 0) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Upload activity records via CSV or Excel (.xlsx). You can test with the sample payload or upload custom files.',
                                  style: CITypography.bodyMuted,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  initialValue: sampleCsv,
                                  maxLines: 8,
                                  decoration: const InputDecoration(
                                    labelText: 'CSV Content Preview / Raw Data',
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (v) => sampleCsv = v,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  key: const Key('btn_upload_csv_sample'),
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () async {
                                          final bytes = utf8.encode(sampleCsv);
                                          final ok = await controller
                                              .uploadFile(
                                                orgId: orgId,
                                                fileName:
                                                    'operational_data.csv',
                                                bytes: bytes,
                                              );
                                          if (ok) {
                                            setWizardState(() {
                                              currentStep = 1;
                                            });
                                          }
                                        },
                                  icon: const Icon(Icons.upload, size: 16),
                                  label: Text(
                                    state.isSubmitting
                                        ? 'Uploading...'
                                        : 'Process & Map Columns',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: CIColors.forest800,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            );
                          } else if (currentStep == 1) {
                            final upload = state.currentUpload;
                            if (upload == null)
                              return const Center(
                                child: Text('No file uploaded'),
                              );
                            final headers = upload.headers;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Match your uploaded columns to canonical activity properties. Smart suggestions have been pre-applied.',
                                  style: CITypography.bodyMuted,
                                ),
                                const SizedBox(height: 12),
                                _buildMappingRow(
                                  'Activity Date *',
                                  'activity_date',
                                  headers,
                                  state.currentMapping,
                                  controller.updateMapping,
                                ),
                                _buildMappingRow(
                                  'Category *',
                                  'category',
                                  headers,
                                  state.currentMapping,
                                  controller.updateMapping,
                                ),
                                _buildMappingRow(
                                  'Quantity *',
                                  'quantity',
                                  headers,
                                  state.currentMapping,
                                  controller.updateMapping,
                                ),
                                _buildMappingRow(
                                  'Unit *',
                                  'unit',
                                  headers,
                                  state.currentMapping,
                                  controller.updateMapping,
                                ),
                                _buildMappingRow(
                                  'Source / Supplier',
                                  'source_supplier',
                                  headers,
                                  state.currentMapping,
                                  controller.updateMapping,
                                ),
                                _buildMappingRow(
                                  'Notes',
                                  'notes',
                                  headers,
                                  state.currentMapping,
                                  controller.updateMapping,
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  alignment: WrapAlignment.end,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton(
                                      onPressed: () =>
                                          setWizardState(() => currentStep = 0),
                                      child: const Text('Back'),
                                    ),
                                    ElevatedButton(
                                      key: const Key('btn_validate_mapping'),
                                      onPressed: state.isSubmitting
                                          ? null
                                          : () async {
                                              final ok = await controller
                                                  .validateCurrentBatch(
                                                    orgId: orgId,
                                                  );
                                              if (ok) {
                                                setWizardState(
                                                  () => currentStep = 2,
                                                );
                                              }
                                            },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: CIColors.forest800,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: Text(
                                        state.isSubmitting
                                            ? 'Validating...'
                                            : 'Validate & Preview Data',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          } else {
                            final val = state.currentValidation;
                            if (val == null)
                              return const Center(
                                child: Text('No validation result'),
                              );

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Validation KPI Row
                                Row(
                                  children: [
                                    _buildValidationSummaryBadge(
                                      'Total Rows',
                                      '${val.totalRows}',
                                      Colors.blueGrey,
                                    ),
                                    const SizedBox(width: 8),
                                    _buildValidationSummaryBadge(
                                      'Valid Rows',
                                      '${val.validRowsCount}',
                                      Colors.green,
                                    ),
                                    const SizedBox(width: 8),
                                    _buildValidationSummaryBadge(
                                      'Errors',
                                      '${val.errorRowsCount}',
                                      Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    _buildValidationSummaryBadge(
                                      'Duplicates',
                                      '${val.duplicateRowsCount}',
                                      Colors.orange,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                // Error table if any errors
                                if (val.errors.isNotEmpty) ...[
                                  Text(
                                    'Validation Errors Detected:',
                                    style: CITypography.caption.copyWith(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.red.shade200,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                      color: Colors.red.shade50,
                                    ),
                                    child: Column(
                                      children: val.errors.map((e) {
                                        return ListTile(
                                          dense: true,
                                          leading: const Icon(
                                            Icons.cancel,
                                            color: Colors.red,
                                            size: 16,
                                          ),
                                          title: Text(
                                            'Row ${e.row} [${e.field}]: ${e.error}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          subtitle: Text(
                                            'Raw value: "${e.rawValue}"',
                                            style: const TextStyle(
                                              fontSize: 11,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                // Preview table of valid rows
                                Text(
                                  'Valid Rows Preview (Normalized):',
                                  style: CITypography.caption.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: CIColors.borderMedium,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Column(
                                    children: val.validPreview.take(5).map((
                                      row,
                                    ) {
                                      return ListTile(
                                        dense: true,
                                        title: Text(
                                          '${row['category']} • ${row['activity_date']}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Original: ${row['quantity']} ${row['unit']} → Normalized: ${row['normalized_quantity']} ${row['normalized_unit']}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: CIColors.forest800,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Auto-approve checkbox
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: CIColors.forestBadgeBg,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: CIColors.forest800.withValues(
                                        alpha: 0.2,
                                      ),
                                    ),
                                  ),
                                  child: CheckboxListTile(
                                    value: autoApproveBatch,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: CIColors.forest800,
                                    title: const Text(
                                      'Approve & Verify valid records immediately',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: const Text(
                                      'Marks all valid committed rows as VERIFIED so accounting and intelligence run immediately.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: CIColors.textSecondary,
                                      ),
                                    ),
                                    onChanged: (v) => setWizardState(
                                      () => autoApproveBatch = v ?? true,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Commit Actions
                                Wrap(
                                  alignment: WrapAlignment.end,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton(
                                      onPressed: () =>
                                          setWizardState(() => currentStep = 1),
                                      child: const Text('Back to Mapping'),
                                    ),
                                    ElevatedButton.icon(
                                      key: const Key('btn_commit_batch'),
                                      onPressed:
                                          (state.isSubmitting ||
                                              val.validRowsCount == 0)
                                          ? null
                                          : () async {
                                              final ok = await controller
                                                  .commitCurrentBatch(
                                                    orgId: orgId,
                                                    autoVerify:
                                                        autoApproveBatch,
                                                  );
                                              if (ok && dialogCtx.mounted) {
                                                Navigator.of(dialogCtx).pop();
                                              }
                                            },
                                      icon: const Icon(Icons.check, size: 16),
                                      label: Text(
                                        state.isSubmitting
                                            ? 'Committing...'
                                            : 'Confirm & Commit ${val.validRowsCount} Records',
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: CIColors.forest800,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }
                        }(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildWizardStepHeader(int step, String title, int currentStep) {
    final isActive = currentStep == step;
    final isDone = currentStep > step;
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: isDone
              ? CIColors.forest800
              : (isActive ? CIColors.forest800 : Colors.grey.shade300),
          child: isDone
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : Text(
                  '${step + 1}',
                  style: const TextStyle(fontSize: 11, color: Colors.white),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? CIColors.forest800 : CIColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMappingRow(
    String label,
    String fieldKey,
    List<String> headers,
    Map<String, String> currentMapping,
    void Function(String field, String col) onUpdate,
  ) {
    final currentVal = currentMapping[fieldKey];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: DropdownButtonFormField<String>(
              initialValue: headers.contains(currentVal) ? currentVal : null,
              decoration: const InputDecoration(
                isDense: true,
                border: OutlineInputBorder(),
              ),
              hint: const Text('Select file column'),
              items: headers
                  .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                  .toList(),
              onChanged: (val) {
                if (val != null) onUpdate(fieldKey, val);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidationSummaryBadge(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: CIColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Import History Dialog ─────────────────────────────────────────────────
  void _showImportHistoryDialog(BuildContext context, List<dynamic> batches) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        final screenWidth = MediaQuery.sizeOf(dialogCtx).width;
        final screenHeight = MediaQuery.sizeOf(dialogCtx).height;

        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Row(
            children: [
              const Icon(Icons.history_rounded, color: CIColors.forest800),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Data Import History', style: CITypography.h3),
              ),
            ],
          ),
          content: SizedBox(
            width: screenWidth < 650 ? double.maxFinite : 600.0,
            height: (screenHeight * 0.6).clamp(300.0, 480.0),
            child: batches.isEmpty
                ? const Center(
                    child: Text('No previous import batches recorded.'),
                  )
                : ListView.separated(
                    itemCount: batches.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final b = batches[index];
                      return ListTile(
                        leading: const Icon(
                          Icons.description_outlined,
                          color: CIColors.forest800,
                        ),
                        title: Text(
                          b.fileName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: Text(
                          '${b.fileType} • Total: ${b.totalRows} | Valid: ${b.validRows} | Errors: ${b.errorRows} | Duplicates: ${b.duplicateRows}',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: b.status == 'COMMITTED'
                                ? const Color(0xFFE8F5E9)
                                : Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            b.status,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: b.status == 'COMMITTED'
                                  ? const Color(0xFF2E7D32)
                                  : Colors.orange.shade800,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
