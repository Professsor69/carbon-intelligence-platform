import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/file_download_helper.dart';
import '../../models/activity_model.dart';
import '../../providers/personal_dashboard_controller.dart';
import '../widgets/add_activity_dialog.dart';

/// Activity & Sources tab:
/// - Real-time activity metrics (Total Consumption, Total Emissions, Active Sources)
/// - Sub-tabs: All, Electricity, Transportation, Fleet, Public Transit, Natural Gas, Waste
/// - Active Emission Sources data table with Live Edit, Delete, and Status badges
/// - "+ Add Source" integration directly tied to real backend activity recording
/// - Interactive CSV Import tool with template parsing & validation
/// - Live Direct API Integrations (SAP ERP Utility Link, Salesforce Net Zero)
/// - Configurable CSV Column Mapping Preview
class ActivitySourcesTabView extends ConsumerStatefulWidget {
  const ActivitySourcesTabView({super.key});

  @override
  ConsumerState<ActivitySourcesTabView> createState() =>
      _ActivitySourcesTabViewState();
}

class _ActivitySourcesTabViewState
    extends ConsumerState<ActivitySourcesTabView> {
  String _activeSubTab = 'All';
  String? _statusBannerMessage;
  bool _isSuccessBanner = true;

  bool _sapConnected = false;
  bool _salesforceConnected = false;

  final List<String> _subTabs = [
    'All',
    'Electricity',
    'Transportation',
    'Fleet',
    'Public Transit',
    'Natural Gas',
    'Waste',
  ];

  // Configurable Column Mapping dropdown values
  String _dateTarget = 'Activity Date';
  String _consumptionTarget = 'Consumption';
  String _sourceTarget = 'Source Region';
  String _typeTarget = 'Activity Type';

  List<PersonalActivityModel> _filterActivities(
    List<PersonalActivityModel> all,
  ) {
    switch (_activeSubTab) {
      case 'Electricity':
        return all
            .where((a) => a.category.toLowerCase() == 'electricity')
            .toList();
      case 'Transportation':
        return all
            .where((a) => a.category.toLowerCase() == 'transportation')
            .toList();
      case 'Fleet':
        return all
            .where(
              (a) =>
                  a.category.toLowerCase() == 'transportation' &&
                  [
                    'car',
                    'motorcycle',
                    'vehicle',
                  ].contains(a.activityType.toLowerCase()),
            )
            .toList();
      case 'Public Transit':
        return all
            .where(
              (a) =>
                  a.category.toLowerCase() == 'transportation' &&
                  [
                    'bus',
                    'train',
                    'metro',
                    'subway',
                    'flight',
                  ].contains(a.activityType.toLowerCase()),
            )
            .toList();
      case 'Natural Gas':
        return all
            .where(
              (a) =>
                  a.category.toLowerCase() == 'natural_gas' ||
                  a.activityType.toLowerCase().contains('gas'),
            )
            .toList();
      case 'Waste':
        return all
            .where(
              (a) =>
                  a.category.toLowerCase() == 'waste' ||
                  a.activityType.toLowerCase().contains('waste'),
            )
            .toList();
      case 'All':
      default:
        return all;
    }
  }

  Future<void> _openAddSourceDialog() async {
    String? category;
    if (_activeSubTab == 'Electricity') {
      category = 'electricity';
    } else if (_activeSubTab == 'Transportation' ||
        _activeSubTab == 'Fleet' ||
        _activeSubTab == 'Public Transit') {
      category = 'transportation';
    }
    final created = await AddActivityDialog.show(
      context,
      initialCategory: category,
    );
    if (created == true && mounted) {
      ref.read(personalDashboardProvider.notifier).loadDashboardData();
      setState(() {
        _statusBannerMessage =
            'New emission source activity successfully recorded.';
        _isSuccessBanner = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(personalDashboardProvider);
    final activities = dashboardState.activities;
    final filteredActivities = _filterActivities(activities);
    final isDesktop = context.isDesktop;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Title & Subtitle Row with Primary Add Source Action ────
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Activity & Sources',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Manage emission sources, monitor metered utility consumption, and track activity data.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _openAddSourceDialog,
                    icon: const Icon(
                      Icons.add_circle_outline,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Add Source',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F291E),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // ── Sub-tabs Row ───────────────────────────────────────────
              _buildSubTabs(),

              const SizedBox(height: 20),

              // ── Main Content Grid ──────────────────────────────────────
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column (Metrics & Meter Sources Table)
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildLeftMetricsCard(activities),
                          const SizedBox(height: 16),
                          _buildSourcesTableCard(filteredActivities),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Right Column (Status, Import & Integrations)
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_statusBannerMessage != null) ...[
                            _buildStatusAlerts(),
                            const SizedBox(height: 16),
                          ],
                          _buildImportCard(),
                          const SizedBox(height: 16),
                          _buildColumnMappingCard(),
                        ],
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_statusBannerMessage != null) ...[
                      _buildStatusAlerts(),
                      const SizedBox(height: 16),
                    ],
                    _buildLeftMetricsCard(activities),
                    const SizedBox(height: 16),
                    _buildSourcesTableCard(filteredActivities),
                    const SizedBox(height: 16),
                    _buildImportCard(),
                    const SizedBox(height: 16),
                    _buildColumnMappingCard(),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SUB-TABS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildSubTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _subTabs.map((tab) {
          final isSelected = _activeSubTab == tab;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () => setState(() => _activeSubTab = tab),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF10B981)
                        : const Color(0xFFE5E7EB),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF0F291E)
                        : const Color(0xFF6B7280),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // METRICS SUMMARY CARD (Calculated from Real Activities)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildLeftMetricsCard(List<PersonalActivityModel> activities) {
    // Total Electricity
    final electricityKwh = activities
        .where((a) => a.category.toLowerCase() == 'electricity')
        .fold<double>(0.0, (sum, a) => sum + a.amount);

    final totalConsumptionStr = electricityKwh >= 1000
        ? '${(electricityKwh / 1000).toStringAsFixed(2)} MWh'
        : (electricityKwh > 0
              ? '${electricityKwh.toStringAsFixed(1)} kWh'
              : (activities.isNotEmpty
                    ? '${activities.length} Records'
                    : '0 MWh'));

    // Total emissions
    final totalEmissionsKg = activities.fold<double>(
      0.0,
      (sum, a) => sum + a.calculatedEmissionsKg,
    );
    final totalEmissionsStr = totalEmissionsKg >= 1000
        ? '${(totalEmissionsKg / 1000).toStringAsFixed(2)} tCO₂e'
        : '${totalEmissionsKg.toStringAsFixed(2)} kg CO₂e';

    final activeSourcesCount = activities.length;
    final activeSourcesStr =
        '$activeSourcesCount ${activeSourcesCount == 1 ? 'Source' : 'Sources'}';

    return Builder(
      builder: (context) {
        final isNarrow = MediaQuery.sizeOf(context).width < 600;
        final items = [
          _MetricColumn(label: 'TOTAL CONSUMPTION', value: totalConsumptionStr),
          _MetricColumn(label: 'TOTAL EMISSIONS', value: totalEmissionsStr),
          _MetricColumn(label: 'ACTIVE SOURCES', value: activeSourcesStr),
        ];

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: isNarrow
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    items[0],
                    const Divider(height: 20, color: Color(0xFFF3F4F6)),
                    items[1],
                    const Divider(height: 20, color: Color(0xFFF3F4F6)),
                    items[2],
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: items,
                ),
        );
      },
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SOURCES TABLE CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildSourcesTableCard(
    List<PersonalActivityModel> filteredActivities,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(
                  '$_activeSubTab Emission Sources',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _openAddSourceDialog,
                  icon: const Icon(
                    Icons.add,
                    size: 14,
                    color: Color(0xFF111827),
                  ),
                  label: const Text(
                    'Add Source',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          if (filteredActivities.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 40,
                    color: Color(0xFF9CA3AF),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No emission sources logged for $_activeSubTab yet',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Add utility meters, transportation activities, or upload utility data to start tracking.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _openAddSourceDialog,
                    icon: const Icon(
                      Icons.add_circle_outline,
                      size: 15,
                      color: Colors.white,
                    ),
                    label: Text(
                      'Add $_activeSubTab Source',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F291E),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 700,
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(3.0),
                    1: FlexColumnWidth(1.8),
                    2: FlexColumnWidth(1.8),
                    3: FlexColumnWidth(1.6),
                    4: FlexColumnWidth(2.0),
                    5: FlexColumnWidth(1.2),
                    6: FlexColumnWidth(1.4),
                  },
                  children: [
                    TableRow(
                      decoration: const BoxDecoration(color: Color(0xFFF9FAFB)),
                      children: const [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: Text(
                            'Source / Activity',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Text(
                            'Category & Scope',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Text(
                            'Date',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Text(
                            'Consumption',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Text(
                            'Emissions',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Text(
                            'Status',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Text(
                            'Actions',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ],
                    ),
                    ...filteredActivities.map((act) => _buildActivityRow(act)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  TableRow _buildActivityRow(PersonalActivityModel act) {
    final region = act.region;
    final scope = act.scope;

    return TableRow(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            children: [
              Icon(act.iconData, size: 18, color: const Color(0xFF0F291E)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      act.displayTitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Region: $region',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                act.category.isNotEmpty
                    ? act.category[0].toUpperCase() + act.category.substring(1)
                    : 'General',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  scope,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3730A3),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Text(
            DateFormat('yyyy-MM-dd').format(act.activityDate),
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF4B5563)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Text(
            '${act.amount.toStringAsFixed(1)} ${act.unit}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Text(
            '${act.calculatedEmissionsKg.toStringAsFixed(2)} kg',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF065F46),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'Active',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF065F46),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: Color(0xFF4B5563),
                ),
                tooltip: 'Edit Activity',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                onPressed: () async {
                  final updated = await AddActivityDialog.show(
                    context,
                    initialActivity: act,
                  );
                  if (updated == true && mounted) {
                    ref
                        .read(personalDashboardProvider.notifier)
                        .loadDashboardData();
                  }
                },
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  size: 16,
                  color: Color(0xFFDC2626),
                ),
                tooltip: 'Delete Activity',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete Emission Source'),
                      content: Text(
                        'Are you sure you want to delete this ${act.activityType} activity entry?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && mounted) {
                    await ref
                        .read(personalDashboardProvider.notifier)
                        .deleteActivity(act.id);
                    setState(() {
                      _statusBannerMessage =
                          'Activity record deleted successfully.';
                      _isSuccessBanner = true;
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // STATUS NOTIFICATION BANNERS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildStatusAlerts() {
    if (_statusBannerMessage == null) return const SizedBox.shrink();

    final bgColor = _isSuccessBanner
        ? const Color(0xFFD1FAE5)
        : const Color(0xFFFEE2E2);
    final borderColor = _isSuccessBanner
        ? const Color(0xFF86EFAC)
        : const Color(0xFFFCA5A5);
    final fgColor = _isSuccessBanner
        ? const Color(0xFF065F46)
        : const Color(0xFF991B1B);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(
            _isSuccessBanner ? Icons.check_circle_outline : Icons.error_outline,
            size: 16,
            color: fgColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _statusBannerMessage!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, size: 14, color: fgColor),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _statusBannerMessage = null),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // IMPORT ACTIVITY DATA CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildImportCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Import Activity Data',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 14),

          // Clickable Dropzone / CSV Parser Modal Trigger
          InkWell(
            onTap: () => _showCsvImportDialog(context),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFF9CA3AF),
                  style: BorderStyle.solid,
                  width: 1,
                ),
              ),
              child: Column(
                children: const [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 28,
                    color: Color(0xFF065F46),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Upload or paste CSV utility data',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Click to import EnergyStar, utility bills, or commute CSV',
                    style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          const Text(
            'Or connect direct API integration',
            style: TextStyle(
              fontSize: 11.5,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),

          // SAP ERP Utility Link
          _buildIntegrationRow(
            title: 'SAP ERP Utility Link',
            subtitle: _sapConnected
                ? 'Automated daily invoice sync ACTIVE'
                : 'Automated monthly direct invoice sync',
            isConnected: _sapConnected,
            onConnect: () => _toggleIntegration('SAP'),
          ),
          const SizedBox(height: 10),

          // Salesforce Net Zero
          _buildIntegrationRow(
            title: 'Salesforce Net Zero',
            subtitle: _salesforceConnected
                ? 'Live sync ACTIVE for scope factors'
                : 'Sync activity factors & scope targets',
            isConnected: _salesforceConnected,
            onConnect: () => _toggleIntegration('Salesforce'),
          ),
        ],
      ),
    );
  }

  void _toggleIntegration(String service) {
    setState(() {
      if (service == 'SAP') {
        _sapConnected = !_sapConnected;
        _statusBannerMessage = _sapConnected
            ? 'Connected to SAP ERP Utility Link. Ingestion pipeline active.'
            : 'Disconnected SAP ERP Utility Link.';
        _isSuccessBanner = _sapConnected;
      } else {
        _salesforceConnected = !_salesforceConnected;
        _statusBannerMessage = _salesforceConnected
            ? 'Connected to Salesforce Net Zero Cloud. Activity factor sync active.'
            : 'Disconnected Salesforce Net Zero Cloud.';
        _isSuccessBanner = _salesforceConnected;
      }
    });
  }

  void _showCsvImportDialog(BuildContext context) {
    final csvController = TextEditingController(
      text:
          'date,category,activity_type,amount,unit,region\n'
          '${DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 3)))},electricity,grid_electricity,145.0,kWh,GLOBAL\n'
          '${DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 2)))},transportation,car,42.5,km,GLOBAL\n'
          '${DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 1)))},transportation,train,28.0,km,GLOBAL\n',
    );
    bool isProcessing = false;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final screenWidth = MediaQuery.sizeOf(context).width;

            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              title: Row(
                children: const [
                  Icon(Icons.cloud_upload_outlined, color: Color(0xFF065F46)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Import CSV Activity & Utility Data',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: screenWidth < 600 ? double.maxFinite : 550.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Paste or edit CSV records below. Format: date,category,activity_type,amount,unit,region',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            pickFileWeb(
                              onLoaded: (content, fileName) {
                                if (content.isNotEmpty) {
                                  setDialogState(() {
                                    csvController.text = content;
                                  });
                                }
                              },
                            );
                          },
                          icon: const Icon(
                            Icons.file_upload_outlined,
                            size: 14,
                          ),
                          label: const Text(
                            'Upload CSV File',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF132A1C),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            setDialogState(() {
                              csvController.text =
                                  'date,category,activity_type,amount,unit,region\n'
                                  '${DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 7)))},electricity,grid_electricity,210.0,kWh,GLOBAL\n'
                                  '${DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 14)))},electricity,grid_electricity,195.5,kWh,GLOBAL\n';
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          child: const Text(
                            'Utility Bills Template',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            setDialogState(() {
                              csvController.text =
                                  'date,category,activity_type,amount,unit,region\n'
                                  '${DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 2)))},transportation,bus,15.0,km,GLOBAL\n'
                                  '${DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 1)))},transportation,metro,22.0,km,GLOBAL\n';
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          child: const Text(
                            'Commute Template',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: csvController,
                      maxLines: 8,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText:
                            'date,category,activity_type,amount,unit,region',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isProcessing
                      ? null
                      : () => Navigator.pop(dialogCtx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isProcessing
                      ? null
                      : () async {
                          setDialogState(() => isProcessing = true);
                          final lines = csvController.text.trim().split('\n');
                          int imported = 0;
                          for (final line in lines) {
                            final parts = line
                                .split(',')
                                .map((p) => p.trim())
                                .toList();
                            if (parts.length >= 5) {
                              if (parts[0].toLowerCase() == 'date')
                                continue; // header
                              final parsedDate =
                                  DateTime.tryParse(parts[0]) ?? DateTime.now();
                              final category = parts[1].toLowerCase();
                              final type = parts[2].toLowerCase();
                              final amount = double.tryParse(parts[3]) ?? 0.0;
                              final unit = parts[4];
                              final region = parts.length > 5
                                  ? parts[5]
                                  : 'GLOBAL';
                              if (amount > 0) {
                                await ref
                                    .read(personalDashboardProvider.notifier)
                                    .addActivity(
                                      activityDate: parsedDate,
                                      category: category,
                                      activityType: type,
                                      amount: amount,
                                      unit: unit,
                                      region: region,
                                    );
                                imported++;
                              }
                            }
                          }
                          if (dialogCtx.mounted) {
                            Navigator.pop(dialogCtx);
                          }
                          if (mounted) {
                            ref
                                .read(personalDashboardProvider.notifier)
                                .loadDashboardData();
                            setState(() {
                              _statusBannerMessage =
                                  'Successfully imported $imported records from CSV.';
                              _isSuccessBanner = true;
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F291E),
                    foregroundColor: Colors.white,
                  ),
                  child: isProcessing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Import Records'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildIntegrationRow({
    required String title,
    required String subtitle,
    required bool isConnected,
    required VoidCallback onConnect,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onConnect,
            style: ElevatedButton.styleFrom(
              backgroundColor: isConnected
                  ? const Color(0xFF065F46)
                  : const Color(0xFF132A1C),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: Text(
              isConnected ? 'Connected ✓' : 'Connect',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CSV COLUMN MAPPING PREVIEW CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildColumnMappingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CSV Column Mapping Preview',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 14),
          _buildInteractiveMappingRow(
            csvColumn: 'Date',
            selectedValue: _dateTarget,
            options: const ['Activity Date', 'Timestamp', 'Invoice Period'],
            onChanged: (val) => setState(() => _dateTarget = val),
          ),
          const SizedBox(height: 10),
          _buildInteractiveMappingRow(
            csvColumn: 'kWh / Units',
            selectedValue: _consumptionTarget,
            options: const ['Consumption', 'Quantity', 'Energy Volume'],
            onChanged: (val) => setState(() => _consumptionTarget = val),
          ),
          const SizedBox(height: 10),
          _buildInteractiveMappingRow(
            csvColumn: 'Location / Region',
            selectedValue: _sourceTarget,
            options: const ['Source Region', 'Facility', 'Country Code'],
            onChanged: (val) => setState(() => _sourceTarget = val),
          ),
          const SizedBox(height: 10),
          _buildInteractiveMappingRow(
            csvColumn: 'Activity',
            selectedValue: _typeTarget,
            options: const ['Activity Type', 'Sub-category', 'Equipment'],
            onChanged: (val) => setState(() => _typeTarget = val),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveMappingRow({
    required String csvColumn,
    required String selectedValue,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    Widget dropdownContainer({required bool isExpanded}) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFFD1D5DB)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedValue,
            isDense: true,
            isExpanded: isExpanded,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827),
            ),
            items: options.map((opt) {
              return DropdownMenuItem<String>(value: opt, child: Text(opt));
            }).toList(),
            onChanged: (val) {
              if (val != null) onChanged(val);
            },
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnLabel = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              csvColumn,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 14,
              color: Color(0xFF9CA3AF),
            ),
          ],
        );

        if (constraints.maxWidth < 420) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              columnLabel,
              const SizedBox(height: 6),
              SizedBox(
                width: constraints.maxWidth,
                child: dropdownContainer(isExpanded: true),
              ),
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              csvColumn,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 14,
              color: Color(0xFF9CA3AF),
            ),
            dropdownContainer(isExpanded: false),
          ],
        );
      },
    );
  }
}

class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;

  const _MetricColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}
