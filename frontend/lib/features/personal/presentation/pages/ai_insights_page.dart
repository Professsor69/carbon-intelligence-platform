/// AI Insights Page — Full-Screen Dedicated View
/// ===============================================
/// Task-701 / US-7
///
/// A standalone page accessible via the navigation rail / drawer.
/// Shows the full [AiRecommendationsCard] and a Critical Alerts section
/// in an expanded, readable layout — separate from the compact dashboard card.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../features/ai_recommendations/providers/recommendations_controller.dart';
import '../../../../features/ai_recommendations/presentation/widgets/ai_recommendations_card.dart';

class AiInsightsPage extends ConsumerWidget {
  const AiInsightsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final recState = ref.watch(recommendationsProvider);
    final isDesktop = context.isDesktop;

    return Scaffold(
      backgroundColor: CIColors.surfaceOffWhite,
      appBar: AppBar(
        backgroundColor: CIColors.forest800,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          tooltip: 'Back to Dashboard',
          onPressed: () => context.go('/personal/dashboard'),
        ),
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
                Icons.auto_awesome_rounded,
                size: 16,
                color: CIColors.forest800,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'AI Insights',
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
                  'US-7',
                  style: CITypography.badge.copyWith(fontSize: 9),
                ),
              ),
            ],
          ],
        ),
        actions: [
          // User avatar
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
          // Logout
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
        onRefresh: () =>
            ref.read(recommendationsProvider.notifier).loadRecommendations(),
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
                  // ── Page Header ────────────────────────────────────────────
                  _InsightsPageHeader(isPersonalized: recState.isPersonalized),
                  const SizedBox(height: 24),

                  // ── Critical Alerts ────────────────────────────────────────
                  if (!recState.isLoading && recState.hasData) ...[
                    _CriticalAlertsSection(state: recState),
                    const SizedBox(height: 24),
                  ],

                  // ── Full AI Recommendations Card ───────────────────────────
                  const AiRecommendationsCard(),

                  // ── Bottom hint ────────────────────────────────────────────
                  const SizedBox(height: 32),
                  _BottomHint(recState: recState),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Page Header ──────────────────────────────────────────────────────────────

class _InsightsPageHeader extends StatelessWidget {
  final bool isPersonalized;
  const _InsightsPageHeader({required this.isPersonalized});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [CIColors.forest800, CIColors.forest700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: CIColors.forest800.withOpacity(0.28),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          // Titles
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Insights & Recommendations',
                  style: CITypography.h2.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Heuristic engine · Personalised to your emission patterns · Task-701 / US-7',
                  style: CITypography.caption.copyWith(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPersonalized
                      ? Icons.check_circle_rounded
                      : Icons.info_outline_rounded,
                  color: isPersonalized
                      ? const Color(0xFF4ADE80)
                      : Colors.white70,
                  size: 14,
                ),
                const SizedBox(width: 5),
                Text(
                  isPersonalized ? 'Personalised' : 'Generic',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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

// ── Critical Alerts ──────────────────────────────────────────────────────────

class _CriticalAlertsSection extends StatelessWidget {
  final RecommendationsState state;
  const _CriticalAlertsSection({required this.state});

  @override
  Widget build(BuildContext context) {
    // Build alerts from recommendation data
    final topRec = state.recommendations.isNotEmpty
        ? state.recommendations.first
        : null;
    final totalSaving = state.recommendations
        .fold<double>(0, (sum, r) => sum + r.estimatedSavingKgCo2ePerYear);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Color(0xFFD97706), size: 18),
            const SizedBox(width: 8),
            Text(
              'Critical Alerts',
              style: CITypography.h3.copyWith(fontSize: 15),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _AlertCard(
          severity: _AlertSeverity.high,
          icon: Icons.trending_up_rounded,
          title: 'High-impact opportunities identified',
          description: topRec != null
              ? 'Your top action is "${topRec.title}" — could save ${topRec.estimatedSavingKgCo2ePerYear.toStringAsFixed(0)} kg CO₂e/year.'
              : 'Review your recommendations below to start reducing.',
        ),
        const SizedBox(height: 8),
        _AlertCard(
          severity: _AlertSeverity.medium,
          icon: Icons.savings_rounded,
          title: 'Total potential saving identified',
          description:
              '${totalSaving.toStringAsFixed(0)} kg CO₂e/year across ${state.recommendations.length} personalised recommendations.',
        ),
        const SizedBox(height: 8),
        _AlertCard(
          severity: _AlertSeverity.info,
          icon: Icons.track_changes_rounded,
          title: 'Apply recommendations to track impact',
          description:
              'Tap "Apply" on any recommendation to begin tracking its real-world emission reduction.',
        ),
      ],
    );
  }
}

enum _AlertSeverity { high, medium, info }

class _AlertCard extends StatelessWidget {
  final _AlertSeverity severity;
  final IconData icon;
  final String title;
  final String description;

  const _AlertCard({
    required this.severity,
    required this.icon,
    required this.title,
    required this.description,
  });

  Color get _bg => switch (severity) {
        _AlertSeverity.high   => const Color(0xFFFEF2F2),
        _AlertSeverity.medium => const Color(0xFFFFFBEB),
        _AlertSeverity.info   => const Color(0xFFEFF6FF),
      };

  Color get _border => switch (severity) {
        _AlertSeverity.high   => const Color(0xFFFCA5A5),
        _AlertSeverity.medium => const Color(0xFFFDE68A),
        _AlertSeverity.info   => const Color(0xFFBFDBFE),
      };

  Color get _iconColor => switch (severity) {
        _AlertSeverity.high   => const Color(0xFFDC2626),
        _AlertSeverity.medium => const Color(0xFFD97706),
        _AlertSeverity.info   => const Color(0xFF2563EB),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(CISpacing.radiusMd),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: _iconColor, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: CITypography.bodyMedium.copyWith(
                    fontSize: 13,
                    color: CIColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: CITypography.bodyMuted.copyWith(
                    fontSize: 12,
                    height: 1.5,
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

// ── Bottom hint ──────────────────────────────────────────────────────────────

class _BottomHint extends StatelessWidget {
  final RecommendationsState recState;
  const _BottomHint({required this.recState});

  @override
  Widget build(BuildContext context) {
    final appliedCount = recState.appliedThisSession.length +
        recState.recommendations.where((r) => r.isApplied).length;

    if (appliedCount == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(CISpacing.radiusMd),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF16A34A), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$appliedCount recommendation${appliedCount > 1 ? 's' : ''} applied — impact tracking active. '
              'Check back after logging more activities to see results.',
              style: CITypography.bodyMuted.copyWith(
                color: const Color(0xFF166534),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
