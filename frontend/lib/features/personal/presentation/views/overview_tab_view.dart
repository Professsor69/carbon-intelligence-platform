import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../providers/personal_dashboard_controller.dart';
import '../widgets/add_activity_dialog.dart';
import '../widgets/sustainability_score_card.dart';
import '../../../ai_recommendations/presentation/widgets/ai_recommendations_card.dart';
import '../../providers/sustainability_score_controller.dart';
import '../../providers/targets_controller.dart';
import '../widgets/generate_report_dialog.dart';
import '../../models/activity_model.dart';

/// Overview tab:
/// - Dark green hero greeting "Good morning, {User}" + "Log Activity" & "Generate Report"
/// - 4 KPI cards with sparklines and % badges
/// - Emissions Trend stacked bar chart with months J-D
/// - Scope Breakdown donut chart with percentages
/// - Emissions by Category progress bars
/// - Reduction Goal card
/// - Top Emission Sources table
class OverviewTabView extends ConsumerWidget {
  const OverviewTabView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(personalDashboardProvider);
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final userName = (user != null && user.fullName.trim().isNotEmpty)
        ? user.fullName.trim().split(' ').first
        : 'User';

    final isDesktop = context.isDesktop;

    ref.listen(personalDashboardProvider, (previous, next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(sustainabilityScoreControllerProvider.notifier).recalculateFromData(
          activities: next.activities,
        );
      });
    });

    final screenWidth = MediaQuery.sizeOf(context).width;
    final contentWidth = screenWidth > 1200
        ? 1200.0
        : (screenWidth - (isDesktop ? 64 : 32)).clamp(300.0, 1200.0);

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
                  _buildHeroBanner(context, ref, userName, dashboardState),
                  const SizedBox(height: 20),

                  // ── 2. Top 4 KPI Cards ─────────────────────────────────────
                  _buildKpiCards(context, dashboardState),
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
                              _buildEmissionsTrendCard(dashboardState),
                              const SizedBox(height: 20),
                              _buildTopEmissionSourcesCard(dashboardState),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Right Column (Breakdown & Goals)
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              _buildScopeBreakdownCard(dashboardState),
                              const SizedBox(height: 20),
                              _buildEmissionsByCategoryCard(dashboardState),
                              const SizedBox(height: 20),
                              _buildReductionGoalCard(ref, dashboardState),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildEmissionsTrendCard(dashboardState),
                        const SizedBox(height: 20),
                        _buildScopeBreakdownCard(dashboardState),
                        const SizedBox(height: 20),
                        _buildEmissionsByCategoryCard(dashboardState),
                        const SizedBox(height: 20),
                        _buildTopEmissionSourcesCard(dashboardState),
                        const SizedBox(height: 20),
                        _buildReductionGoalCard(ref, dashboardState),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HERO BANNER
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildHeroBanner(
    BuildContext context,
    WidgetRef ref,
    String userName,
    PersonalDashboardState dashboardState,
  ) {
    final hasRealActivities = dashboardState.activities.isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF0F291E), // Deep forest green
        borderRadius: BorderRadius.circular(10),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 650;

          final textSection = Column(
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
                hasRealActivities
                    ? "Here's your real-time carbon intelligence overview based on your logged activities."
                    : "No emissions recorded yet. Log daily activity to calculate your personal carbon footprint.",
                style: const TextStyle(
                  color: Color(0xFF86EFAC),
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          );

          final buttonSection = Wrap(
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
          );

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                textSection,
                const SizedBox(height: 14),
                buttonSection,
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: textSection),
              const SizedBox(width: 16),
              buttonSection,
            ],
          );
        },
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // TOP 4 KPI CARDS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildKpiCards(BuildContext context, PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;
    final hasRealActivities = activities.isNotEmpty;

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

    final String totalDisplay = totalKg >= 1000
        ? '${(totalKg / 1000).toStringAsFixed(2)} tCO₂e'
        : '${totalKg.toStringAsFixed(1)} kg CO₂e';
    final String s1Display = scope1Kg >= 1000
        ? '${(scope1Kg / 1000).toStringAsFixed(2)} tCO₂e'
        : '${scope1Kg.toStringAsFixed(1)} kg CO₂e';
    final String s2Display = scope2Kg >= 1000
        ? '${(scope2Kg / 1000).toStringAsFixed(2)} tCO₂e'
        : '${scope2Kg.toStringAsFixed(1)} kg CO₂e';
    final String s3Display = scope3Kg >= 1000
        ? '${(scope3Kg / 1000).toStringAsFixed(2)} tCO₂e'
        : '${scope3Kg.toStringAsFixed(1)} kg CO₂e';

    final cards = hasRealActivities
        ? [
            _KpiCardData(
              title: 'Total Emissions',
              badge: '${activities.length} activities logged',
              value: totalDisplay,
              trendPoints: [0.3, 0.4, 0.35, 0.5, 0.6, 0.55, 0.7],
            ),
            _KpiCardData(
              title: 'Scope 1 (Direct)',
              badge: 'Transport',
              value: s1Display,
              trendPoints: [0.4, 0.45, 0.5, 0.5, 0.55, 0.6, 0.65],
            ),
            _KpiCardData(
              title: 'Scope 2 (Indirect)',
              badge: 'Electricity',
              value: s2Display,
              trendPoints: [0.3, 0.35, 0.4, 0.4, 0.45, 0.5, 0.55],
            ),
            _KpiCardData(
              title: 'Scope 3 (Value Chain)',
              badge: 'Public Transit',
              value: s3Display,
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
          ];

    return Builder(
      builder: (ctx) {
        final screenWidth = MediaQuery.sizeOf(ctx).width;
        final isDesktop = ctx.isDesktop;
        final availableWidth = (screenWidth > 1200 ? 1200.0 : (screenWidth - (isDesktop ? 64 : 32))).clamp(300.0, 1200.0);
        if (availableWidth < 600) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: cards
                .map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildSingleKpiCard(c),
                    ))
                .toList(),
          );
        }

        if (availableWidth < 900) {
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: cards
                .map((c) => SizedBox(
                      width: (availableWidth - 12) / 2,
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
  Widget _buildEmissionsTrendCard(PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;
    final hasRealActivities = activities.isNotEmpty;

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
            child: hasRealActivities
                ? _StackedMonthsBarChart(activities: activities)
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
                          'Log activities or import CSV to view monthly Scope 1-3 trends.',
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
  Widget _buildScopeBreakdownCard(PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;
    final hasRealActivities = activities.isNotEmpty;

    double s1 = 0.0;
    double s2 = 0.0;
    double s3 = 0.0;

    if (hasRealActivities) {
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
  Widget _buildEmissionsByCategoryCard(PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;

    final List<Map<String, dynamic>> categories;
    if (activities.isNotEmpty) {
      final catMap = <String, double>{};
      for (final a in activities) {
        final cat = a.category.isNotEmpty
            ? a.category[0].toUpperCase() + a.category.substring(1).toLowerCase()
            : 'Other';
        catMap[cat] = (catMap[cat] ?? 0.0) + a.calculatedEmissionsKg;
      }
      final maxVal = catMap.values.fold<double>(0.0, (m, v) => v > m ? v : m);
      categories = catMap.entries.map((e) {
        final formattedVal = e.value >= 1000
            ? '${(e.value / 1000).toStringAsFixed(2)} tCO₂e'
            : '${e.value.toStringAsFixed(1)} kg CO₂e';
        return {
          'name': e.key,
          'value': formattedVal,
          'pct': maxVal > 0 ? (e.value / maxVal).clamp(0.0, 1.0) : 0.0,
        };
      }).toList();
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
  Widget _buildTopEmissionSourcesCard(PersonalDashboardState dashboardState) {
    final activities = dashboardState.activities;

    final List<Map<String, String>> rows;
    if (activities.isNotEmpty) {
      final total = activities.fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg);
      final sorted = List.of(activities)..sort((a, b) => b.calculatedEmissionsKg.compareTo(a.calculatedEmissionsKg));
      rows = sorted.take(5).map((act) {
        final pct = total > 0 ? (act.calculatedEmissionsKg / total * 100).toStringAsFixed(1) : '0.0';
        final val = act.calculatedEmissionsKg >= 1000
            ? '${(act.calculatedEmissionsKg / 1000).toStringAsFixed(2)} tCO₂e'
            : '${act.calculatedEmissionsKg.toStringAsFixed(2)} kg CO₂e';
        return {
          'source': act.displayTitle,
          'category': act.category.toUpperCase(),
          'emissions': val,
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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 460),
                child: SizedBox(
                  width: 460,
                  child: Table(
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
              ),
            ),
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
    PersonalDashboardState dashboardState,
  ) {
    final targets = ref.watch(targetsProvider);
    final totalKg = dashboardState.activities.fold<double>(0.0, (s, a) => s + a.calculatedEmissionsKg);
    final current = dashboardState.activities.isNotEmpty
        ? (totalKg / 1000.0)
        : (targets.baselineEmissions * 0.92);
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
  final List<PersonalActivityModel> activities;
  const _StackedMonthsBarChart({this.activities = const []});

  @override
  Widget build(BuildContext context) {
    final months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

    // Monthly buckets for [Scope 1 kg, Scope 2 kg, Scope 3 kg]
    final monthlyScopes = List.generate(12, (_) => [0.0, 0.0, 0.0]);
    for (final act in activities) {
      final mIdx = (act.activityDate.month - 1).clamp(0, 11);
      final kg = act.calculatedEmissionsKg;
      if (act.scope == 'Scope 1') {
        monthlyScopes[mIdx][0] += kg;
      } else if (act.scope == 'Scope 2') {
        monthlyScopes[mIdx][1] += kg;
      } else {
        monthlyScopes[mIdx][2] += kg;
      }
    }

    // Find maximum monthly total to scale heights
    double maxMonthTotal = 0.0;
    for (final m in monthlyScopes) {
      final t = m[0] + m[1] + m[2];
      if (t > maxMonthTotal) maxMonthTotal = t;
    }
    if (maxMonthTotal == 0) maxMonthTotal = 1.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(12, (i) {
        final s1 = monthlyScopes[i][0];
        final s2 = monthlyScopes[i][1];
        final s3 = monthlyScopes[i][2];
        final monthTotal = s1 + s2 + s3;
        final totalFraction = (monthTotal / maxMonthTotal).clamp(0.0, 1.0);
        const maxBarHeight = 160.0;
        final actualBarHeight = max(6.0, maxBarHeight * totalFraction);

        final s1H = monthTotal > 0 ? (s1 / monthTotal) * actualBarHeight : 0.0;
        final s2H = monthTotal > 0 ? (s2 / monthTotal) * actualBarHeight : 0.0;
        final s3H = monthTotal > 0 ? (s3 / monthTotal) * actualBarHeight : (monthTotal == 0 ? 6.0 : 0.0);

        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              width: 14,
              height: 170,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (s1H > 0)
                    Container(
                      height: s1H,
                      decoration: const BoxDecoration(
                        color: Color(0xFF132A1C), // Scope 1
                        borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
                      ),
                    ),
                  if (s2H > 0)
                    Container(
                      height: s2H,
                      color: const Color(0xFF2D6A4F), // Scope 2
                    ),
                  Container(
                    height: s3H,
                    decoration: BoxDecoration(
                      color: monthTotal > 0 ? const Color(0xFF86EFAC) : const Color(0xFFE5E7EB), // Scope 3 or placeholder bar
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(2)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              months[i],
              style: TextStyle(
                fontSize: 10,
                color: monthTotal > 0 ? const Color(0xFF111827) : const Color(0xFF9CA3AF),
                fontWeight: monthTotal > 0 ? FontWeight.w700 : FontWeight.w500,
              ),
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
