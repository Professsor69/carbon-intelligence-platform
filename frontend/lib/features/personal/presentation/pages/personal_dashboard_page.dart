import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import 'package:carbon_intelligence/features/auth/presentation/controllers/auth_controller.dart';
import 'package:carbon_intelligence/features/personal/providers/personal_dashboard_controller.dart';
import 'package:carbon_intelligence/features/ai_recommendations/providers/recommendations_controller.dart';
import 'package:carbon_intelligence/features/ai_recommendations/models/recommendation_model.dart';
import '../widgets/kpi_summary_cards.dart';
import '../widgets/historical_chart_card.dart';
import '../widgets/carbon_breakdown_card.dart';
import '../widgets/activity_history_card.dart';
import '../widgets/add_activity_dialog.dart';
import 'package:carbon_intelligence/features/ai_recommendations/presentation/widgets/ai_recommendations_card.dart';

/// Navigation items for the Personal Suite Sidebar
enum PersonalNavTab {
  dashboard,
  emissionsLog,
  trends,
  aiInsights,
  scenarios,
  targets,
  reports,
  settings,
}

class PersonalDashboardPage extends ConsumerStatefulWidget {
  final PersonalNavTab initialTab;
  const PersonalDashboardPage({
    super.key,
    this.initialTab = PersonalNavTab.dashboard,
  });

  @override
  ConsumerState<PersonalDashboardPage> createState() =>
      _PersonalDashboardPageState();
}

class _PersonalDashboardPageState extends ConsumerState<PersonalDashboardPage> {
  late PersonalNavTab _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final dashboardState = ref.watch(personalDashboardProvider);
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: CIColors.surfaceOffWhite,
      drawer: isDesktop ? null : Drawer(child: _buildSidebar(user, isDrawer: true)),
      appBar: isDesktop
          ? null
          : AppBar(
              backgroundColor: CIColors.forest800,
              elevation: 0,
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3EDE6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.energy_savings_leaf_rounded,
                      size: 16,
                      color: CIColors.forest800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Carbon Intelligence',
                      overflow: TextOverflow.ellipsis,
                      style: CITypography.h3.copyWith(color: Colors.white, fontSize: 15),
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white),
                  tooltip: 'Log Activity',
                  onPressed: () => AddActivityDialog.show(context),
                ),
              ],
            ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Desktop Sidebar ────────────────────────────────────────────────
          if (isDesktop)
            SizedBox(
              width: 240,
              child: _buildSidebar(user, isDrawer: false),
            ),

          // ── Main Content Area ──────────────────────────────────────────────
          Expanded(
            child: Container(
              color: CIColors.surfaceOffWhite,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Header Bar
                  _buildTopHeader(context),

                  // Scrollable Content View
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 24 : 16,
                        vertical: 20,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1180),
                          child: _buildActiveTabContent(dashboardState),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Top Header Bar ──────────────────────────────────────────────────────────
  Widget _buildTopHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 650;
    String title;
    String subtitle;

    switch (_currentTab) {
      case PersonalNavTab.dashboard:
        title = 'Personal Footprint Dashboard';
        subtitle = 'Authoritative carbon calculation & activity tracking - Sprint 1';
        break;
      case PersonalNavTab.emissionsLog:
        title = 'Emissions Log';
        subtitle = 'Work In Progress - Sprint 2';
        break;
      case PersonalNavTab.trends:
        title = 'Emissions Trends & Analytics';
        subtitle = 'Historical footprint insights over time';
        break;
      case PersonalNavTab.aiInsights:
        title = 'AI Insights & Recommendations';
        subtitle = 'Heuristic engine · Personalised recommendations · US-7 / Task-701';
        break;
      case PersonalNavTab.scenarios:
        title = 'Reduction Scenarios';
        subtitle = 'Interactive carbon reduction modeling and forecasting';
        break;
      case PersonalNavTab.targets:
        title = 'Emissions Targets';
        subtitle = 'Net-zero goals and monthly budget tracking';
        break;
      case PersonalNavTab.reports:
        title = 'Carbon Reports';
        subtitle = 'Exportable compliance and audit reports';
        break;
      case PersonalNavTab.settings:
        title = 'Account Settings';
        subtitle = 'Profile, preferences, and notification configurations';
        break;
    }

    if (isMobile) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: CIColors.borderLight)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CITypography.h2.copyWith(fontSize: 15),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CITypography.subtitle.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: () => AddActivityDialog.show(context),
              icon: const Icon(Icons.add, size: 14, color: Colors.white),
              label: const Text('Log Activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: CIColors.forest800,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: CIColors.borderLight)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: CITypography.h2.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: CITypography.subtitle.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Exporting report as CSV/PDF...')),
              );
            },
            icon: const Icon(Icons.download_rounded, size: 15, color: CIColors.textSecondary),
            label: const Text('Export', style: TextStyle(color: CIColors.textSecondary, fontSize: 13)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: CIColors.borderMedium),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: () => AddActivityDialog.show(context),
            icon: const Icon(Icons.add, size: 16, color: Colors.white),
            label: const Text('Log Activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
            style: ElevatedButton.styleFrom(
              backgroundColor: CIColors.forest800,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab Content Switcher ────────────────────────────────────────────────────
  Widget _buildActiveTabContent(PersonalDashboardState dashboardState) {
    switch (_currentTab) {
      case PersonalNavTab.dashboard:
        return _buildDashboardView(dashboardState);
      case PersonalNavTab.aiInsights:
        return _buildAiInsightsView();
      case PersonalNavTab.emissionsLog:
        return _buildEmissionsLogView();
      case PersonalNavTab.trends:
        return _buildPlaceholderView(
          icon: Icons.show_chart_rounded,
          title: 'Emissions Trends',
          description: 'Deep-dive timeseries charts and predictive carbon trajectories.',
        );
      case PersonalNavTab.scenarios:
        return _buildPlaceholderView(
          icon: Icons.bolt_rounded,
          title: 'Reduction Scenarios',
          description: 'Simulate the impact of solar installation, EV adoption, and lifestyle changes.',
        );
      case PersonalNavTab.targets:
        return _buildPlaceholderView(
          icon: Icons.track_changes_rounded,
          title: 'Emissions Targets',
          description: 'Set custom monthly emission caps and track your path to net-zero.',
        );
      case PersonalNavTab.reports:
        return _buildPlaceholderView(
          icon: Icons.download_rounded,
          title: 'Reports & Exports',
          description: 'Download detailed carbon emission spreadsheets and certificates.',
        );
      case PersonalNavTab.settings:
        return _buildPlaceholderView(
          icon: Icons.settings_outlined,
          title: 'Account Settings',
          description: 'Manage profile credentials, baseline emission factors, and privacy.',
        );
    }
  }

  // ── 1. Dashboard View (Matches Image 2) ──────────────────────────────────────
  Widget _buildDashboardView(PersonalDashboardState dashboardState) {
    final isDesktop = MediaQuery.of(context).size.width >= 1000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI Summary Cards
        KpiSummaryCards(
          todayCarbon: dashboardState.todayCarbon,
          breakdown: dashboardState.breakdown,
          totalActivities: dashboardState.activities.length,
          isLoading: dashboardState.isLoading,
        ),

        const SizedBox(height: 20),

        // Visual Analytics Section: Trend Chart + Category Breakdown
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: HistoricalChartCard(
                  history: dashboardState.history,
                  selectedDays: dashboardState.historyDays,
                  onDaysChanged: (days) => ref
                      .read(personalDashboardProvider.notifier)
                      .setHistoryDays(days),
                  isLoading: dashboardState.isLoading,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 4,
                child: CarbonBreakdownCard(
                  breakdown: dashboardState.breakdown,
                  isLoading: dashboardState.isLoading,
                ),
              ),
            ],
          )
        else
          Column(
            children: [
              HistoricalChartCard(
                history: dashboardState.history,
                selectedDays: dashboardState.historyDays,
                onDaysChanged: (days) => ref
                    .read(personalDashboardProvider.notifier)
                    .setHistoryDays(days),
                isLoading: dashboardState.isLoading,
              ),
              const SizedBox(height: 16),
              CarbonBreakdownCard(
                breakdown: dashboardState.breakdown,
                isLoading: dashboardState.isLoading,
              ),
            ],
          ),

        const SizedBox(height: 20),

        // AI Recommendations Section (Merged directly into personal dashboard)
        const AiRecommendationsCard(),

        const SizedBox(height: 20),

        // Activity Ledger Table
        ActivityHistoryCard(
          activities: dashboardState.activities,
          isLoading: dashboardState.isLoading,
          onDelete: (id) => ref
              .read(personalDashboardProvider.notifier)
              .deleteActivity(id),
          onAddActivity: () => AddActivityDialog.show(context),
        ),
      ],
    );
  }

  // ── 2. Dedicated AI Insights View (Matches Image 4) ─────────────────────────
  Widget _buildAiInsightsView() {
    final recState = ref.watch(recommendationsProvider);
    final isDesktop = MediaQuery.of(context).size.width >= 1050;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Green Gradient Hero Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF132A1C), Color(0xFF1B3826)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                ),
                child: const Icon(Icons.star_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Insights & Recommendations',
                      style: CITypography.h2.copyWith(color: Colors.white, fontSize: 18),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Heuristic engine · Personalised to your 14-day emission patterns · Task-701 / US-7',
                      style: CITypography.bodyMuted.copyWith(
                        color: CIColors.forestTextLight.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF4ADE80).withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4ADE80),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Personalised · 14 days of data',
                      style: CITypography.bodyMuted.copyWith(
                        color: const Color(0xFF4ADE80),
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Two-Column Grid Layout: Critical Alerts (Left) + Top Recommendations (Right)
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Critical Alerts
              SizedBox(
                width: 320,
                child: _buildCriticalAlertsColumn(),
              ),
              const SizedBox(width: 20),
              // Right: Recommendations List
              Expanded(
                child: _buildRecommendationsList(recState),
              ),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCriticalAlertsColumn(),
              const SizedBox(height: 20),
              _buildRecommendationsList(recState),
            ],
          ),
      ],
    );
  }

  Widget _buildCriticalAlertsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 16),
            const SizedBox(width: 6),
            Text(
              'Critical Alerts',
              style: CITypography.h3.copyWith(fontSize: 14),
            ),
            const Spacer(),
            Text(
              '3 issues detected',
              style: CITypography.caption.copyWith(color: CIColors.textSecondary, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildAlertBox(
          icon: Icons.warning_rounded,
          iconColor: const Color(0xFFDC2626),
          bgColor: const Color(0xFFFEF2F2),
          borderColor: const Color(0xFFFECACA),
          title: 'Monthly budget exceeded',
          description: 'You are 12.4 kg over your 100 kg/month target. Immediate action needed.',
          time: 'Today · High Priority',
        ),
        const SizedBox(height: 10),
        _buildAlertBox(
          icon: Icons.info_outline_rounded,
          iconColor: const Color(0xFFD97706),
          bgColor: const Color(0xFFFFFBEB),
          borderColor: const Color(0xFFFDE68A),
          title: 'High-emission day detected',
          description: 'Sep 25 was 78% above your 7-day average at 8.5 kg CO₂e.',
          time: 'Sep 25, 2026 · Medium',
        ),
        const SizedBox(height: 10),
        _buildAlertBox(
          icon: Icons.info_outline_rounded,
          iconColor: const Color(0xFF2563EB),
          bgColor: const Color(0xFFEFF6FF),
          borderColor: const Color(0xFFBFDBFE),
          title: 'Car dominates footprint',
          description: 'Car journeys = 58% of your total. High-impact reduction possible.',
          time: '14-day analysis · Info',
        ),
      ],
    );
  }

  Widget _buildAlertBox({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required String title,
    required String description,
    required String time,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: CITypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: CIColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: CITypography.caption.copyWith(color: CIColors.textPrimary, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 8),
          Text(
            time,
            style: CITypography.caption.copyWith(color: CIColors.textSecondary, fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsList(RecommendationsState recState) {
    final recs = recState.recommendations;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CIColors.borderLight),
        boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🎯', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(
                'Top Recommendations',
                style: CITypography.h3.copyWith(fontSize: 15),
              ),
              const Spacer(),
              Text(
                'Ranked by annual CO₂e impact — ${recs.length} actions',
                style: CITypography.caption.copyWith(color: CIColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final rec = recs[index];
              final isApplied = recState.isApplied(rec.key);
              return _buildRecommendationCard(rec, index + 1, isApplied);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(RecommendationItem rec, int rank, bool isApplied) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isApplied ? const Color(0xFF86EFAC) : CIColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon container
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(rec.icon, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: 12),
              // Title & Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            rec.title,
                            style: CITypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Color(0xFF132A1C),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '$rank',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      rec.description,
                      style: CITypography.caption.copyWith(
                        color: CIColors.textSecondary,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Badges row
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _buildBadge(
                          label: '-${rec.estimatedSavingKgCo2ePerYear.toStringAsFixed(0)} kg CO₂e/yr',
                          bgColor: const Color(0xFFDCFCE7),
                          textColor: const Color(0xFF16A34A),
                        ),
                        _buildBadge(
                          label: '${rec.effortLevel} effort',
                          bgColor: rec.effortLevel == 'High'
                              ? const Color(0xFFFEE2E2)
                              : rec.effortLevel == 'Medium'
                                  ? const Color(0xFFFEF3C7)
                                  : const Color(0xFFDCFCE7),
                          textColor: rec.effortLevel == 'High'
                              ? const Color(0xFFDC2626)
                              : rec.effortLevel == 'Medium'
                                  ? const Color(0xFFD97706)
                                  : const Color(0xFF16A34A),
                        ),
                        if (rec.estimatedCostSavingUsdPerYear != null)
                          _buildBadge(
                            label: '💰 \$${rec.estimatedCostSavingUsdPerYear!.toStringAsFixed(0)}/yr saved',
                            bgColor: const Color(0xFFEFF6FF),
                            textColor: const Color(0xFF2563EB),
                          ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Action buttons
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            ref
                                .read(recommendationsProvider.notifier)
                                .applyRecommendation(rec.key);
                          },
                          icon: Icon(
                            isApplied ? Icons.check_circle_rounded : Icons.check,
                            size: 15,
                            color: Colors.white,
                          ),
                          label: Text(
                            isApplied ? 'Applied ✓' : 'Apply',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isApplied ? const Color(0xFF16A34A) : CIColors.forest800,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Added "${rec.title}" to target scenario simulation.')),
                            );
                          },
                          icon: const Icon(Icons.bolt_rounded, size: 14, color: CIColors.textSecondary),
                          label: const Text('Add to Scenario', style: TextStyle(color: CIColors.textSecondary, fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: CIColors.borderMedium),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ],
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

  Widget _buildBadge({
    required String label,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── 3. Emissions Log View (Matches Image 3) ──────────────────────────────────
  Widget _buildEmissionsLogView() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: CIColors.forest800,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(Icons.description_outlined, color: Colors.white, size: 32),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Emissions Log',
            style: CITypography.h2.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              'A detailed, filterable log of every activity you record — sortable by date, category, and CO₂e value. In development.',
              textAlign: TextAlign.center,
              style: CITypography.subtitle.copyWith(fontSize: 13.5, height: 1.5),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: const Text(
              '🚧 Work in Progress',
              style: TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Planned for Sprint 2 · Carbon Intelligence Platform',
            style: CITypography.caption.copyWith(color: CIColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ── 4. Placeholder View for other tabs ──────────────────────────────────────
  Widget _buildPlaceholderView({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: CIColors.forestBadgeBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: CIColors.forest800, size: 28),
          ),
          const SizedBox(height: 16),
          Text(title, style: CITypography.h2.copyWith(fontSize: 20)),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: CITypography.subtitle.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  // ── 5. Dark Green Sidebar (Matches Images 2, 3, 4) ──────────────────────────
  Widget _buildSidebar(dynamic user, {required bool isDrawer}) {
    final userName = (user?.fullName != null && user!.fullName.isNotEmpty)
        ? user.fullName
        : 'Kushagra Agarwal';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'K';

    return Container(
      color: const Color(0xFF132A1C),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3EDE6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.energy_savings_leaf_rounded,
                    size: 18,
                    color: CIColors.forest800,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Carbon Intelligence',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'PERSONAL SUITE',
                        style: TextStyle(
                          color: CIColors.forestBadge,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Color(0xFF1B3826), height: 1),

          // User Profile Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: const Color(0xFF2E583E),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 1),
                      const Text(
                        'Personal Account',
                        style: TextStyle(
                          color: Color(0xFF8FA996),
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Color(0xFF1B3826), height: 1),

          // Navigation Links
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildNavSectionHeader('MAIN'),
                _buildNavItem(
                  tab: PersonalNavTab.dashboard,
                  icon: Icons.grid_view_rounded,
                  label: 'Dashboard',
                  isDrawer: isDrawer,
                ),
                _buildNavItem(
                  tab: PersonalNavTab.emissionsLog,
                  icon: Icons.description_outlined,
                  label: 'Emissions Log',
                  isDrawer: isDrawer,
                ),
                _buildNavItem(
                  tab: PersonalNavTab.trends,
                  icon: Icons.show_chart_rounded,
                  label: 'Trends',
                  isDrawer: isDrawer,
                ),

                const SizedBox(height: 12),
                _buildNavSectionHeader('INSIGHTS'),
                _buildNavItem(
                  tab: PersonalNavTab.aiInsights,
                  icon: Icons.star_outline_rounded,
                  label: 'AI Insights',
                  badge: 'New',
                  isDrawer: isDrawer,
                ),
                _buildNavItem(
                  tab: PersonalNavTab.scenarios,
                  icon: Icons.bolt_rounded,
                  label: 'Scenarios',
                  isDrawer: isDrawer,
                ),
                _buildNavItem(
                  tab: PersonalNavTab.targets,
                  icon: Icons.track_changes_rounded,
                  label: 'Targets',
                  isDrawer: isDrawer,
                ),

                const SizedBox(height: 12),
                _buildNavSectionHeader('ACCOUNT'),
                _buildNavItem(
                  tab: PersonalNavTab.reports,
                  icon: Icons.download_rounded,
                  label: 'Reports',
                  isDrawer: isDrawer,
                ),
                _buildNavItem(
                  tab: PersonalNavTab.settings,
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  isDrawer: isDrawer,
                ),
              ],
            ),
          ),

          // Footer Info & Sign Out
          const Divider(color: Color(0xFF1B3826), height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Carbon Intelligence v1.0 · Sprint 1',
                        style: TextStyle(color: Color(0xFF8FA996), fontSize: 9.5),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '© 2026 Personal Suite',
                        style: TextStyle(color: Color(0xFF5D7A66), fontSize: 9),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Color(0xFFFCA5A5), size: 18),
                  tooltip: 'Sign Out',
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).logout();
                    if (mounted) context.go('/login');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF5D7A66),
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required PersonalNavTab tab,
    required IconData icon,
    required String label,
    String? badge,
    required bool isDrawer,
  }) {
    final isActive = _currentTab == tab;

    return InkWell(
      onTap: () {
        setState(() => _currentTab = tab);
        if (isDrawer) Navigator.of(context).pop();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1B3826) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: isActive
              ? const Border(left: BorderSide(color: Color(0xFF4ADE80), width: 3))
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 17,
              color: isActive ? Colors.white : const Color(0xFF8FA996),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isActive ? Colors.white : const Color(0xFFD1E0D6),
                  fontSize: 12.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0x2E4ADE80),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Color(0xFF4ADE80),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
