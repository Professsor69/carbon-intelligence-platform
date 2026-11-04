import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../providers/sample_dataset_provider.dart';

/// Activity & Sources tab exactly matching Screenshot 2:
/// - Sub-tabs: Electricity, Natural Gas, Fleet, Business Travel, Procurement, Waste, Logistics
/// - Left: Total Consumption (8,420 MWh), Total Emissions (4,120 tCO₂e), Active Sources (12 Sources)
/// - Electricity Meter Sources table with active/inactive status badges & "+ Add Source"
/// - Right: Success & Validation notification banners
/// - Drag-and-drop CSV utility bills box
/// - Direct API integration buttons (SAP ERP Utility Link, Salesforce Net Zero)
/// - CSV Column Mapping Preview dropdown selectors
class ActivitySourcesTabView extends ConsumerStatefulWidget {
  const ActivitySourcesTabView({super.key});

  @override
  ConsumerState<ActivitySourcesTabView> createState() => _ActivitySourcesTabViewState();
}

class _ActivitySourcesTabViewState extends ConsumerState<ActivitySourcesTabView> {
  String _activeSubTab = 'Electricity';

  final List<String> _subTabs = [
    'Electricity',
    'Natural Gas',
    'Fleet',
    'Business Travel',
    'Procurement',
    'Waste',
    'Logistics',
  ];

  @override
  Widget build(BuildContext context) {
    final hasSampleData = ref.watch(sampleDatasetProvider);
    final isDesktop = context.isDesktop;

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = constraints.maxWidth > 1200
            ? 1200.0
            : (constraints.maxWidth - (isDesktop ? 64 : 32)).clamp(300.0, 1200.0);

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 32 : 16,
            vertical: 24,
          ),
          child: Center(
            child: SizedBox(
              width: contentWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Title & Subtitle Row ───────────────────────────────────
                  LayoutBuilder(
                    builder: (context, headerConstraints) {
                      final isNarrow = headerConstraints.maxWidth < 650;
                      final sampleBtn = (!hasSampleData)
                          ? ElevatedButton.icon(
                              onPressed: () {
                                ref.read(sampleDatasetProvider.notifier).loadSampleData();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Loaded Acme Corp sample dataset!'),
                                    backgroundColor: Color(0xFF0F291E),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.auto_awesome, size: 15, color: Color(0xFF0F291E)),
                              label: const Text(
                                'Load Sample Sources',
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0F291E)),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF86EFAC),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                            )
                          : null;

                      if (isNarrow) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Activity & Sources',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Manage emission sources and import utility and supply-chain activity data.',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            if (sampleBtn != null) ...[
                              const SizedBox(height: 12),
                              sampleBtn,
                            ],
                          ],
                        );
                      }

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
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
                                  'Manage emission sources and import utility and supply-chain activity data.',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (sampleBtn != null) ...[
                            const SizedBox(width: 16),
                            sampleBtn,
                          ],
                        ],
                      );
                    },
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
                              _buildLeftMetricsCard(hasSampleData),
                              const SizedBox(height: 16),
                              _buildSourcesTableCard(hasSampleData),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Right Column (Import & Integrations)
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildStatusAlerts(hasSampleData),
                              if (hasSampleData) const SizedBox(height: 16),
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
                        _buildStatusAlerts(hasSampleData),
                        if (hasSampleData) const SizedBox(height: 16),
                        _buildLeftMetricsCard(hasSampleData),
                        const SizedBox(height: 16),
                        _buildSourcesTableCard(hasSampleData),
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
      },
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
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected ? const Color(0xFFD1D5DB) : Colors.transparent,
                  ),
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF111827) : const Color(0xFF6B7280),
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
  // METRICS SUMMARY CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildLeftMetricsCard(bool hasSampleData) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _MetricColumn(
            label: 'TOTAL CONSUMPTION',
            value: hasSampleData ? '8,420 MWh' : '0 MWh',
          ),
          _MetricColumn(
            label: 'TOTAL EMISSIONS',
            value: hasSampleData ? '4,120 tCO₂e' : '0.00 tCO₂e',
          ),
          _MetricColumn(
            label: 'ACTIVE SOURCES',
            value: hasSampleData ? '12 Sources' : '0 Sources',
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SOURCES TABLE CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildSourcesTableCard(bool hasSampleData) {
    final rows = [
      {'name': 'HQ Building', 'loc': 'London, UK', 'cons': '520,410 kWh', 'factor': '0.210', 'emissions': '109.3 tCO₂e', 'status': 'Active'},
      {'name': 'Manufacturing Plant A', 'loc': 'Munich, Germany', 'cons': '1,240,500 kWh', 'factor': '0.311', 'emissions': '385.8 tCO₂e', 'status': 'Active'},
      {'name': 'Data Center East', 'loc': 'Dublin, Ireland', 'cons': '890,200 kWh', 'factor': '0.198', 'emissions': '176.3 tCO₂e', 'status': 'Active'},
      {'name': 'Data Center West', 'loc': 'Frankfurt, Germany', 'cons': '910,400 kWh', 'factor': '0.311', 'emissions': '283.1 tCO₂e', 'status': 'Active'},
      {'name': 'Regional Office London', 'loc': 'London, UK', 'cons': '42,300 kWh', 'factor': '0.210', 'emissions': '8.9 tCO₂e', 'status': 'Active'},
      {'name': 'Regional Office Berlin', 'loc': 'Berlin, Germany', 'cons': '38,900 kWh', 'factor': '0.311', 'emissions': '12.1 tCO₂e', 'status': 'Inactive'},
    ];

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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$_activeSubTab Meter Sources',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Add Source modal for $_activeSubTab')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: const Text(
                    'Add Source',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          if (!hasSampleData)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 40, color: Color(0xFF9CA3AF)),
                  const SizedBox(height: 12),
                  const Text(
                    'No emission sources connected yet',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Add meter sources or load the Acme Corp sample dataset to view active metrics.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(sampleDatasetProvider.notifier).loadSampleData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Loaded Acme Corp sample dataset!')),
                      );
                    },
                    icon: const Icon(Icons.auto_awesome, size: 15, color: Color(0xFF0F291E)),
                    label: const Text(
                      'Load Sample Sources',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0F291E)),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF86EFAC),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            )
          else
            Table(
              columnWidths: const {
                0: FlexColumnWidth(3.6),
                1: FlexColumnWidth(2.4),
                2: FlexColumnWidth(1.4),
                3: FlexColumnWidth(2.2),
                4: FlexColumnWidth(1.4),
              },
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: Color(0xFFF9FAFB)),
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      child: Text('Source Name / Location', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      child: Text('Consumption', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      child: Text('Factor', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      child: Text('Emissions', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      child: Text('Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                    ),
                  ],
                ),
                ...rows.map((r) {
                  final isActive = r['status'] == 'Active';
                  return TableRow(
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r['name']!,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                            ),
                            Text(
                              r['loc']!,
                              style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        child: Text(
                          r['cons']!,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF374151)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        child: Text(
                          r['factor']!,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        child: Text(
                          r['emissions']!,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive ? const Color(0xFFD1FAE5) : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            r['status']!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isActive ? const Color(0xFF065F46) : const Color(0xFF6B7280),
                            ),
                          ),
                        ),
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

  // ───────────────────────────────────────────────────────────────────────────
  // STATUS NOTIFICATION BANNERS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildStatusAlerts(bool hasSampleData) {
    if (!hasSampleData) return const SizedBox.shrink();

    return Column(
      children: [
        // Success Green Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFD1FAE5),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFF86EFAC)),
          ),
          child: Row(
            children: const [
              Icon(Icons.check_circle_outline, size: 16, color: Color(0xFF065F46)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Successfully imported 142 records from electricity_q2.csv',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF065F46)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Validation Error Pink/Red Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFFCA5A5)),
          ),
          child: Row(
            children: const [
              Icon(Icons.error_outline, size: 16, color: Color(0xFF991B1B)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '3 records failed validation — missing location data',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF991B1B)),
                ),
              ),
            ],
          ),
        ),
      ],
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

          // Dashed Dropzone
          Container(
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
                Icon(Icons.cloud_upload_outlined, size: 28, color: Color(0xFF065F46)),
                SizedBox(height: 8),
                Text(
                  'Drag and drop CSV utility bills here',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                ),
                SizedBox(height: 4),
                Text(
                  'Supports EnergyStar, EDF, and standard CSV templates',
                  style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          const Text(
            'Or connect direct API integration',
            style: TextStyle(fontSize: 11.5, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),

          // SAP ERP Utility Link
          _buildIntegrationRow(
            title: 'SAP ERP Utility Link',
            subtitle: 'Automated monthly direct invoice sync',
            onConnect: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Connecting SAP ERP Utility Link...')),
              );
            },
          ),
          const SizedBox(height: 10),

          // Salesforce Net Zero
          _buildIntegrationRow(
            title: 'Salesforce Net Zero',
            subtitle: 'Sync activity factors & scope targets',
            onConnect: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Connecting Salesforce Net Zero Cloud...')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildIntegrationRow({
    required String title,
    required String subtitle,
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
                Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF111827)), overflow: TextOverflow.ellipsis),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onConnect,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF132A1C),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('Connect', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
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
        children: const [
          Text(
            'CSV Column Mapping Preview',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          SizedBox(height: 14),
          _MappingRow(csvColumn: 'Date', targetColumn: 'Activity Date'),
          SizedBox(height: 10),
          _MappingRow(csvColumn: 'kWh', targetColumn: 'Consumption'),
          SizedBox(height: 10),
          _MappingRow(csvColumn: 'Location', targetColumn: 'Source'),
        ],
      ),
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

class _MappingRow extends StatelessWidget {
  final String csvColumn;
  final String targetColumn;

  const _MappingRow({required this.csvColumn, required this.targetColumn});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          csvColumn,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
        ),
        const Icon(Icons.arrow_forward_rounded, size: 14, color: Color(0xFF9CA3AF)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFD1D5DB)),
          ),
          child: Row(
            children: [
              Text(
                targetColumn,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF111827)),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down, size: 14, color: Color(0xFF6B7280)),
            ],
          ),
        ),
      ],
    );
  }
}
