import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/ci_button.dart';
import 'package:carbon_intelligence/features/auth/presentation/controllers/auth_controller.dart';
import 'package:carbon_intelligence/features/personal/providers/personal_dashboard_controller.dart';
import '../widgets/kpi_summary_cards.dart';
import '../widgets/historical_chart_card.dart';
import '../widgets/carbon_breakdown_card.dart';
import '../widgets/activity_history_card.dart';
import '../widgets/add_activity_dialog.dart';
import 'package:carbon_intelligence/features/ai_recommendations/presentation/widgets/ai_recommendations_card.dart';

class PersonalDashboardPage extends ConsumerWidget {
  const PersonalDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final dashboardState = ref.watch(personalDashboardProvider);
    final isDesktop = context.isDesktop;

    return Scaffold(
      backgroundColor: CIColors.surfaceOffWhite,
      appBar: AppBar(
        backgroundColor: CIColors.forest800,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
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
            if (!context.isMobile) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: CIColors.forestBadgeBg,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'PERSONAL',
                  style: CITypography.badge.copyWith(fontSize: 9),
                ),
              ),
            ],
          ],
        ),
        actions: [
          // ── AI Insights shortcut ────────────────────────────────────────
          IconButton(
            icon: const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 20),
            tooltip: 'AI Insights',
            onPressed: () => context.go('/personal/insights'),
          ),
          // ── User avatar ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: CIColors.forestBadgeBg,
                    child: Text(
                      (user?.fullName.isNotEmpty ?? false)
                          ? user!.fullName[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (!context.isMobile) ...[
                    const SizedBox(width: 8),
                    Text(
                      user?.fullName ?? user?.email ?? '',
                      style: const TextStyle(
                        color: CIColors.forestTextLight,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // ── Logout ─────────────────────────────────────────────────────
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white, size: 18),
            tooltip: 'Sign Out',
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(personalDashboardProvider.notifier).loadDashboardData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 40 : 16,
            vertical: 24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting & Quick Action Row
                  if (context.isMobile)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personal Footprint Dashboard',
                          style: CITypography.h1.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Authoritative calculation & activity tracking for net-zero living.',
                          style: CITypography.subtitle.copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 14),
                        CIButton(
                          label: 'Log Activity',
                          icon: const Icon(Icons.add, size: 16, color: Colors.white),
                          height: 40,
                          onPressed: () => AddActivityDialog.show(context),
                        ),
                      ],
                    )
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Personal Footprint Dashboard',
                                style: CITypography.h1.copyWith(fontSize: 26),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Authoritative calculation & activity tracking for net-zero living.',
                                style: CITypography.subtitle.copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        CIButton(
                          label: 'Log Activity',
                          icon: const Icon(Icons.add, size: 16, color: Colors.white),
                          width: 160,
                          height: 40,
                          onPressed: () => AddActivityDialog.show(context),
                        ),
                      ],
                    ),

                  const SizedBox(height: 24),

                  // Error notification if API failed
                  if (dashboardState.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(CISpacing.radiusMd),
                        border: Border.all(color: const Color(0xFFFCA5A5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: CIColors.error, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              dashboardState.errorMessage!,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF991B1B)),
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref
                                .read(personalDashboardProvider.notifier)
                                .loadDashboardData(),
                            child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // KPI Summary Cards
                  KpiSummaryCards(
                    todayCarbon: dashboardState.todayCarbon,
                    breakdown: dashboardState.breakdown,
                    totalActivities: dashboardState.activities.length,
                    isLoading: dashboardState.isLoading,
                  ),

                  const SizedBox(height: 20),

                  // Visual Analytics Section: Historical Trend + Category Breakdown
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

                  // AI-Driven Recommendations (US-7 / Task-702)
                  const AiRecommendationsCard(),

                  const SizedBox(height: 20),

                  // Activity History List & Table
                  ActivityHistoryCard(
                    activities: dashboardState.activities,
                    isLoading: dashboardState.isLoading,
                    onDelete: (id) => ref
                        .read(personalDashboardProvider.notifier)
                        .deleteActivity(id),
                    onAddActivity: () => AddActivityDialog.show(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
