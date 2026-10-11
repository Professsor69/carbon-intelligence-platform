import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../providers/sample_dataset_provider.dart';

/// Scenarios tab exactly matching Screenshot 4:
/// - Header with Save Scenario & Compare Scenarios buttons
/// - Scenario tab pills: Baseline, Conservative, Recommended Scenario (active), Accelerated
/// - Left: Configurable Reduction Levers with interactive adoption sliders
/// - Right: Scenario Impact Summary (Total Reduction Modelled -5,900 tCO₂e, Cost $700,000, Payback 3.2 Years)
/// - Reductions Waterfall chart with horizontal proportional bars
class ScenariosTabView extends ConsumerStatefulWidget {
  const ScenariosTabView({super.key});

  @override
  ConsumerState<ScenariosTabView> createState() => _ScenariosTabViewState();
}

class _ScenariosTabViewState extends ConsumerState<ScenariosTabView> {
  String _activeScenario = 'Recommended Scenario';

  // Levers state
  double _renewableEnergy = 80;
  double _fleetElectrification = 60;
  double _energyEfficiency = 90;
  double _travelReduction = 50;
  double _supplierEngagement = 40;
  double _wasteDiversion = 70;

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
                  // ── Header Row (Title & Action Buttons) ────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Scenarios',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Model reduction pathways and compare strategies',
                            style: TextStyle(fontSize: 13.5, color: Color(0xFF6B7280)),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 10,
                        children: [
                          if (!hasSampleData)
                            ElevatedButton.icon(
                              onPressed: () {
                                ref.read(sampleDatasetProvider.notifier).loadSampleData();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Loaded Acme Corp scenarios!')),
                                );
                              },
                              icon: const Icon(Icons.auto_awesome, size: 15, color: Color(0xFF0F291E)),
                              label: const Text(
                                'Load Sample Scenarios',
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0F291E)),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF86EFAC),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                            ),
                          OutlinedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Scenario configuration saved.')),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              side: const BorderSide(color: Color(0xFFD1D5DB)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: const Text(
                              'Save Scenario',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Opening scenario comparison matrix...')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF132A1C),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: const Text(
                              'Compare Scenarios',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // ── Scenario Tabs Pills ────────────────────────────────────────
                  _buildScenarioTabs(),

                  const SizedBox(height: 20),

                  // ── Main Content Grid ──────────────────────────────────────────
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: _buildReductionLeversCard()),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              _buildImpactSummaryCard(hasSampleData),
                              const SizedBox(height: 16),
                              _buildWaterfallCard(hasSampleData),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildImpactSummaryCard(hasSampleData),
                        const SizedBox(height: 16),
                        _buildReductionLeversCard(),
                        const SizedBox(height: 16),
                        _buildWaterfallCard(hasSampleData),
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
  // SCENARIO TAB PILLS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildScenarioTabs() {
    final scenarios = [
      'Baseline',
      'Conservative',
      'Recommended Scenario',
      'Accelerated',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: scenarios.map((sc) {
          final isSelected = _activeScenario == sc;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _activeScenario = sc),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF132A1C) : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF132A1C) : const Color(0xFFD1D5DB),
                  ),
                ),
                child: Text(
                  sc,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF374151),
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
  // CONFIGURABLE REDUCTION LEVERS CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildReductionLeversCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Configurable Reduction Levers',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(3.0),
              1: FlexColumnWidth(2.5),
              2: FlexColumnWidth(1.2),
              3: FlexColumnWidth(1.8),
              4: FlexColumnWidth(1.5),
            },
            children: [
              TableRow(
                decoration: const BoxDecoration(color: Color(0xFFF9FAFB)),
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Text('Lever Name', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Text('Adoption Level', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Text('Start Yr', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Text('Est. Reduction', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Text('Annual Cost', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                  ),
                ],
              ),
              _buildLeverRow(
                name: 'Renewable Energy',
                level: _renewableEnergy,
                startYear: '2025',
                reduction: '-2,400 tCO₂e',
                cost: '\$180K',
                onChanged: (v) => setState(() => _renewableEnergy = v),
              ),
              _buildLeverRow(
                name: 'Fleet Electrification',
                level: _fleetElectrification,
                startYear: '2026',
                reduction: '-1,200 tCO₂e',
                cost: '\$320K',
                onChanged: (v) => setState(() => _fleetElectrification = v),
              ),
              _buildLeverRow(
                name: 'Energy Efficiency',
                level: _energyEfficiency,
                startYear: '2025',
                reduction: '-680 tCO₂e',
                cost: '\$95K',
                onChanged: (v) => setState(() => _energyEfficiency = v),
              ),
              _buildLeverRow(
                name: 'Travel Reduction',
                level: _travelReduction,
                startYear: '2025',
                reduction: '-420 tCO₂e',
                cost: '\$12K',
                onChanged: (v) => setState(() => _travelReduction = v),
              ),
              _buildLeverRow(
                name: 'Supplier Engagement',
                level: _supplierEngagement,
                startYear: '2027',
                reduction: '-890 tCO₂e',
                cost: '\$65K',
                onChanged: (v) => setState(() => _supplierEngagement = v),
              ),
              _buildLeverRow(
                name: 'Waste Diversion',
                level: _wasteDiversion,
                startYear: '2025',
                reduction: '-310 tCO₂e',
                cost: '\$28K',
                onChanged: (v) => setState(() => _wasteDiversion = v),
              ),
            ],
          ),
        ],
      ),
    );
  }

  TableRow _buildLeverRow({
    required String name,
    required double level,
    required String startYear,
    required String reduction,
    required String cost,
    required ValueChanged<double> onChanged,
  }) {
    return TableRow(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6)))),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF111827))),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${level.toInt()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF111827))),
              SliderTheme(
                data: SliderThemeData(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                  activeTrackColor: const Color(0xFF132A1C),
                  inactiveTrackColor: const Color(0xFFE5E7EB),
                  thumbColor: const Color(0xFF132A1C),
                ),
                child: Slider(
                  value: level,
                  min: 0,
                  max: 100,
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Text(startYear, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Text(reduction, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF059669))),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Text(cost, style: const TextStyle(fontSize: 12, color: Color(0xFF374151))),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SCENARIO IMPACT SUMMARY CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildImpactSummaryCard(bool hasSampleData) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Scenario Impact Summary',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: hasSampleData ? const Color(0xFFD1FAE5) : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  hasSampleData ? 'Target Achieved' : 'Not Modelled',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: hasSampleData ? const Color(0xFF065F46) : const Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: _SummaryMetricCol(
                  label: 'TOTAL REDUCTION MODELLED',
                  value: hasSampleData ? '-5,900\ntCO₂e\n(-42.2%)' : '0\ntCO₂e\n(0.0%)',
                  valueColor: hasSampleData ? const Color(0xFF059669) : const Color(0xFF111827),
                ),
              ),
              Expanded(
                flex: 3,
                child: _SummaryMetricCol(
                  label: 'TOTAL ANNUAL CAPITAL COST',
                  value: hasSampleData ? '\$700,000' : '\$0',
                ),
              ),
              Expanded(
                flex: 3,
                child: _SummaryMetricCol(
                  label: 'ESTIMATED PAYBACK PERIOD',
                  value: hasSampleData ? '3.2 Years' : '--',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // REDUCTIONS WATERFALL CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildWaterfallCard(bool hasSampleData) {
    final waterfallItems = [
      {'label': 'Baseline 2019', 'val': 13980, 'color': const Color(0xFF111827), 'isReduction': false},
      {'label': 'Renewable Energy', 'val': -2400, 'color': const Color(0xFF10B981), 'isReduction': true},
      {'label': 'Fleet Electrification', 'val': -1200, 'color': const Color(0xFF10B981), 'isReduction': true},
      {'label': 'Energy Efficiency', 'val': -680, 'color': const Color(0xFF10B981), 'isReduction': true},
      {'label': 'Travel Reduction', 'val': -420, 'color': const Color(0xFF10B981), 'isReduction': true},
      {'label': 'Supplier Engagement', 'val': -890, 'color': const Color(0xFF10B981), 'isReduction': true},
      {'label': 'Waste Diversion', 'val': -310, 'color': const Color(0xFF10B981), 'isReduction': true},
      {'label': 'Projected Total', 'val': 8080, 'color': const Color(0xFF132A1C), 'isReduction': false},
    ];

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
            'Reductions Waterfall (tCO₂e)',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 16),
          if (!hasSampleData)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              child: Center(
                child: Column(
                  children: const [
                    Icon(Icons.waterfall_chart_rounded, size: 40, color: Color(0xFF9CA3AF)),
                    SizedBox(height: 10),
                    Text(
                      'No reduction waterfall modeled yet',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Adjust levers or load sample data to simulate decarbonisation.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
            )
          else
            ...waterfallItems.map((item) {
              final val = item['val'] as int;
              final absVal = val.abs();
              final pct = (absVal / 13980).clamp(0.02, 1.0);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 130,
                      child: Text(
                        item['label'] as String,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF4B5563), fontWeight: FontWeight.w500),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: Container(
                          height: 14,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: pct,
                            child: Container(color: item['color'] as Color),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 48,
                      child: Text(
                        val > 0 && item['isReduction'] == false ? '$val' : '$val',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: val < 0 ? const Color(0xFF059669) : const Color(0xFF111827),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _SummaryMetricCol extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryMetricCol({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFF6B7280), letterSpacing: 0.2),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: valueColor ?? const Color(0xFF111827),
            height: 1.15,
          ),
        ),
      ],
    );
  }
}
