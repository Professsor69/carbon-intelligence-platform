import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../providers/targets_controller.dart';
import '../../providers/personal_dashboard_controller.dart';
import '../../data/report_pdf_service.dart';
import '../widgets/edit_targets_dialog.dart';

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
              // ── Header Row (Title & Action Buttons) ────────────────────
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
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () => EditTargetsDialog.show(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          side: const BorderSide(color: Color(0xFFD1D5DB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Edit Targets',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          final targets = ref.read(targetsProvider);
                          final dashboardState = ref.read(
                            personalDashboardProvider,
                          );
                          final totalKg = dashboardState.activities
                              .fold<double>(
                                0.0,
                                (s, a) => s + a.calculatedEmissionsKg,
                              );
                          final displayFootprint =
                              dashboardState.activities.isNotEmpty
                              ? (totalKg >= 1000
                                    ? '${(totalKg / 1000).toStringAsFixed(2)} tCO₂e'
                                    : '${totalKg.toStringAsFixed(1)} kg CO₂e')
                              : '${targets.targetEmissions.toStringAsFixed(0)} tCO₂e';

                          ReportPdfService.downloadReport(
                            context: context,
                            title:
                                '${targets.targetYear} Decarbonisation Target Alignment Report',
                            category: 'Targets & Pathway',
                            totalFootprint: displayFootprint,
                            yoyChange:
                                '${targets.overallReductionPct.toStringAsFixed(1)}% Goal',
                            scope1Pct: targets.scope1TargetPct.abs(),
                            scope2Pct: targets.scope2TargetPct.abs(),
                            scope3Pct: targets.scope3TargetPct.abs(),
                            framework: targets.framework,
                            findings: [
                              {
                                'type': 'success',
                                'text':
                                    'Science-based target of ${targets.overallReductionPct.toStringAsFixed(1)}% by ${targets.targetYear} established against ${targets.baselineYear} baseline (${targets.baselineEmissions.toStringAsFixed(0)} tCO₂e).',
                              },
                              {
                                'type': 'success',
                                'text':
                                    'Framework alignment: ${targets.framework} with annual reduction rate of ${(targets.overallReductionPct.abs() / (targets.targetYear - 2026).clamp(1, 30)).toStringAsFixed(1)}% per year.',
                              },
                              {
                                'type': 'warning',
                                'text':
                                    'Scope 3 supplier decarbonisation compact scheduled for rollout before ${targets.targetYear - 2}.',
                              },
                            ],
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF132A1C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Download Target Report',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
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
                    Expanded(child: _buildBaselineConfigCard(context, ref)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildCurrentVsTargetCard(ref)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildBaselineConfigCard(context, ref),
                    const SizedBox(height: 16),
                    _buildCurrentVsTargetCard(ref),
                  ],
                ),

              const SizedBox(height: 20),

              // ── Main Content Grid (Trajectory & Roadmap) ───────────────────
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: _buildTrajectoryCard(context, ref),
                    ),
                    const SizedBox(width: 20),
                    Expanded(flex: 4, child: _buildRoadmapCard(ref)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildTrajectoryCard(context, ref),
                    const SizedBox(height: 20),
                    _buildRoadmapCard(ref),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // BASELINE CONFIGURATION CARD (DYNAMIC VIA TARGETS PROVIDER)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildBaselineConfigCard(BuildContext context, WidgetRef ref) {
    final targets = ref.watch(targetsProvider);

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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              const Text(
                'Baseline Configuration',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  InkWell(
                    onTap: () => EditTargetsDialog.show(context),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.edit_outlined,
                            size: 14,
                            color: Color(0xFF15803D),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Edit Targets',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: targets.isConfigured
                          ? const Color(0xFFD1FAE5)
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      targets.isConfigured
                          ? targets.framework
                          : 'Not Configured',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: targets.isConfigured
                            ? const Color(0xFF065F46)
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (ctx) {
              final isNarrow = MediaQuery.sizeOf(ctx).width < 600;
              final items = [
                _TargetMetricItem(
                  label: 'BASELINE YEAR',
                  value: '${targets.baselineYear}',
                ),
                _TargetMetricItem(
                  label: 'BASELINE EMISSIONS',
                  value:
                      '${targets.baselineEmissions.toStringAsFixed(0)}\ntCO₂e',
                ),
                _TargetMetricItem(
                  label: 'TARGET YEAR',
                  value: '${targets.targetYear}',
                ),
                _TargetMetricItem(
                  label: 'REDUCTION TARGET',
                  value: '${targets.overallReductionPct.toStringAsFixed(1)}%',
                ),
              ];

              if (isNarrow) {
                final itemWidth = (MediaQuery.sizeOf(ctx).width - 64).clamp(
                  140.0,
                  300.0,
                );
                return Wrap(
                  spacing: 12,
                  runSpacing: 14,
                  children: items
                      .map((item) => SizedBox(width: itemWidth, child: item))
                      .toList(),
                );
              }

              return Row(
                children: items.map((item) => Expanded(child: item)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CURRENT VS TARGET PROGRESS CARD (DYNAMIC VIA TARGETS PROVIDER)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildCurrentVsTargetCard(WidgetRef ref) {
    final targets = ref.watch(targetsProvider);
    final dashboardState = ref.watch(personalDashboardProvider);
    final totalKg = dashboardState.activities.fold<double>(
      0.0,
      (s, a) => s + a.calculatedEmissionsKg,
    );
    final current = dashboardState.activities.isNotEmpty
        ? (totalKg / 1000.0)
        : (targets.baselineEmissions * 0.92);
    final target = targets.targetEmissions;
    final remaining = targets.calculateRemainingReduction(current);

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
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (ctx) {
              final isNarrow = MediaQuery.sizeOf(ctx).width < 600;
              final items = [
                _TargetMetricItem(
                  label: 'CURRENT (2025)',
                  value: '${current.toStringAsFixed(0)}\ntCO₂e',
                ),
                _TargetMetricItem(
                  label: '${targets.targetYear} TARGET',
                  value: '${target.toStringAsFixed(0)}\ntCO₂e',
                ),
                _TargetMetricItem(
                  label: 'REMAINING REDUCTION',
                  value: '${remaining.toStringAsFixed(0)}\ntCO₂e',
                  valueColor: remaining > 0
                      ? const Color(0xFFDC2626)
                      : const Color(0xFF059669),
                ),
                _TargetMetricItem(
                  label: 'TIME REMAINING',
                  value: '${targets.timeRemainingYears}\nYears',
                ),
              ];

              if (isNarrow) {
                final itemWidth = (MediaQuery.sizeOf(ctx).width - 64).clamp(
                  140.0,
                  300.0,
                );
                return Wrap(
                  spacing: 12,
                  runSpacing: 14,
                  children: items
                      .map((item) => SizedBox(width: itemWidth, child: item))
                      .toList(),
                );
              }

              return Row(
                children: items.map((item) => Expanded(child: item)).toList(),
              );
            },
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
  Widget _buildTrajectoryCard(BuildContext context, WidgetRef ref) {
    final targets = ref.watch(targetsProvider);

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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: const [
              Text(
                'Trajectory & Forecast (tCO₂e)',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: [
                  _TrajectoryLegend(
                    label: 'Actual Emissions',
                    isDashed: false,
                    color: Color(0xFF111827),
                  ),
                  _TrajectoryLegend(
                    label: 'Projected Pathway',
                    isDashed: true,
                    color: Color(0xFF6B7280),
                  ),
                  _TrajectoryLegend(
                    label: 'Target Track',
                    isDashed: false,
                    color: Color(0xFF10B981),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (!targets.isConfigured)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
              child: Column(
                children: [
                  const Icon(
                    Icons.show_chart_rounded,
                    size: 44,
                    color: Color(0xFF9CA3AF),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No decarbonisation trajectory modeled yet',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Configure your decarbonisation targets to view 2030 trajectory forecasts.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => EditTargetsDialog.show(context),
                    icon: const Icon(
                      Icons.tune_rounded,
                      size: 15,
                      color: Color(0xFF0F291E),
                    ),
                    label: const Text(
                      'Configure Targets',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F291E),
                      ),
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
              child: CustomPaint(painter: _TrajectoryChartPainter()),
            ),

            const SizedBox(height: 20),

            // Scope Targets Row (3 Mini Cards - Dynamic via Targets Provider)
            Builder(
              builder: (context) {
                final targets = ref.watch(targetsProvider);
                final cards = [
                  _buildScopeTargetMiniCard(
                    title: 'Scope 1 Target',
                    badge: 'On Track',
                    badgeColor: const Color(0xFF065F46),
                    badgeBg: const Color(0xFFD1FAE5),
                    targetValue:
                        '${targets.scope1TargetPct.toStringAsFixed(1)}%',
                    subtext: '-22.4% achieved',
                    progress: (22.4 / targets.scope1TargetPct.abs()).clamp(
                      0.0,
                      1.0,
                    ),
                  ),
                  _buildScopeTargetMiniCard(
                    title: 'Scope 2 Target',
                    badge: 'At Risk',
                    badgeColor: const Color(0xFF92400E),
                    badgeBg: const Color(0xFFFEF3C7),
                    targetValue:
                        '${targets.scope2TargetPct.toStringAsFixed(1)}%',
                    subtext: '-18.1% achieved',
                    progress: (18.1 / targets.scope2TargetPct.abs()).clamp(
                      0.0,
                      1.0,
                    ),
                  ),
                  _buildScopeTargetMiniCard(
                    title: 'Scope 3 Target',
                    badge: 'Behind',
                    badgeColor: const Color(0xFF991B1B),
                    badgeBg: const Color(0xFFFEE2E2),
                    targetValue:
                        '${targets.scope3TargetPct.toStringAsFixed(1)}%',
                    subtext: '-12.6% achieved',
                    progress: (12.6 / targets.scope3TargetPct.abs()).clamp(
                      0.0,
                      1.0,
                    ),
                  ),
                ];

                if (MediaQuery.sizeOf(context).width < 700) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final card in cards) ...[
                        card,
                        const SizedBox(height: 12),
                      ],
                    ],
                  );
                }

                return Row(
                  children: cards.map((card) => Expanded(child: card)).toList(),
                );
              },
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
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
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
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  subtext,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF6B7280),
                  ),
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
  Widget _buildRoadmapCard(WidgetRef ref) {
    final targets = ref.watch(targetsProvider);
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
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 20),
          if (!targets.isConfigured)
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
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m['title']!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  m['desc']!,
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
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280),
            letterSpacing: 0.3,
          ),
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
        Container(width: 12, height: 2, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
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
