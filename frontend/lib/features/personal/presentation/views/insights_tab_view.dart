import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../providers/sample_dataset_provider.dart';

/// Insights tab exactly matching Screenshot 5:
/// - Header: "Insights" + "AI-powered carbon intelligence and reduction recommendations"
/// - Emissions Hotspots (HQ Building HVAC, Manufacturing Plant A, Data Center East)
/// - Recommended Opportunities (2x2 grid with "Add to Scenario" buttons & ROI)
/// - Key Trend Indicators (Energy Intensity, Travel Emissions, Waste Diversion Rate)
/// - Right: Critical Alerts & Risks (Scope 2 Target at Risk, Scope 3 Procurement Spike)
/// - Right: Evidence & Methodology details
class InsightsTabView extends ConsumerWidget {
  const InsightsTabView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  // ── Header Row ─────────────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Insights',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'AI-powered carbon intelligence and reduction recommendations',
                            style: TextStyle(fontSize: 13.5, color: Color(0xFF6B7280)),
                          ),
                        ],
                      ),
                      if (!hasSampleData)
                        ElevatedButton.icon(
                          onPressed: () {
                            ref.read(sampleDatasetProvider.notifier).loadSampleData();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Loaded Acme Corp AI insights!')),
                            );
                          },
                          icon: const Icon(Icons.auto_awesome, size: 15, color: Color(0xFF0F291E)),
                          label: const Text(
                            'Load Sample Insights',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0F291E)),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF86EFAC),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Main Content Grid ──────────────────────────────────────────
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column (Hotspots, Opportunities, Trends)
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHotspotsSection(context, ref, hasSampleData),
                              const SizedBox(height: 20),
                              _buildOpportunitiesSection(context, hasSampleData),
                              const SizedBox(height: 20),
                              _buildKeyTrendsSection(hasSampleData),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Right Column (Alerts & Evidence)
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildCriticalAlertsCard(hasSampleData),
                              const SizedBox(height: 16),
                              _buildEvidenceMethodologyCard(),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildCriticalAlertsCard(hasSampleData),
                        const SizedBox(height: 16),
                        _buildHotspotsSection(context, ref, hasSampleData),
                        const SizedBox(height: 20),
                        _buildOpportunitiesSection(context, hasSampleData),
                        const SizedBox(height: 20),
                        _buildKeyTrendsSection(hasSampleData),
                        const SizedBox(height: 20),
                        _buildEvidenceMethodologyCard(),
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
  // 1. EMISSIONS HOTSPOTS SECTION
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildHotspotsSection(BuildContext context, WidgetRef ref, bool hasSampleData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Emissions Hotspots',
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
        ),
        const SizedBox(height: 12),
        if (!hasSampleData)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Center(
              child: Column(
                children: [
                  const Icon(Icons.radar_outlined, size: 40, color: Color(0xFF9CA3AF)),
                  const SizedBox(height: 12),
                  const Text(
                    'No carbon hotspots detected yet',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Connect activity sources or load sample data to trigger AI diagnostic scans.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(sampleDatasetProvider.notifier).loadSampleData();
                    },
                    icon: const Icon(Icons.auto_awesome, size: 14, color: Color(0xFF0F291E)),
                    label: const Text(
                      'Load Sample Hotspots',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0F291E)),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF86EFAC),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (ctx, constraints) {
              final isNarrow = constraints.maxWidth < 700;
              final items = const [
                _HotspotCard(
                  title: 'HQ Building HVAC',
                  badgeText: 'Trending Up (+4.2%)',
                  badgeBg: Color(0xFFFEE2E2),
                  badgeColor: Color(0xFF991B1B),
                  value: '2,340 tCO₂e',
                  subtitle: '18.2% of total',
                ),
                _HotspotCard(
                  title: 'Manufacturing Plant A',
                  badgeText: 'Stable (0.0%)',
                  badgeBg: Color(0xFFF3F4F6),
                  badgeColor: Color(0xFF4B5563),
                  value: '1,890 tCO₂e',
                  subtitle: '14.7% of total',
                ),
                _HotspotCard(
                  title: 'Data Center East',
                  badgeText: 'Trending Down (-2.1%)',
                  badgeBg: Color(0xFFD1FAE5),
                  badgeColor: Color(0xFF065F46),
                  value: '1,456 tCO₂e',
                  subtitle: '11.3% of total',
                ),
              ];

              if (isNarrow) {
                return Column(
                  children: items
                      .map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: item,
                          ))
                      .toList(),
                );
              }

              return Row(
                children: [
                  Expanded(child: items[0]),
                  const SizedBox(width: 10),
                  Expanded(child: items[1]),
                  const SizedBox(width: 10),
                  Expanded(child: items[2]),
                ],
              );
            },
          ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 2. RECOMMENDED OPPORTUNITIES SECTION (2x2 Grid)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildOpportunitiesSection(BuildContext context, bool hasSampleData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recommended Opportunities',
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
        ),
        const SizedBox(height: 12),
        if (!hasSampleData)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: const Center(
              child: Text(
                'No reduction recommendations generated yet.',
                style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (ctx, constraints) {
              final isNarrow = constraints.maxWidth < 550;

              final card1 = _OpportunityCard(
                title: 'Switch to 100% renewable electricity',
                badgeText: 'High Conf.',
                badgeColor: const Color(0xFF065F46),
                badgeBg: const Color(0xFFD1FAE5),
                reduction: '-2,400 tCO₂e',
                roi: 'ROI: 2.1 Years',
                onAdd: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added renewable electricity to scenario.')),
                  );
                },
              );

              final card2 = _OpportunityCard(
                title: 'Implement EV charging infrastructure',
                badgeText: 'Medium Conf.',
                badgeColor: const Color(0xFF92400E),
                badgeBg: const Color(0xFFFEF3C7),
                reduction: '-1,200 tCO₂e',
                roi: 'ROI: 4.5 Years',
                onAdd: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added EV infrastructure to scenario.')),
                  );
                },
              );

              final card3 = _OpportunityCard(
                title: 'Upgrade building management systems',
                badgeText: 'High Conf.',
                badgeColor: const Color(0xFF065F46),
                badgeBg: const Color(0xFFD1FAE5),
                reduction: '-680 tCO₂e',
                roi: 'ROI: 1.8 Years',
                onAdd: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added building management systems to scenario.')),
                  );
                },
              );

              final card4 = _OpportunityCard(
                title: 'Remote work policy expansion',
                badgeText: 'High Conf.',
                badgeColor: const Color(0xFF065F46),
                badgeBg: const Color(0xFFD1FAE5),
                reduction: '-420 tCO₂e',
                roi: 'ROI: Immediate',
                onAdd: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added remote work policy to scenario.')),
                  );
                },
              );

              if (isNarrow) {
                return Column(
                  children: [
                    card1,
                    const SizedBox(height: 10),
                    card2,
                    const SizedBox(height: 10),
                    card3,
                    const SizedBox(height: 10),
                    card4,
                  ],
                );
              }

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: card1),
                      const SizedBox(width: 12),
                      Expanded(child: card2),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: card3),
                      const SizedBox(width: 12),
                      Expanded(child: card4),
                    ],
                  ),
                ],
              );
            },
          ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 3. KEY TREND INDICATORS SECTION
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildKeyTrendsSection(bool hasSampleData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Key Trend Indicators',
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (ctx, constraints) {
            final isNarrow = constraints.maxWidth < 700;
            final items = [
              _TrendCard(
                label: 'Energy Intensity (MWh/sqm)',
                value: hasSampleData ? '0.14' : '--',
                badgeText: hasSampleData ? '-4.2% YoY' : 'N/A',
                badgeColor: hasSampleData ? const Color(0xFF065F46) : const Color(0xFF6B7280),
                badgeBg: hasSampleData ? const Color(0xFFD1FAE5) : const Color(0xFFF3F4F6),
              ),
              _TrendCard(
                label: 'Travel Emissions / Employee',
                value: hasSampleData ? '1.2 t' : '--',
                badgeText: hasSampleData ? '0.0% YoY' : 'N/A',
                badgeColor: const Color(0xFF4B5563),
                badgeBg: const Color(0xFFF3F4F6),
              ),
              _TrendCard(
                label: 'Waste Diversion Rate',
                value: hasSampleData ? '74%' : '--',
                badgeText: hasSampleData ? '+6.8% YoY' : 'N/A',
                badgeColor: hasSampleData ? const Color(0xFF065F46) : const Color(0xFF6B7280),
                badgeBg: hasSampleData ? const Color(0xFFD1FAE5) : const Color(0xFFF3F4F6),
              ),
            ];

            if (isNarrow) {
              return Column(
                children: items
                    .map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: item,
                        ))
                    .toList(),
              );
            }

            return Row(
              children: [
                Expanded(child: items[0]),
                const SizedBox(width: 10),
                Expanded(child: items[1]),
                const SizedBox(width: 10),
                Expanded(child: items[2]),
              ],
            );
          },
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 4. CRITICAL ALERTS & RISKS CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildCriticalAlertsCard(bool hasSampleData) {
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
            'Critical Alerts & Risks',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 14),

          if (!hasSampleData)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.check_circle_outline, size: 16, color: Color(0xFF16A34A)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '0 active risk alerts. System healthy.',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF166534)),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            // Alert 1 (Scope 2 Target at Risk)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFB91C1C)),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Scope 2 Target at Risk',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFFB91C1C)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Current trajectory misses 2030 target by 8.4%. Immediate procurement of certified REGOs is recommended.',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF7F1D1D), height: 1.35),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Alert 2 (Scope 3 Procurement Spike)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFCD34D)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFB45309)),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Scope 3 Procurement Spike',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFFB45309)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Purchased goods category has increased by 12% YoY. Action: Prioritise supplier engagement campaign.',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF78350F), height: 1.35),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 5. EVIDENCE & METHODOLOGY CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildEvidenceMethodologyCard() {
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
            'Evidence & Methodology',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
          ),
          SizedBox(height: 8),
          Text(
            'Recommendations and savings projections are modeled using:',
            style: TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
          ),
          SizedBox(height: 14),
          _MethodologyBullet('12 Months of actual energy consumption data'),
          SizedBox(height: 8),
          _MethodologyBullet('Regional grid emission factors (DEFRA & IEA)'),
          SizedBox(height: 8),
          _MethodologyBullet('Validated performance benchmarks from 847 peers'),
          SizedBox(height: 8),
          _MethodologyBullet('Local commercial tariff projections for 2026'),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// COMPONENT WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _HotspotCard extends StatelessWidget {
  final String title;
  final String badgeText;
  final Color badgeBg;
  final Color badgeColor;
  final String value;
  final String subtitle;

  const _HotspotCard({
    required this.title,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeColor,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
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
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(3)),
                child: Text(
                  badgeText,
                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: badgeColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827), letterSpacing: -0.3),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }
}

class _OpportunityCard extends StatelessWidget {
  final String title;
  final String badgeText;
  final Color badgeColor;
  final Color badgeBg;
  final String reduction;
  final String roi;
  final VoidCallback onAdd;

  const _OpportunityCard({
    required this.title,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeBg,
    required this.reduction,
    required this.roi,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(3)),
                child: Text(
                  badgeText,
                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: badgeColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  reduction,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827), letterSpacing: -0.3),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  roi,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF132A1C),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 8),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: const Text('Add to Scenario', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  final String label;
  final String value;
  final String badgeText;
  final Color badgeColor;
  final Color badgeBg;

  const _TrendCard({
    required this.label,
    required this.value,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(3)),
                child: Text(
                  badgeText,
                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: badgeColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MethodologyBullet extends StatelessWidget {
  final String text;

  const _MethodologyBullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          width: 4,
          height: 4,
          decoration: const BoxDecoration(
            color: Color(0xFF6B7280),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF374151), height: 1.3),
          ),
        ),
      ],
    );
  }
}
