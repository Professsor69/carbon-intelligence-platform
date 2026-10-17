import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../providers/sample_dataset_provider.dart';

/// Targets tab exactly matching Screenshot 3:
/// - Header with Edit Targets & Download Target Report buttons
/// - Baseline Configuration (2019, 13,980 tCO₂e, 2030, -42.0%, SBTi Aligned)
/// - Current vs Target Progress (12,847 tCO₂e, 8,108 tCO₂e, 4,739 tCO₂e, 4.3 Years)
/// - Trajectory & Forecast chart (Actual, Projected, Target lines)
/// - Scope 1 (-50.0% On Track), Scope 2 (-45.0% At Risk), Scope 3 (-30.0% Behind)
/// - Milestones & Decarbonisation Roadmap timeline
class TargetsTabView extends ConsumerWidget {
  const TargetsTabView({super.key});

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
                  // ── Header Row (Title & Action Buttons) ────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Targets',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Set and track your decarbonisation goals',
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
                                  const SnackBar(content: Text('Loaded Acme Corp targets!')),
                                );
                              },
                              icon: const Icon(Icons.auto_awesome, size: 15, color: Color(0xFF0F291E)),
                              label: const Text(
                                'Load Sample Targets',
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
                                const SnackBar(content: Text('Edit Targets modal opened.')),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              side: const BorderSide(color: Color(0xFFD1D5DB)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: const Text(
                              'Edit Targets',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Downloading Target Report PDF...')),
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
                              'Download Target Report',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Top 2 Configuration & Progress Cards ───────────────────────
                  if (isDesktop)
                    Row(
                      children: [
                        Expanded(child: _buildBaselineConfigCard(hasSampleData)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildCurrentVsTargetCard(hasSampleData)),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildBaselineConfigCard(hasSampleData),
                        const SizedBox(height: 16),
                        _buildCurrentVsTargetCard(hasSampleData),
                      ],
                    ),

                  const SizedBox(height: 20),

                  // ── Main Content Grid (Trajectory & Roadmap) ───────────────────
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: _buildTrajectoryCard(ref, hasSampleData)),
                        const SizedBox(width: 20),
                        Expanded(flex: 4, child: _buildRoadmapCard(hasSampleData)),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildTrajectoryCard(ref, hasSampleData),
                        const SizedBox(height: 20),
                        _buildRoadmapCard(hasSampleData),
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
  // BASELINE CONFIGURATION CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildBaselineConfigCard(bool hasSampleData) {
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
              const Text(
                'Baseline Configuration',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: hasSampleData ? const Color(0xFFD1FAE5) : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  hasSampleData ? 'SBTi Aligned' : 'Not Configured',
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
            children: [
              Expanded(
                child: _TargetMetricItem(
                  label: 'BASELINE YEAR',
                  value: hasSampleData ? '2019' : 'Not Set',
                ),
              ),
              Expanded(
                child: _TargetMetricItem(
                  label: 'BASELINE EMISSIONS',
                  value: hasSampleData ? '13,980\ntCO₂e' : '0\ntCO₂e',
                ),
              ),
              Expanded(
                child: _TargetMetricItem(
                  label: 'TARGET YEAR',
                  value: hasSampleData ? '2030' : '--',
                ),
              ),
              Expanded(
                child: _TargetMetricItem(
                  label: 'REDUCTION TARGET',
                  value: hasSampleData ? '-42.0%' : '0.0%',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CURRENT VS TARGET PROGRESS CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildCurrentVsTargetCard(bool hasSampleData) {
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
            'Current vs Target Progress',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _TargetMetricItem(
                  label: 'CURRENT (2025)',
                  value: hasSampleData ? '12,847\ntCO₂e' : '0\ntCO₂e',
                ),
              ),
              Expanded(
                child: _TargetMetricItem(
                  label: '2030 TARGET',
                  value: hasSampleData ? '8,108\ntCO₂e' : '0\ntCO₂e',
                ),
              ),
              Expanded(
                child: _TargetMetricItem(
                  label: 'REMAINING REDUCTION',
                  value: hasSampleData ? '4,739\ntCO₂e' : '0\ntCO₂e',
                  valueColor: hasSampleData ? const Color(0xFFDC2626) : const Color(0xFF111827),
                ),
              ),
              Expanded(
                child: _TargetMetricItem(
                  label: 'TIME REMAINING',
                  value: hasSampleData ? '4.3\nYears' : '--',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // TRAJECTORY & FORECAST CARD
  // ───────────────────────────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────
  // TRAJECTORY & FORECAST CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildTrajectoryCard(WidgetRef ref, bool hasSampleData) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Trajectory & Forecast (tCO₂e)',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: const [
                  _TrajectoryLegend(label: 'Actual Emissions', isDashed: false, color: Color(0xFF111827)),
                  _TrajectoryLegend(label: 'Projected Pathway', isDashed: true, color: Color(0xFF6B7280)),
                  _TrajectoryLegend(label: 'Target Track', isDashed: false, color: Color(0xFF10B981)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (!hasSampleData)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
              child: Column(
                children: [
                  const Icon(Icons.show_chart_rounded, size: 44, color: Color(0xFF9CA3AF)),
                  const SizedBox(height: 12),
                  const Text(
                    'No decarbonisation trajectory modeled yet',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Establish a baseline or load sample targets to view 2030 trajectory forecasts.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(sampleDatasetProvider.notifier).loadSampleData();
                    },
                    icon: const Icon(Icons.auto_awesome, size: 15, color: Color(0xFF0F291E)),
                    label: const Text(
                      'Load Sample Targets',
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
          else ...[
            // Custom Line Canvas
            SizedBox(
              height: 180,
              child: CustomPaint(
                painter: _TrajectoryChartPainter(),
              ),
            ),

            const SizedBox(height: 20),

            // Scope Targets Row (3 Mini Cards)
            Row(
              children: [
                Expanded(
                  child: _buildScopeTargetMiniCard(
                    title: 'Scope 1 Target',
                    badge: 'On Track',
                    badgeColor: const Color(0xFF065F46),
                    badgeBg: const Color(0xFFD1FAE5),
                    targetValue: '-50.0%',
                    subtext: '-22.4% achieved',
                    progress: 0.448,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildScopeTargetMiniCard(
                    title: 'Scope 2 Target',
                    badge: 'At Risk',
                    badgeColor: const Color(0xFF92400E),
                    badgeBg: const Color(0xFFFEF3C7),
                    targetValue: '-45.0%',
                    subtext: '-18.1% achieved',
                    progress: 0.402,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildScopeTargetMiniCard(
                    title: 'Scope 3 Target',
                    badge: 'Behind',
                    badgeColor: const Color(0xFF991B1B),
                    badgeBg: const Color(0xFFFEE2E2),
                    targetValue: '-30.0%',
                    subtext: '-12.6% achieved',
                    progress: 0.42,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScopeTargetMiniCard({
    required String title,
    required String badge,
    required Color badgeColor,
    required Color badgeBg,
    required String targetValue,
    required String subtext,
    required double progress,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(title, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF374151)), overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(4)),
                child: Text(badge, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: badgeColor)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  targetValue,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  subtext,
                  style: const TextStyle(fontSize: 9.5, color: Color(0xFF6B7280)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: const Color(0xFFE5E7EB),
              color: const Color(0xFF132A1C),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // MILESTONES & ROADMAP CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildRoadmapCard(bool hasSampleData) {
    final milestones = [
      {
        'year': '2022',
        'title': 'Completed energy audit',
        'desc': 'Detailed facilities and HVAC assessment across HQ.',
        'status': 'done',
      },
      {
        'year': '2023',
        'title': 'Renewable electricity procurement',
        'desc': '100% green tariff secured for UK and German locations.',
        'status': 'done',
      },
      {
        'year': '2024',
        'title': 'Fleet electrification phase 1',
        'desc': 'Transitioning 40% of standard logistics fleet to EV.',
        'status': 'current',
      },
      {
        'year': '2026',
        'title': 'Supply chain engagement program',
        'desc': 'Onboarding critical Scope 3 category suppliers.',
        'status': 'pending',
      },
      {
        'year': '2028',
        'title': 'Net zero operations',
        'desc': 'Total elimination of direct Scope 1 operational fuels.',
        'status': 'pending',
      },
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
            'Milestones & Decarbonisation Roadmap',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 20),
          if (!hasSampleData)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Text(
                  'No roadmap milestones configured yet.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                ),
              ),
            )
          else
            ...milestones.map((m) => _buildRoadmapItem(m)),
        ],
      ),
    );
  }

  Widget _buildRoadmapItem(Map<String, String> m) {
    Widget icon;
    if (m['status'] == 'done') {
      icon = Container(
        width: 16,
        height: 16,
        decoration: const BoxDecoration(
          color: Color(0xFFD1FAE5),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 10, color: Color(0xFF065F46)),
      );
    } else if (m['status'] == 'current') {
      icon = Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: const Color(0xFFDBEAFE),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF2563EB), width: 1.5),
        ),
        child: Center(
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF2563EB),
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    } else {
      icon = Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF9CA3AF), width: 1.5),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(width: 12),
          Text(
            m['year']!,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m['title']!,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                ),
                const SizedBox(height: 2),
                Text(
                  m['desc']!,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetMetricItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _TargetMetricItem({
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
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF6B7280), letterSpacing: 0.3),
        ),
        const SizedBox(height: 4),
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

class _TrajectoryLegend extends StatelessWidget {
  final String label;
  final bool isDashed;
  final Color color;

  const _TrajectoryLegend({
    required this.label,
    required this.isDashed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 2,
          color: color,
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 10.5, color: Color(0xFF6B7280), fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _TrajectoryChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFF3F4F6)
      ..strokeWidth = 1;

    // Draw horizontal grid lines
    for (int i = 0; i < 4; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Actual Line (2019 to 2025)
    final actualPaint = Paint()
      ..color = const Color(0xFF111827)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    final actualPath = Path();
    actualPath.moveTo(0, size.height * 0.15); // 13980
    actualPath.lineTo(size.width * 0.18, size.height * 0.22);
    actualPath.lineTo(size.width * 0.36, size.height * 0.25);
    actualPath.lineTo(size.width * 0.54, size.height * 0.35); // 12847 in 2025
    canvas.drawPath(actualPath, actualPaint);

    // Projected Dotted Line (2025 to 2030)
    final projPaint = Paint()
      ..color = const Color(0xFF6B7280)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final projPath = Path();
    projPath.moveTo(size.width * 0.54, size.height * 0.35);
    projPath.lineTo(size.width * 0.75, size.height * 0.55);
    projPath.lineTo(size.width, size.height * 0.65);
    canvas.drawPath(projPath, projPaint);

    // Target Line (Green, down to 8108)
    final targetPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    final targetPath = Path();
    targetPath.moveTo(0, size.height * 0.15);
    targetPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.55,
      size.width,
      size.height * 0.85,
    );
    canvas.drawPath(targetPath, targetPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
