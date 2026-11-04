import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../views/financial_analysis_tab_view.dart';
import '../views/hotspot_detection_tab_view.dart';
import '../views/data_ingestion_tab_view.dart';
import '../views/emission_factors_tab_view.dart';
import '../views/carbon_accounting_tab_view.dart';
import '../views/carbon_intelligence_tab_view.dart';
import '../views/decarbonization_strategy_tab_view.dart';

enum EnterpriseTab {
  decarbonizationStrategy,
  carbonIntelligence,
  accountingEngine,
  dataIngestion,
  emissionFactors,
  hotspotDetection,
  financialAnalysis,
  overview,
  scopes,
  compliance,
}

class EnterpriseDashboardPage extends ConsumerStatefulWidget {
  const EnterpriseDashboardPage({super.key});

  @override
  ConsumerState<EnterpriseDashboardPage> createState() => _EnterpriseDashboardPageState();
}

class _EnterpriseDashboardPageState extends ConsumerState<EnterpriseDashboardPage> {
  EnterpriseTab _currentTab = EnterpriseTab.dataIngestion;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final primaryMembership =
        user?.memberships.isNotEmpty ?? false ? user!.memberships.first : null;

    return Scaffold(
      backgroundColor: CIColors.surfaceOffWhite,
      appBar: AppBar(
        backgroundColor: CIColors.forest800,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFE3EDE6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.energy_savings_leaf_rounded,
                size: 18,
                color: CIColors.forest800,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Carbon Intelligence',
              style: CITypography.h3.copyWith(color: Colors.white),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: CIColors.forestBadgeBg,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'ENTERPRISE SUITE',
                style: CITypography.badge.copyWith(fontSize: 10),
              ),
            ),
          ],
        ),
        actions: [
          // Switch to Personal Dashboard Button
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: OutlinedButton.icon(
              onPressed: () => context.go('/personal/dashboard'),
              icon: const Icon(Icons.person_outline_rounded, size: 15, color: Colors.white),
              label: const Text(
                'Personal View (US-01)',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user?.fullName.isNotEmpty ?? false ? user!.fullName : 'Enterprise Admin',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      primaryMembership?.role ?? 'ADMIN',
                      style: const TextStyle(
                        color: CIColors.forestBadge,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white, size: 20),
            tooltip: 'Sign Out',
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Sub-header with Organization Info & Navigation Tabs ───────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: CIColors.forestBadgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.apartment_rounded, color: CIColors.forest800, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          primaryMembership?.organizationName ?? 'Acme Enterprise Holdings',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const Text(
                          'Enterprise Administrator Workspace • Multi-Tenant Isolated',
                          style: TextStyle(fontSize: 10.5, color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                // Navigation Tabs
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildTabPill(
                          tab: EnterpriseTab.decarbonizationStrategy,
                          icon: Icons.track_changes_rounded,
                          label: 'Decarbonization Strategy',
                          badge: 'Phase 5',
                        ),
                        const SizedBox(width: 6),
                        _buildTabPill(
                          tab: EnterpriseTab.carbonIntelligence,
                          icon: Icons.insights_rounded,
                          label: 'Carbon Intelligence',
                          badge: 'Phase 4',
                        ),
                        const SizedBox(width: 6),
                        _buildTabPill(
                          tab: EnterpriseTab.accountingEngine,
                          icon: Icons.calculate_rounded,
                          label: 'Accounting Engine',
                          badge: 'Phase 3',
                        ),
                        const SizedBox(width: 6),
                        _buildTabPill(
                          tab: EnterpriseTab.dataIngestion,
                          icon: Icons.cloud_sync_rounded,
                          label: 'Data Ingestion',
                          badge: 'Phase 2',
                        ),
                        const SizedBox(width: 6),
                        _buildTabPill(
                          tab: EnterpriseTab.emissionFactors,
                          icon: Icons.menu_book_rounded,
                          label: 'Emission Factors',
                          badge: 'Registry',
                        ),
                        const SizedBox(width: 6),
                        _buildTabPill(
                          tab: EnterpriseTab.hotspotDetection,
                          icon: Icons.local_fire_department_rounded,
                          label: 'Hotspot Detection',
                          badge: 'US-03',
                        ),
                        const SizedBox(width: 6),
                        _buildTabPill(
                          tab: EnterpriseTab.financialAnalysis,
                          icon: Icons.price_change_rounded,
                          label: 'Financial Analysis',
                          badge: 'US-02',
                        ),
                        const SizedBox(width: 6),
                        _buildTabPill(
                          tab: EnterpriseTab.overview,
                          icon: Icons.dashboard_outlined,
                          label: 'Overview',
                        ),
                        const SizedBox(width: 6),
                        _buildTabPill(
                          tab: EnterpriseTab.scopes,
                          icon: Icons.bolt_outlined,
                          label: 'Scope 1, 2 & 3',
                        ),
                        const SizedBox(width: 6),
                        _buildTabPill(
                          tab: EnterpriseTab.compliance,
                          icon: Icons.verified_outlined,
                          label: 'Compliance',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // ── Active Tab View ───────────────────────────────────────────────
          Expanded(
            child: _buildCurrentTabContent(primaryMembership, user),
          ),
        ],
      ),
    );
  }

  Widget _buildTabPill({
    required EnterpriseTab tab,
    required IconData icon,
    required String label,
    String? badge,
  }) {
    final isSelected = _currentTab == tab;

    return InkWell(
      onTap: () => setState(() => _currentTab = tab),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? CIColors.forestBadgeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? const Color(0xFF86EFAC) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? CIColors.forest800 : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? CIColors.forest800 : const Color(0xFF4B5563),
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? CIColors.forest800 : const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : const Color(0xFF4B5563),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentTabContent(dynamic primaryMembership, dynamic user) {
    switch (_currentTab) {
      case EnterpriseTab.decarbonizationStrategy:
        return DecarbonizationStrategyTabView(
          organizationId: primaryMembership?.organizationId ?? '',
        );
      case EnterpriseTab.carbonIntelligence:
        return const CarbonIntelligenceTabView();
      case EnterpriseTab.dataIngestion:
        return const DataIngestionTabView();
      case EnterpriseTab.emissionFactors:
        return const EmissionFactorsTabView();
      case EnterpriseTab.hotspotDetection:
        return const HotspotDetectionTabView();
      case EnterpriseTab.financialAnalysis:
        return const FinancialAnalysisTabView();
      case EnterpriseTab.accountingEngine:
      case EnterpriseTab.overview:
      case EnterpriseTab.scopes:
        return const CarbonAccountingTabView();
      case EnterpriseTab.compliance:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CICard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${primaryMembership?.organizationName ?? "Acme Enterprise"} Overview',
                          style: CITypography.h2,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Role: ${primaryMembership?.role ?? "ADMIN"} • Single-tenant isolation with multi-region carbon tax compliance.',
                          style: CITypography.bodyMuted,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => setState(() => _currentTab = EnterpriseTab.financialAnalysis),
                          icon: const Icon(Icons.price_change_rounded, size: 16),
                          label: const Text('Open US-02 Financial Analysis Tab'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CIColors.forest800,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}
