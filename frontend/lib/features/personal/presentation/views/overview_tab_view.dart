import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../providers/sample_dataset_provider.dart';
import '../../providers/personal_dashboard_controller.dart';
import '../widgets/add_activity_dialog.dart';
import '../widgets/sustainability_score_card.dart';
import '../../../ai_recommendations/presentation/widgets/ai_recommendations_card.dart';
import '../../providers/sustainability_score_controller.dart';
import '../../providers/targets_controller.dart';
import '../widgets/generate_report_dialog.dart';

/// Overview tab exactly matching Screenshot 1:
/// - Dark green hero greeting "Good morning, <User>" + "Generate Report" (or "Load Sample Dataset" if empty)
/// - 4 KPI cards with sparklines and % badges (0 values when empty)
/// - Emissions Trend (tCO₂e) stacked bar chart with months J-D
/// - Scope Breakdown donut chart with percentages
/// - Emissions by Category progress bars
/// - 2030 Reduction Goal card
/// - Top Emission Sources table
class OverviewTabView extends ConsumerWidget {
  const OverviewTabView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSampleData = ref.watch(sampleDatasetProvider);
    final dashboardState = ref.watch(personalDashboardProvider);
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final userName = (user != null && user.fullName.trim().isNotEmpty)
        ? user.fullName.trim().split(' ').first
        : 'Sarah';

    final isDesktop = context.isDesktop;

    ref.listen(personalDashboardProvider, (previous, next) {
      ref.read(sustainabilityScoreControllerProvider.notifier).recalculateFromData(
        activities: next.activities,
        hasSampleData: ref.read(sampleDatasetProvider),
      );
    });
    ref.listen(sampleDatasetProvider, (previous, next) {
      ref.read(sustainabilityScoreControllerProvider.notifier).recalculateFromData(
        activities: ref.read(personalDashboardProvider).activities,
        hasSampleData: next,
      );
    });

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
                  // ── 1. Hero Banner ─────────────────────────────────────────
                  _buildHeroBanner(context, ref, hasSampleData, userName),
                  const SizedBox(height: 20),

                  // ── 2. Top 4 KPI Cards ─────────────────────────────────────
                  _buildKpiCards(context, hasSampleData, dashboardState),
                  const SizedBox(height: 20),

                  // ── 3. Personal Sustainability Score (US-09-P) ────────────
                  const SustainabilityScoreCard(),
                  const SizedBox(height: 20),

                  // ── 4. AI-Driven Recommendations (US-07) ───────────────────
                  const AiRecommendationsCard(),
                  const SizedBox(height: 24),

                  // ── 5. Main Grid Layout ────────────────────────────────────
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column (Charts & Tables)
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              _buildEmissionsTrendCard(hasSampleData, dashboardState),
                              const SizedBox(height: 20),
                              _buildTopEmissionSourcesCard(hasSampleData, dashboardState),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Right Column (Breakdown & Goals)
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              _buildScopeBreakdownCard(hasSampleData, dashboardState),
                              const SizedBox(height: 20),
                              _buildEmissionsByCategoryCard(hasSampleData, dashboardState),
                              const SizedBox(height: 20),
                              _buildReductionGoalCard(ref, hasSampleData, dashboardState),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildEmissionsTrendCard(hasSampleData, dashboardState),
                        const SizedBox(height: 20),
                        _buildScopeBreakdownCard(hasSampleData, dashboardState),
                        const SizedBox(height: 20),
                        _buildEmissionsByCategoryCard(hasSampleData, dashboardState),
                        const SizedBox(height: 20),
                        _buildTopEmissionSourcesCard(hasSampleData, dashboardState),
                        const SizedBox(height: 20),
                        _buildReductionGoalCard(ref, hasSampleData, dashboardState),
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
  // HERO BANNER
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildHeroBanner(
    BuildContext context,
    WidgetRef ref,
    bool hasSampleData,
    String userName,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F291E), // Deep forest green
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Good morning, $userName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasSampleData
                      ? "Here's your real-time carbon intelligence overview for Aug 28, 2026."
                      : "No emissions recorded yet. Log daily activity to calculate your personal carbon footprint.",
                  style: const TextStyle(
                    color: Color(0xFF86EFAC),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  AddActivityDialog.show(context);
                },
                icon: const Icon(Icons.add, size: 16, color: Color(0xFF0F291E)),
                label: const Text(
                  'Log Activity',
                  style: TextStyle(
                    color: Color(0xFF0F291E),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF86EFAC),
                  foregroundColor: const Color(0xFF0F291E),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  GenerateReportDialog.show(
                    context,
                    onReportGenerated: (_) {},
                  );
                },
                icon: const Icon(Icons.article_outlined, size: 16, color: Color(0xFF0F291E)),
                label: const Text(
                  'Generate Report',
                  style: TextStyle(
                    color: Color(0xFF0F291E),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA3E6BA),
                  foregroundColor: const Color(0xFF0F291E),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // TOP 4 KPI CARDS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildKpiCards(BuildContext context, bool hasSampleData, PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;
    final hasRealActivities = !hasSampleData && activities.isNotEmpty;

    final double totalKg = hasRealActivities
        ? activities.fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg)
        : 0.0;
    final double scope1Kg = hasRealActivities
        ? activities.where((a) => a.scope == 'Scope 1').fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg)
        : 0.0;
    final double scope2Kg = hasRealActivities
        ? activities.where((a) => a.scope == 'Scope 2').fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg)
        : 0.0;
    final double scope3Kg = hasRealActivities
        ? activities.where((a) => a.scope == 'Scope 3').fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg)
        : 0.0;

    final cards = hasSampleData
        ? [
            _KpiCardData(
              title: 'Total Emissions',
              badge: '-8.2% vs baseline',
              value: '12,847 tCO₂e',
              trendPoints: [0.7, 0.65, 0.72, 0.60, 0.58, 0.52, 0.48],
            ),
            _KpiCardData(
              title: 'Scope 1 (Direct)',
              badge: '-12.1%',
              value: '3,241 tCO₂e',
              trendPoints: [0.8, 0.75, 0.7, 0.6, 0.55, 0.45, 0.4],
            ),
            _KpiCardData(
              title: 'Scope 2 (Indirect)',
              badge: '-6.4%',
              value: '5,892 tCO₂e',
              trendPoints: [0.6, 0.65, 0.62, 0.58, 0.60, 0.54, 0.50],
            ),
            _KpiCardData(
              title: 'Scope 3 (Value Chain)',
              badge: '-4.8%',
              value: '3,714 tCO₂e',
              trendPoints: [0.5, 0.52, 0.51, 0.49, 0.48, 0.46, 0.45],
            ),
          ]
        : (hasRealActivities
            ? [
                _KpiCardData(
                  title: 'Total Emissions',
                  badge: '${activities.length} activities logged',
                  value: '${totalKg.toStringAsFixed(2)} kg CO₂e',
                  trendPoints: [0.3, 0.4, 0.35, 0.5, 0.6, 0.55, 0.7],
                ),
                _KpiCardData(
                  title: 'Scope 1 (Direct)',
                  badge: 'Transport',
                  value: '${scope1Kg.toStringAsFixed(2)} kg CO₂e',
                  trendPoints: [0.4, 0.45, 0.5, 0.5, 0.55, 0.6, 0.65],
                ),
                _KpiCardData(
                  title: 'Scope 2 (Indirect)',
                  badge: 'Electricity',
                  value: '${scope2Kg.toStringAsFixed(2)} kg CO₂e',
                  trendPoints: [0.3, 0.35, 0.4, 0.4, 0.45, 0.5, 0.55],
                ),
                _KpiCardData(
                  title: 'Scope 3 (Value Chain)',
                  badge: 'Public Transit',
                  value: '${scope3Kg.toStringAsFixed(2)} kg CO₂e',
                  trendPoints: [0.2, 0.25, 0.3, 0.35, 0.4, 0.4, 0.45],
                ),
              ]
            : [
                _KpiCardData(
                  title: 'Total Emissions',
                  badge: '0.0% vs baseline',
                  value: '0.00 tCO₂e',
                  trendPoints: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
                ),
                _KpiCardData(
                  title: 'Scope 1 (Direct)',
                  badge: '0.0%',
                  value: '0.00 tCO₂e',
                  trendPoints: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
                ),
                _KpiCardData(
                  title: 'Scope 2 (Indirect)',
                  badge: '0.0%',
                  value: '0.00 tCO₂e',
                  trendPoints: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
                ),
                _KpiCardData(
                  title: 'Scope 3 (Value Chain)',
                  badge: '0.0%',
                  value: '0.00 tCO₂e',
                  trendPoints: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
                ),
              ]);

    return LayoutBuilder(
      builder: (ctx, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: cards
                .map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildSingleKpiCard(c),
                    ))
                .toList(),
          );
        }

        if (constraints.maxWidth < 900) {
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: cards
                .map((c) => SizedBox(
                      width: (constraints.maxWidth - 12) / 2,
                      child: _buildSingleKpiCard(c),
                    ))
                .toList(),
          );
        }

        return Row(
          children: cards
              .map((c) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: _buildSingleKpiCard(c),
                    ),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildSingleKpiCard(_KpiCardData data) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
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
                  data.title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  data.badge,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF065F46),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  data.value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                    letterSpacing: -0.4,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(
                width: 60,
                height: 24,
                child: CustomPaint(
                  painter: _SparklinePainter(data.trendPoints),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────
  // EMISSIONS TREND STACKED BAR CHART
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildEmissionsTrendCard(bool hasSampleData, PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;
    final hasRealActivities = !hasSampleData && activities.isNotEmpty;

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
              Flexible(
                child: Text(
                  hasRealActivities ? 'Emissions Trend (kg CO₂e)' : 'Emissions Trend (tCO₂e)',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _buildLegendDot(const Color(0xFF132A1C), 'Scope 1'),
                    _buildLegendDot(const Color(0xFF2D6A4F), 'Scope 2'),
                    _buildLegendDot(const Color(0xFF86EFAC), 'Scope 3'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: (hasSampleData || hasRealActivities)
                ? _StackedMonthsBarChart()
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.bar_chart_outlined, size: 36, color: Color(0xFF9CA3AF)),
                        SizedBox(height: 8),
                        Text(
                          'No historical trend data yet',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF6B7280)),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Log activities or load sample dataset to view monthly Scope 1-3 trends.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SCOPE BREAKDOWN DONUT CHART
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildScopeBreakdownCard(bool hasSampleData, PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;
    final hasRealActivities = !hasSampleData && activities.isNotEmpty;

    double s1 = 0.0;
    double s2 = 0.0;
    double s3 = 0.0;

    if (hasSampleData) {
      s1 = 0.252;
      s2 = 0.459;
      s3 = 0.289;
    } else if (hasRealActivities) {
      final total = activities.fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg);
      if (total > 0) {
        s1 = activities.where((a) => a.scope == 'Scope 1').fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg) / total;
        s2 = activities.where((a) => a.scope == 'Scope 2').fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg) / total;
        s3 = activities.where((a) => a.scope == 'Scope 3').fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg) / total;
      }
    }

    final values = [s1, s2, s3];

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
            'Scope Breakdown',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: CustomPaint(
                  painter: _DonutChartPainter(
                    values: values,
                    colors: const [
                      Color(0xFF132A1C),
                      Color(0xFF2D6A4F),
                      Color(0xFF86EFAC),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    _BreakdownRow(label: 'Scope 1', percent: '${(s1 * 100).toStringAsFixed(1)}%'),
                    const SizedBox(height: 8),
                    _BreakdownRow(label: 'Scope 2', percent: '${(s2 * 100).toStringAsFixed(1)}%'),
                    const SizedBox(height: 8),
                    _BreakdownRow(label: 'Scope 3', percent: '${(s3 * 100).toStringAsFixed(1)}%'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // EMISSIONS BY CATEGORY PROGRESS BARS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildEmissionsByCategoryCard(bool hasSampleData, PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;
    final hasRealActivities = !hasSampleData && activities.isNotEmpty;

    final List<Map<String, dynamic>> categories;
    if (hasSampleData) {
      categories = [
        {'name': 'Electricity', 'value': '4120 tCO₂e', 'pct': 1.0},
        {'name': 'Natural Gas', 'value': '2340 tCO₂e', 'pct': 0.57},
        {'name': 'Fleet', 'value': '1890 tCO₂e', 'pct': 0.46},
        {'name': 'Business Travel', 'value': '1456 tCO₂e', 'pct': 0.35},
        {'name': 'Purchased Goods', 'value': '1230 tCO₂e', 'pct': 0.30},
        {'name': 'Waste', 'value': '811 tCO₂e', 'pct': 0.20},
      ];
    } else if (hasRealActivities) {
      final transTotal = activities.where((a) => a.category.toLowerCase() == 'transportation').fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg);
      final elecTotal = activities.where((a) => a.category.toLowerCase() == 'electricity').fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg);
      final maxVal = transTotal > elecTotal ? transTotal : elecTotal;

      categories = [
        {
          'name': 'Electricity',
          'value': '${elecTotal.toStringAsFixed(1)} kg CO₂e',
          'pct': maxVal > 0 ? (elecTotal / maxVal).clamp(0.0, 1.0) : 0.0,
        },
        {
          'name': 'Transportation',
          'value': '${transTotal.toStringAsFixed(1)} kg CO₂e',
          'pct': maxVal > 0 ? (transTotal / maxVal).clamp(0.0, 1.0) : 0.0,
        },
      ];
    } else {
      categories = [];
    }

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
            'Emissions by Category',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),
          if (categories.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No emissions by category recorded yet.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF9CA3AF)),
                ),
              ),
            )
          else
            ...categories.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              c['name'] as String,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF374151), fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            c['value'] as String,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: c['pct'] as double,
                          minHeight: 5,
                          backgroundColor: const Color(0xFFF3F4F6),
                          color: const Color(0xFF132A1C),
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // TOP EMISSION SOURCES TABLE
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildTopEmissionSourcesCard(bool hasSampleData, PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;
    final hasRealActivities = !hasSampleData && activities.isNotEmpty;

    final List<Map<String, String>> rows;
    if (hasSampleData) {
      rows = [
        {'source': 'HQ Building', 'category': 'Electricity', 'emissions': '2,410 tCO₂e', 'pct': '18.7%'},
        {'source': 'Manufacturing Plant A', 'category': 'Natural Gas', 'emissions': '1,980 tCO₂e', 'pct': '15.4%'},
        {'source': 'Vehicle Fleet', 'category': 'Fleet', 'emissions': '1,890 tCO₂e', 'pct': '14.7%'},
        {'source': 'Data Centers', 'category': 'Electricity', 'emissions': '1,520 tCO₂e', 'pct': '11.8%'},
        {'source': 'Regional Office London', 'category': 'Electricity', 'emissions': '620 tCO₂e', 'pct': '4.8%'},
      ];
    } else if (hasRealActivities) {
      final total = activities.fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg);
      rows = activities.take(5).map((act) {
        final pct = total > 0 ? (act.calculatedEmissionsKg / total * 100).toStringAsFixed(1) : '0.0';
        return {
          'source': act.displayTitle,
          'category': act.category.toUpperCase(),
          'emissions': '${act.calculatedEmissionsKg.toStringAsFixed(2)} kg CO₂e',
          'pct': '$pct%',
        };
      }).toList();
    } else {
      rows = [];
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'Top Emission Sources',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'No emission sources identified yet.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF9CA3AF)),
                ),
              ),
            )
          else
            Table(
              columnWidths: const {
                0: FlexColumnWidth(4),
                1: FlexColumnWidth(2.5),
                2: FlexColumnWidth(1.8),
              },
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: Color(0xFFF9FAFB)),
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Text('Source Name / Category', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Text('Emissions', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Text('% Total', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
                    ),
                  ],
                ),
                ...rows.map((r) => TableRow(
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  r['source']!,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  r['category']!,
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          child: Text(
                            r['emissions']!,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          child: Text(
                            r['pct']!,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
                          ),
                        ),
                      ],
                    )),
              ],
            ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // REDUCTION GOAL CARD (DYNAMIC VIA TARGETS PROVIDER)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildReductionGoalCard(
    WidgetRef ref,
    bool hasSampleData,
    PersonalDashboardState dashboardState,
  ) {
    final targets = ref.watch(targetsProvider);
    final current = hasSampleData
        ? 12847.0
        : dashboardState.activities.fold<double>(0.0, (s, a) => s + a.calculatedEmissionsKg);
    final progress = targets.calculateProgressPct(current);
    final achievedPct = (progress * 100.0).toStringAsFixed(1);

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
              Flexible(
                child: Text(
                  '${targets.targetYear} Reduction Goal',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: targets.isConfigured ? const Color(0xFFD1FAE5) : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  targets.isConfigured ? 'On Track' : 'Not Set',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: targets.isConfigured ? const Color(0xFF065F46) : const Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${targets.overallReductionPct.toStringAsFixed(0)}% Target',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                    letterSpacing: -0.4,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '$achievedPct% Achieved',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFF3F4F6),
              color: const Color(0xFF132A1C), // Deep forest green
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HELPER MODELS & PAINTERS
// ─────────────────────────────────────────────────────────────────────────────
class _KpiCardData {
  final String title;
  final String badge;
  final String value;
  final List<double> trendPoints;

  _KpiCardData({
    required this.title,
    required this.badge,
    required this.value,
    required this.trendPoints,
  });
}

class _SparklinePainter extends CustomPainter {
  final List<double> points;

  _SparklinePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = const Color(0xFF10B981) // Emerald trend line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final dx = size.width / (points.length - 1);

    for (int i = 0; i < points.length; i++) {
      final x = i * dx;
      final y = size.height - (points[i] * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StackedMonthsBarChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
    final data = [
      [0.25, 0.45, 0.30],
      [0.24, 0.44, 0.32],
      [0.26, 0.48, 0.26],
      [0.23, 0.45, 0.32],
      [0.25, 0.40, 0.35],
      [0.26, 0.46, 0.28],
      [0.25, 0.47, 0.28],
      [0.26, 0.48, 0.26],
      [0.24, 0.44, 0.32],
      [0.23, 0.43, 0.34],
      [0.24, 0.42, 0.34],
      [0.25, 0.45, 0.30],
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(12, (i) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              width: 14,
              height: 170,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: 170 * data[i][0] * 0.4,
                    decoration: const BoxDecoration(
                      color: Color(0xFF132A1C), // Scope 1
                      borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
                    ),
                  ),
                  Container(
                    height: 170 * data[i][1] * 0.4,
                    color: const Color(0xFF2D6A4F), // Scope 2
                  ),
                  Container(
                    height: 170 * data[i][2] * 0.4,
                    decoration: const BoxDecoration(
                      color: Color(0xFF86EFAC), // Scope 3
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              months[i],
              style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w600),
            ),
          ],
        );
      }),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 14.0;

    double startAngle = -1.5708; // -pi/2

    final isZero = values.every((v) => v <= 0.001);
    if (isZero) {
      final paint = Paint()
        ..color = const Color(0xFFE5E7EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius - strokeWidth / 2, paint);
      return;
    }

    for (int i = 0; i < values.length; i++) {
      final sweepAngle = values[i] * 2 * 3.1415926535;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final String percent;

  const _BreakdownRow({required this.label, required this.percent});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: Color(0xFF4B5563), fontWeight: FontWeight.w500),
        ),
        Text(
          percent,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
        ),
      ],
    );
  }
}
