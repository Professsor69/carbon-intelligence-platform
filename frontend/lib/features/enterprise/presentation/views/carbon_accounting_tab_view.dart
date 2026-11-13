import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../models/emissions_ledger_model.dart';
import '../../providers/enterprise_accounting_controller.dart';

class CarbonAccountingTabView extends ConsumerStatefulWidget {
  const CarbonAccountingTabView({super.key});

  @override
  ConsumerState<CarbonAccountingTabView> createState() =>
      _CarbonAccountingTabViewState();
}

class _CarbonAccountingTabViewState
    extends ConsumerState<CarbonAccountingTabView> {
  final TextEditingController _periodController = TextEditingController(
    text: 'ALL',
  );
  final TextEditingController _recalcReasonController = TextEditingController();
  String _selectedGwp = 'AR6';
  bool _includeUnverified = false;
  int _selectedAccountingSubTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authControllerProvider).user;
      final orgId = user?.memberships.isNotEmpty ?? false
          ? user!.memberships.first.organizationId
          : '';
      if (orgId.isNotEmpty) {
        ref
            .read(enterpriseAccountingControllerProvider.notifier)
            .loadDashboardData(orgId);
      }
    });
  }

  @override
  void dispose() {
    _periodController.dispose();
    _recalcReasonController.dispose();
    super.dispose();
  }

  String _getOrgId() {
    final user = ref.read(authControllerProvider).user;
    return user?.memberships.isNotEmpty ?? false
        ? user!.memberships.first.organizationId
        : '';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(enterpriseAccountingControllerProvider);
    final orgId = _getOrgId();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header & Action Bar ─────────────────────────────────────────
              _buildHeaderBar(state, orgId),
              const SizedBox(height: 16),

              // ── Status Messages ─────────────────────────────────────────────
              if (state.errorMessage != null) ...[
                _buildMessageBanner(
                  message: state.errorMessage!,
                  isError: true,
                  onClose: () => ref
                      .read(enterpriseAccountingControllerProvider.notifier)
                      .clearAlerts(),
                ),
                const SizedBox(height: 16),
              ],
              if (state.successMessage != null) ...[
                _buildMessageBanner(
                  message: state.successMessage!,
                  isError: false,
                  onClose: () => ref
                      .read(enterpriseAccountingControllerProvider.notifier)
                      .clearAlerts(),
                ),
                const SizedBox(height: 16),
              ],
              if (state.ledgerEntries.isEmpty &&
                  state.activities.isNotEmpty) ...[
                _buildInjectedActivitiesPromptBanner(state, orgId),
                const SizedBox(height: 16),
              ],

              // ── Genuine Loading State ───────────────────────────────────────
              if (state.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: CIColors.forest800),
                        SizedBox(height: 12),
                        Text(
                          'Computing GHG Protocol inventory & querying canonical ledger...',
                          style: TextStyle(
                            color: CIColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                // ── Headline KPI Summary Cards ────────────────────────────────
                _buildKpiCards(state),
                const SizedBox(height: 24),

                // ── Scope 2 Dual-Method Comparison Panel ───────────────────────
                _buildScope2ComparisonPanel(state),
                const SizedBox(height: 24),

                // ── Scopes 1, 2 & 3 Breakdown Cards ────────────────────────────
                _buildScopeBreakdownSection(state),
                const SizedBox(height: 24),

                // ── Canonical Emissions Ledger ────────────────────────────────
                _buildLedgerTableSection(state, orgId),
                const SizedBox(height: 24),

                // ── Calculation Runs Audit History ────────────────────────────
                _buildCalculationRunsSection(state),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBar(EnterpriseAccountingState state, String orgId) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CIColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 650;
              final titleSection = Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: CIColors.forestBadgeBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.calculate_rounded,
                      color: CIColors.forest800,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GHG Protocol Carbon Accounting Engine',
                          style: CITypography.h2,
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Deterministic accounting • Scope 1, 2 (Dual Method) & 3 • Canonical Ledger',
                          style: TextStyle(
                            fontSize: 12,
                            color: CIColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final actionButtons = Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: state.isCalculating
                        ? null
                        : () => _showRecalculationDialog(context, orgId),
                    icon: const Icon(
                      Icons.history_rounded,
                      size: 16,
                      color: CIColors.forest800,
                    ),
                    label: const Text('Recalculate Period'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CIColors.forest800,
                      side: const BorderSide(color: CIColors.forest800),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: state.isCalculating
                        ? null
                        : () => _showCalculationDialog(context, orgId),
                    icon: state.isCalculating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text(
                      state.isCalculating
                          ? 'Calculating...'
                          : 'Run Inventory Calculation',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CIColors.forest800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleSection,
                    const SizedBox(height: 14),
                    actionButtons,
                  ],
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: titleSection),
                  const SizedBox(width: 16),
                  actionButtons,
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: CIColors.borderLight),
          const SizedBox(height: 16),
          // Filter Row: Reporting Period & Boundary Consolidation Method
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Reporting Period Selector (Dynamic from DB activities & ledger)
              LayoutBuilder(
                builder: (context, constraints) {
                  final Set<String> discoveredPeriods = {'ALL'};
                  for (final a in state.activities) {
                    if (a.reportingPeriod != null &&
                        a.reportingPeriod!.isNotEmpty) {
                      discoveredPeriods.add(a.reportingPeriod!);
                    }
                  }
                  for (final l in state.ledgerEntries) {
                    if (l.reportingPeriod.isNotEmpty) {
                      discoveredPeriods.add(l.reportingPeriod);
                    }
                  }
                  final otherPeriods =
                      discoveredPeriods.where((p) => p != 'ALL').toList()
                        ..sort((a, b) => b.compareTo(a));
                  final allPeriodsList = ['ALL', ...otherPeriods];
                  final currentVal =
                      allPeriodsList.contains(state.selectedPeriod)
                      ? state.selectedPeriod
                      : 'ALL';

                  Widget periodDropdown({required bool isExpanded}) {
                    return DropdownButton<String>(
                      value: currentVal,
                      isDense: true,
                      isExpanded: isExpanded,
                      underline: const SizedBox(),
                      items: allPeriodsList.map((p) {
                        return DropdownMenuItem(
                          value: p,
                          child: Text(
                            p == 'ALL' ? 'All Historical Periods' : p,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          ref
                              .read(
                                enterpriseAccountingControllerProvider.notifier,
                              )
                              .setPeriodFilter(orgId, val);
                        }
                      },
                    );
                  }

                  if (constraints.maxWidth < 650) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Reporting Period:',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth,
                          child: periodDropdown(isExpanded: true),
                        ),
                      ],
                    );
                  }

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Reporting Period:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      periodDropdown(isExpanded: false),
                    ],
                  );
                },
              ),
              // Consolidation Boundary Method
              LayoutBuilder(
                builder: (context, constraints) {
                  Widget consolidationDropdown({required bool isExpanded}) {
                    return DropdownButton<String>(
                      value: state.selectedConsolidation,
                      isDense: true,
                      isExpanded: isExpanded,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(
                          value: 'OPERATIONAL_CONTROL',
                          child: Text('Operational Control (100%)'),
                        ),
                        DropdownMenuItem(
                          value: 'FINANCIAL_CONTROL',
                          child: Text('Financial Control (100%)'),
                        ),
                        DropdownMenuItem(
                          value: 'EQUITY_SHARE',
                          child: Text('Equity Share (Pro-rata %)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          ref
                              .read(
                                enterpriseAccountingControllerProvider.notifier,
                              )
                              .setConsolidationMethod(orgId, val);
                        }
                      },
                    );
                  }

                  if (constraints.maxWidth < 650) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Consolidation Boundary:',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth,
                          child: consolidationDropdown(isExpanded: true),
                        ),
                      ],
                    );
                  }

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Consolidation Boundary:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      consolidationDropdown(isExpanded: false),
                    ],
                  );
                },
              ),
              // Refresh Button
              IconButton(
                onPressed: () => ref
                    .read(enterpriseAccountingControllerProvider.notifier)
                    .loadDashboardData(orgId),
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 20,
                  color: CIColors.forest800,
                ),
                tooltip: 'Refresh Inventory',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCards(EnterpriseAccountingState state) {
    final s = state.summary;
    double totalLoc = s?.totalEmissionsLocationTco2e ?? 0.0;
    double totalMkt = s?.totalEmissionsMarketTco2e ?? 0.0;
    double s1 = s?.scope1Tco2e ?? 0.0;
    double s2Loc = s?.scope2LocationTco2e ?? 0.0;
    double s3 = s?.scope3Tco2e ?? 0.0;

    // Direct fallback calculation from loaded active ledger entries if summary hasn't populated yet
    if (totalLoc == 0.0 && state.ledgerEntries.isNotEmpty) {
      for (final e in state.ledgerEntries) {
        if (e.scope == 'SCOPE_1') {
          s1 += e.emissionsTco2e;
        } else if (e.scope == 'SCOPE_2_LOCATION') {
          s2Loc += e.emissionsTco2e;
        } else if (e.scope == 'SCOPE_2_MARKET') {
          totalMkt += e.emissionsTco2e;
        } else if (e.scope == 'SCOPE_3') {
          s3 += e.emissionsTco2e;
        }
      }
      totalLoc = s1 + s2Loc + s3;
      if (totalMkt == 0.0) totalMkt = s1 + s2Loc + s3;
    }

    return Builder(
      builder: (context) {
        final screenWidth = MediaQuery.sizeOf(context).width;
        final availableWidth = (screenWidth > 1248 ? 1200.0 : screenWidth - 48)
            .clamp(280.0, 1200.0);
        final cardWidth = (availableWidth - 64) / 5;
        final responsiveWidth = cardWidth > 200
            ? cardWidth
            : (availableWidth < 600
                  ? availableWidth
                  : (availableWidth - 16) / 2);
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            // Total Location-Based
            _buildMetricCard(
              width: responsiveWidth,
              title: 'TOTAL LOCATION-BASED',
              value: '${totalLoc.toStringAsFixed(2)} tCO2e',
              subtitle: 'Official Inventory (Grid Baseline)',
              icon: Icons.public_rounded,
              accentColor: CIColors.forest800,
              badge: 'Headline Metric',
            ),
            // Scope 1 (Direct)
            _buildMetricCard(
              width: responsiveWidth,
              title: 'SCOPE 1 (DIRECT)',
              value: '${s1.toStringAsFixed(2)} tCO2e',
              subtitle: 'Combustion, Mobile & Fugitive',
              icon: Icons.local_fire_department_rounded,
              accentColor: const Color(0xFF2563EB),
              badge: 'Direct Control',
            ),
            // Scope 2 (Purchased Electricity)
            _buildMetricCard(
              width: responsiveWidth,
              title: 'SCOPE 2 (ELECTRICITY)',
              value: '${s2Loc.toStringAsFixed(2)} tCO2e',
              subtitle: 'Grid Purchased Electricity & Steam',
              icon: Icons.bolt_rounded,
              accentColor: const Color(0xFFD97706),
              badge: 'Indirect Energy',
            ),
            // Scope 3 (Value Chain)
            _buildMetricCard(
              width: responsiveWidth,
              title: 'SCOPE 3 (VALUE CHAIN)',
              value: '${s3.toStringAsFixed(2)} tCO2e',
              subtitle: 'All 15 GHG Protocol Categories',
              icon: Icons.account_tree_rounded,
              accentColor: const Color(0xFF7C3AED),
              badge: 'Upstream & Downstream',
            ),
            // Total Market-Based
            _buildMetricCard(
              width: responsiveWidth,
              title: 'TOTAL MARKET-BASED',
              value: '${totalMkt.toStringAsFixed(2)} tCO2e',
              subtitle: 'Contractual PPA / REC Net Total',
              icon: Icons.electric_bolt_rounded,
              accentColor: const Color(0xFF059669),
              badge: 'Instruments Active',
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard({
    required double width,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    String? badge,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CIColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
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
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: CIColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, size: 20, color: accentColor),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: CIColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: CIColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScope2ComparisonPanel(EnterpriseAccountingState state) {
    final comp = state.scope2Comparison;
    double loc = comp?.locationBasedTco2e ?? 0.0;
    double mkt = comp?.marketBasedTco2e ?? 0.0;
    double variance = comp?.varianceTco2e ?? 0.0;
    double varPct = comp?.variancePercentage ?? 0.0;
    final instruments = comp?.instrumentsUsed ?? [];

    if (loc == 0.0 && state.ledgerEntries.isNotEmpty) {
      for (final e in state.ledgerEntries) {
        if (e.scope == 'SCOPE_2_LOCATION') loc += e.emissionsTco2e;
        if (e.scope == 'SCOPE_2_MARKET') mkt += e.emissionsTco2e;
      }
      variance = loc - mkt;
      varPct = loc > 0 ? (variance / loc * 100.0) : 0.0;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD1FAE5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 650;
              final titleSection = Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.compare_arrows_rounded,
                      color: Color(0xFF047857),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Scope 2 Dual-Method Comparison',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: CIColors.textPrimary,
                          ),
                        ),
                        Text(
                          'GHG Protocol Dual-Reporting (Location vs Market)',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: CIColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final badgeSection = Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: Color(0xFF059669),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${instruments.length} Market Instruments Verified',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ),
                  ],
                ),
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleSection,
                    const SizedBox(height: 10),
                    badgeSection,
                  ],
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: titleSection),
                  const SizedBox(width: 12),
                  badgeSection,
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          // Alert: Dual Reporting Rule
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: Color(0xFFD97706),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Dual-Reporting Rule: Location-Based and Market-Based accounting are reported side-by-side to reflect both grid carbon intensity and contractual renewable energy claims. They must NEVER be added together.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF92400E)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Comparison Details
          Builder(
            builder: (context) {
              final screenWidth = MediaQuery.sizeOf(context).width;
              final isNarrow = screenWidth < 700;

              final locBox = Container(
                width: isNarrow ? double.infinity : null,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: CIColors.surfaceOffWhite,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: CIColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'LOCATION-BASED METHOD',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: CIColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${loc.toStringAsFixed(3)} tCO2e',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: CIColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Grid Average Factor (India CEA / Regional Baseline)',
                      style: TextStyle(
                        fontSize: 11,
                        color: CIColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );

              final mktBox = Container(
                width: isNarrow ? double.infinity : null,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MARKET-BASED METHOD',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF15803D),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${mkt.toStringAsFixed(3)} tCO2e',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF166534),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      instruments.isNotEmpty
                          ? 'Contracts: ${instruments.join(", ")}'
                          : 'Residual Grid Factor applied',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              );

              final redBox = Container(
                width: isNarrow ? double.infinity : null,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: CIColors.surfaceOffWhite,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: CIColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CONTRACTUAL REDUCTION',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: CIColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${variance.toStringAsFixed(3)} tCO2e (${varPct.toStringAsFixed(1)}%)',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF047857),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Emissions avoided via PPAs, RECs & Green Tariffs',
                      style: TextStyle(
                        fontSize: 11,
                        color: CIColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );

              if (isNarrow) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    locBox,
                    const SizedBox(height: 12),
                    mktBox,
                    const SizedBox(height: 12),
                    redBox,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: locBox),
                  const SizedBox(width: 16),
                  Expanded(child: mktBox),
                  const SizedBox(width: 16),
                  Expanded(child: redBox),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScopeBreakdownSection(EnterpriseAccountingState state) {
    final s = state.summary;
    final s1Map = Map<String, double>.from(s?.scope1Breakdown ?? {});
    final s2Map = Map<String, double>.from(s?.scope2LocationBreakdown ?? {});
    final s3Map = Map<String, double>.from(s?.scope3Breakdown ?? {});

    if (s2Map.isEmpty && state.ledgerEntries.isNotEmpty) {
      for (final e in state.ledgerEntries) {
        if (e.scope == 'SCOPE_2_LOCATION') {
          s2Map[e.category] = (s2Map[e.category] ?? 0.0) + e.emissionsTco2e;
        } else if (e.scope == 'SCOPE_1') {
          s1Map[e.category] = (s1Map[e.category] ?? 0.0) + e.emissionsTco2e;
        } else if (e.scope == 'SCOPE_3') {
          s3Map[e.category] = (s3Map[e.category] ?? 0.0) + e.emissionsTco2e;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Scope 1, 2 & 3 Category Breakdown',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: CIColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) {
            final screenWidth = MediaQuery.sizeOf(context).width;
            final isNarrow = screenWidth < 700;
            final scope1 = _buildBreakdownCard(
              title: 'Scope 1: Direct Combustion & Processes',
              color: const Color(0xFF2563EB),
              items: [
                MapEntry(
                  'Stationary Combustion',
                  s1Map['STATIONARY_COMBUSTION'] ?? 0.0,
                ),
                MapEntry(
                  'Mobile Combustion',
                  s1Map['MOBILE_COMBUSTION'] ?? 0.0,
                ),
                MapEntry(
                  'Fugitive Emissions',
                  s1Map['FUGITIVE_EMISSIONS'] ?? 0.0,
                ),
                MapEntry(
                  'Process Emissions',
                  s1Map['PROCESS_EMISSIONS'] ?? 0.0,
                ),
              ],
            );
            final scope2 = _buildBreakdownCard(
              title: 'Scope 2: Purchased Energy (Location-Based)',
              color: const Color(0xFFD97706),
              items: [
                MapEntry(
                  'Purchased Electricity',
                  s2Map['PURCHASED_ELECTRICITY'] ?? 0.0,
                ),
                MapEntry('Purchased Steam', s2Map['PURCHASED_STEAM'] ?? 0.0),
                MapEntry(
                  'Purchased Heating',
                  s2Map['PURCHASED_HEATING'] ?? 0.0,
                ),
                MapEntry(
                  'Purchased Cooling',
                  s2Map['PURCHASED_COOLING'] ?? 0.0,
                ),
              ],
            );

            if (isNarrow) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [scope1, const SizedBox(height: 16), scope2],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: scope1),
                const SizedBox(width: 16),
                Expanded(child: scope2),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        // Scope 3: All 15 Categories Container
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: CIColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final title = Row(
                    children: [
                      const Icon(
                        Icons.category_rounded,
                        size: 18,
                        color: Color(0xFF7C3AED),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Scope 3: Complete 15 GHG Protocol Value Chain Categories',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: CIColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  );
                  final total = Text(
                    'Total Scope 3: ${(s?.scope3Tco2e ?? 0.0).toStringAsFixed(3)} tCO2e',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7C3AED),
                    ),
                  );

                  if (constraints.maxWidth < 500) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [title, const SizedBox(height: 6), total],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: title),
                      const SizedBox(width: 12),
                      total,
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.sizeOf(context).width < 600
                      ? 1
                      : (MediaQuery.sizeOf(context).width < 1000 ? 2 : 3),
                  mainAxisExtent: 44,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 8,
                ),
                itemCount: _scope3DisplayList.length,
                itemBuilder: (context, idx) {
                  final catInfo = _scope3DisplayList[idx];
                  final val = s3Map[catInfo.key] ?? 0.0;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: val > 0
                          ? const Color(0xFFF5F3FF)
                          : CIColors.surfaceOffWhite,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: val > 0
                            ? const Color(0xFFDDD6FE)
                            : CIColors.borderLight,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            catInfo.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: val > 0
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: val > 0
                                  ? const Color(0xFF5B21B6)
                                  : CIColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${val.toStringAsFixed(2)} t',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: val > 0
                                ? const Color(0xFF6D28D9)
                                : CIColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBreakdownCard({
    required String title,
    required Color color,
    required List<MapEntry<String, double>> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CIColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: CIColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map(
            (entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 12,
                        color: CIColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${entry.value.toStringAsFixed(3)} tCO2e',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: CIColors.textPrimary,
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

  Widget _buildLedgerTableSection(
    EnterpriseAccountingState state,
    String orgId,
  ) {
    final entries = state.ledgerEntries;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CIColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-Tab Switcher: Canonical Ledger vs Injected Activities
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: MediaQuery.sizeOf(context).width < 600
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.receipt_long_rounded, size: 15),
                          Text('Canonical Emissions Ledger ()'),
                        ],
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.receipt_long_rounded, size: 15),
                          const SizedBox(width: 6),
                          Text('Canonical Emissions Ledger ()'),
                        ],
                      ),
                selected: _selectedAccountingSubTab == 0,
                selectedColor: CIColors.forestBadgeBg,
                labelStyle: TextStyle(
                  color: _selectedAccountingSubTab == 0
                      ? CIColors.forest800
                      : CIColors.textSecondary,
                  fontWeight: _selectedAccountingSubTab == 0
                      ? FontWeight.w700
                      : FontWeight.w500,
                  fontSize: 12,
                ),
                onSelected: (_) =>
                    setState(() => _selectedAccountingSubTab = 0),
              ),
              ChoiceChip(
                label: MediaQuery.sizeOf(context).width < 600
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.cloud_done_rounded, size: 15),
                          Text('Injected Operational Activities ()'),
                        ],
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_done_rounded, size: 15),
                          const SizedBox(width: 6),
                          Text('Injected Operational Activities ()'),
                        ],
                      ),
                selected: _selectedAccountingSubTab == 1,
                selectedColor: CIColors.forestBadgeBg,
                labelStyle: TextStyle(
                  color: _selectedAccountingSubTab == 1
                      ? CIColors.forest800
                      : CIColors.textSecondary,
                  fontWeight: _selectedAccountingSubTab == 1
                      ? FontWeight.w700
                      : FontWeight.w500,
                  fontSize: 12,
                ),
                onSelected: (_) =>
                    setState(() => _selectedAccountingSubTab = 1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: CIColors.borderLight),
          const SizedBox(height: 16),
          if (_selectedAccountingSubTab == 1)
            _buildInjectedActivitiesTable(state, orgId)
          else ...[
            // Table Toolbar
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 700;
                final titleSection = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Canonical Emissions Ledger',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: CIColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Immutable ledger of deterministic calculations • ${entries.length} entries matching criteria',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: CIColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                );

                final filterControls = Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Scope Pill Filter
                    Container(
                      decoration: BoxDecoration(
                        color: CIColors.surfaceOffWhite,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: CIColors.borderLight),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: DropdownButton<String>(
                        value: state.selectedScope,
                        underline: const SizedBox(),
                        isDense: true,
                        items: const [
                          DropdownMenuItem(
                            value: 'ALL',
                            child: Text(
                              'All Scopes',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'SCOPE_1',
                            child: Text(
                              'Scope 1',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'SCOPE_2_LOCATION',
                            child: Text(
                              'Scope 2 (Loc)',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'SCOPE_2_MARKET',
                            child: Text(
                              'Scope 2 (Mkt)',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'SCOPE_3',
                            child: Text(
                              'Scope 3',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            ref
                                .read(
                                  enterpriseAccountingControllerProvider
                                      .notifier,
                                )
                                .setScopeFilter(orgId, val);
                          }
                        },
                      ),
                    ),
                    // Active Only Toggle
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Active Only',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Switch(
                          value: state.activeOnly,
                          activeThumbColor: CIColors.forest800,
                          onChanged: (val) {
                            ref
                                .read(
                                  enterpriseAccountingControllerProvider
                                      .notifier,
                                )
                                .setActiveOnlyFilter(orgId, val);
                          },
                        ),
                      ],
                    ),
                  ],
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleSection,
                      const SizedBox(height: 12),
                      filterControls,
                    ],
                  );
                }

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: titleSection),
                    const SizedBox(width: 12),
                    filterControls,
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            // Empty State
            if (entries.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40),
                decoration: BoxDecoration(
                  color: CIColors.surfaceOffWhite,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.receipt_long_rounded,
                      size: 36,
                      color: CIColors.textMuted,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'No ledger entries recorded for this filter criteria.',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: CIColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Run inventory calculation above to generate official ledger records from verified activities.',
                      style: TextStyle(
                        fontSize: 12,
                        color: CIColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => _showCalculationDialog(context, orgId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CIColors.forest800,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Calculate Now'),
                    ),
                  ],
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    CIColors.surfaceOffWhite,
                  ),
                  columnSpacing: 18,
                  horizontalMargin: 12,
                  columns: const [
                    DataColumn(
                      label: Text(
                        'Period / Date',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Scope',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Category',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Raw Activity',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Normalized',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Emission Factor & Source',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'tCO2e',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Method',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Status',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Provenance',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                  rows: entries.map((e) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            e.reportingPeriod,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        DataCell(_buildScopeBadge(e.scope)),
                        DataCell(
                          Text(
                            e.subcategory ?? e.category,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${e.originalQuantity.toStringAsFixed(1)} ${e.originalUnit}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${e.normalizedQuantity.toStringAsFixed(1)} ${e.normalizedUnit}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${e.factorSource} (v${e.emissionFactorVersion})',
                            style: const TextStyle(fontSize: 11.5),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DataCell(
                          Text(
                            e.emissionsTco2e.toStringAsFixed(4),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            e.calculationMethod,
                            style: const TextStyle(
                              fontSize: 11,
                              color: CIColors.textSecondary,
                            ),
                          ),
                        ),
                        DataCell(_buildStatusBadge(e)),
                        DataCell(
                          IconButton(
                            icon: const Icon(
                              Icons.remove_red_eye_outlined,
                              size: 18,
                              color: CIColors.forest800,
                            ),
                            tooltip: 'View Calculation Provenance',
                            onPressed: () => _showProvenanceDialog(context, e),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildInjectedActivitiesPromptBanner(
    EnterpriseAccountingState state,
    String orgId,
  ) {
    final verifiedCount = state.activities
        .where((a) => a.reviewStatus == 'VERIFIED')
        .length;
    final totalCount = state.activities.length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF86EFAC)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.insights_rounded,
            color: Color(0xFF15803D),
            size: 24,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Injected Operational Activities Ready ( total,  verified)',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF15803D),
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Your injected activity records are stored in the database. Run GHG Protocol calculation to generate canonical emissions ledger entries and power Carbon Intelligence.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF166534)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: state.isCalculating
                ? null
                : () async {
                    await ref
                        .read(enterpriseAccountingControllerProvider.notifier)
                        .triggerCalculation(
                          orgId: orgId,
                          reportingPeriod: 'ALL',
                          includeUnverified: true,
                        );
                  },
            icon: const Icon(Icons.play_arrow_rounded, size: 16),
            label: const Text('Calculate All Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF15803D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityStatusBadge(String status) {
    Color bg = const Color(0xFFFEF3C7);
    Color fg = const Color(0xFFB45309);
    if (status == 'VERIFIED') {
      bg = const Color(0xFFECFDF5);
      fg = const Color(0xFF047857);
    } else if (status == 'REJECTED') {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFFB91C1C);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }

  Widget _buildInjectedActivitiesTable(
    EnterpriseAccountingState state,
    String orgId,
  ) {
    final acts = state.activities;
    if (acts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: CIColors.surfaceOffWhite,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Column(
          children: [
            Icon(Icons.inbox_outlined, size: 36, color: CIColors.textMuted),
            SizedBox(height: 10),
            Text(
              'No injected activity records in database.',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: CIColors.textPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Go to Data Ingestion to record manual consumption or upload CSV batches.',
              style: TextStyle(fontSize: 12, color: CIColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: CIColors.forestBadgeBg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: CIColors.forest800.withValues(alpha: 0.15),
            ),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                'Showing  injected activity records stored in database ( verified)',
                style: const TextStyle(
                  fontSize: 12,
                  color: CIColors.forest800,
                  fontWeight: FontWeight.w600,
                ),
              ),
              ElevatedButton.icon(
                onPressed: state.isCalculating
                    ? null
                    : () async {
                        await ref
                            .read(
                              enterpriseAccountingControllerProvider.notifier,
                            )
                            .triggerCalculation(
                              orgId: orgId,
                              reportingPeriod: 'ALL',
                              includeUnverified: true,
                            );
                      },
                icon: const Icon(Icons.calculate_rounded, size: 15),
                label: const Text(
                  'Calculate Emissions Now',
                  style: TextStyle(fontSize: 11.5),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: CIColors.forest800,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(CIColors.surfaceOffWhite),
            columnSpacing: 18,
            horizontalMargin: 12,
            columns: const [
              DataColumn(
                label: Text(
                  'Date / Period',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
                ),
              ),
              DataColumn(
                label: Text(
                  'Category',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
                ),
              ),
              DataColumn(
                label: Text(
                  'Raw Measured',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
                ),
              ),
              DataColumn(
                label: Text(
                  'Normalized Canonical',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
                ),
              ),
              DataColumn(
                label: Text(
                  'Supplier / Source',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
                ),
              ),
              DataColumn(
                label: Text(
                  'Review Status',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
                ),
              ),
            ],
            rows: acts.map((a) {
              return DataRow(
                cells: [
                  DataCell(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          a.activityDate,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                        if (a.reportingPeriod != null)
                          Text(
                            a.reportingPeriod!,
                            style: const TextStyle(
                              fontSize: 10,
                              color: CIColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: CIColors.forestBadgeBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        a.category,
                        style: const TextStyle(
                          color: CIColors.forest800,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      '${a.quantity.toStringAsFixed(1)} ${a.unit}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  DataCell(
                    Text(
                      '${a.normalizedQuantity.toStringAsFixed(2)} ${a.normalizedUnit}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: CIColors.forest800,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      a.sourceSupplier ?? a.activityType ?? '—',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  DataCell(_buildActivityStatusBadge(a.reviewStatus)),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCalculationRunsSection(EnterpriseAccountingState state) {
    final runs = state.calculationRuns;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CIColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Calculation Runs & Audit History',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: CIColors.textPrimary,
            ),
          ),
          const Text(
            'Audit trail of execution batches, boundary methods and GWP versions applied.',
            style: TextStyle(fontSize: 11.5, color: CIColors.textSecondary),
          ),
          const SizedBox(height: 12),
          if (runs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No calculation runs recorded yet.',
                style: TextStyle(color: CIColors.textSecondary, fontSize: 12),
              ),
            )
          else
            Column(
              children: [
                for (
                  int idx = 0;
                  idx < (runs.length > 5 ? 5 : runs.length);
                  idx++
                ) ...[
                  if (idx > 0)
                    const Divider(height: 1, color: CIColors.borderLight),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                runs[idx].status == 'SUCCESS'
                                    ? Icons.check_circle_rounded
                                    : Icons.warning_amber_rounded,
                                size: 18,
                                color: runs[idx].status == 'SUCCESS'
                                    ? CIColors.success
                                    : CIColors.warning,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Run ${runs[idx].id.substring(0, 8)} • Period: ${runs[idx].reportingPeriod} • GWP: ${runs[idx].gwpVersion}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.5,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${runs[idx].totalActivitiesProcessed} activities processed • Consolidation: ${runs[idx].consolidationMethod} • Notes: ${runs[idx].executionNotes ?? "Standard calculation"}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: CIColors.textSecondary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${runs[idx].totalEmissionsTco2e.toStringAsFixed(3)} tCO2e',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: CIColors.forest800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildScopeBadge(String scope) {
    Color bg;
    Color fg;
    String label;

    switch (scope) {
      case 'SCOPE_1':
        bg = const Color(0xFFEFF6FF);
        fg = const Color(0xFF1D4ED8);
        label = 'Scope 1';
        break;
      case 'SCOPE_2_LOCATION':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        label = 'Scope 2 (Loc)';
        break;
      case 'SCOPE_2_MARKET':
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF047857);
        label = 'Scope 2 (Mkt)';
        break;
      case 'SCOPE_3':
        bg = const Color(0xFFF5F3FF);
        fg = const Color(0xFF6D28D9);
        label = 'Scope 3';
        break;
      default:
        bg = const Color(0xFFF3F4F6);
        fg = const Color(0xFF374151);
        label = scope;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }

  Widget _buildStatusBadge(EmissionsLedgerEntryModel e) {
    if (e.isSuperseded) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'SUPERSEDED',
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFFB91C1C),
          ),
        ),
      );
    }
    if (e.isOfficialInventory) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'OFFICIAL',
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF047857),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'PENDING',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFFB45309),
        ),
      ),
    );
  }

  Widget _buildMessageBanner({
    required String message,
    required bool isError,
    required VoidCallback onClose,
  }) {
    final bg = isError ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4);
    final border = isError ? const Color(0xFFFECACA) : const Color(0xFFBBF7D0);
    final textCol = isError ? const Color(0xFF991B1B) : const Color(0xFF166534);
    final icon = isError
        ? Icons.error_outline_rounded
        : Icons.check_circle_outline_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: textCol),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: textCol, fontSize: 13),
            ),
          ),
          IconButton(
            icon: Icon(Icons.close_rounded, size: 16, color: textCol),
            onPressed: onClose,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // ── Modals & Dialogs ────────────────────────────────────────────────────────

  void _showCalculationDialog(BuildContext context, String orgId) {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final screenWidth = MediaQuery.sizeOf(context).width;

            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 24,
              ),
              title: const Row(
                children: [
                  Icon(
                    Icons.play_circle_filled_rounded,
                    color: CIColors.forest800,
                  ),
                  SizedBox(width: 10),
                  Expanded(child: Text('Run Inventory Calculation')),
                ],
              ),
              content: SizedBox(
                width: screenWidth < 500 ? double.maxFinite : 440.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Processes all verified activity records and writes canonical, auditable entries into the emissions ledger.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: CIColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _periodController,
                      decoration: const InputDecoration(
                        labelText: 'Reporting Period (YYYY-MM or ALL)',
                        hintText: 'e.g. ALL or 2026-11',
                        helperText:
                            "Enter 'ALL' to calculate across all injected activity periods.",
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedGwp,
                      decoration: const InputDecoration(
                        labelText: 'GWP Version (IPCC)',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'AR6',
                          child: Text(
                            'IPCC AR6 (Sixth Assessment Report, 100-yr)',
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'AR5',
                          child: Text(
                            'IPCC AR5 (Fifth Assessment Report, 100-yr)',
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null)
                          setDialogState(() => _selectedGwp = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _includeUnverified,
                      title: const Text(
                        'Include unverified draft records',
                        style: TextStyle(fontSize: 12.5),
                      ),
                      subtitle: const Text(
                        'By default, only VERIFIED activities enter official inventory.',
                        style: TextStyle(
                          fontSize: 11,
                          color: CIColors.textSecondary,
                        ),
                      ),
                      onChanged: (val) {
                        setDialogState(() => _includeUnverified = val ?? false);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await ref
                        .read(enterpriseAccountingControllerProvider.notifier)
                        .triggerCalculation(
                          orgId: orgId,
                          reportingPeriod: _periodController.text.trim(),
                          gwpVersion: _selectedGwp,
                          includeUnverified: _includeUnverified,
                        );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CIColors.forest800,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Execute Calculation'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showRecalculationDialog(BuildContext context, String orgId) {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final screenWidth = MediaQuery.sizeOf(context).width;

            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 24,
              ),
              title: const Row(
                children: [
                  Icon(Icons.history_rounded, color: CIColors.forest800),
                  SizedBox(width: 10),
                  Expanded(child: Text('Recalculate Reporting Period')),
                ],
              ),
              content: SizedBox(
                width: screenWidth < 520 ? double.maxFinite : 480.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recalculation supersedes previous ledger entries without overwriting them. Complete audit lineage and previous values are preserved.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: CIColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _periodController,
                      decoration: const InputDecoration(
                        labelText: 'Reporting Period (YYYY-MM)',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _recalcReasonController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText:
                            'Recalculation Reason (Mandatory Audit Prov)',
                        hintText:
                            'e.g. Updated emission factor version to DEFRA 2024.1 per annual audit',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final reason = _recalcReasonController.text.trim();
                    if (reason.isEmpty) return;
                    Navigator.pop(ctx);
                    await ref
                        .read(enterpriseAccountingControllerProvider.notifier)
                        .triggerRecalculation(
                          orgId: orgId,
                          reportingPeriod: _periodController.text.trim(),
                          recalculationReason: reason,
                          gwpVersion: _selectedGwp,
                        );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CIColors.forest800,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirm Recalculation'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showProvenanceDialog(
    BuildContext context,
    EmissionsLedgerEntryModel entry,
  ) {
    final prov = entry.calculationProvenance ?? {};
    final factorDetails = prov['factor_details'] as Map<String, dynamic>? ?? {};
    final originalInputs =
        prov['original_inputs'] as Map<String, dynamic>? ?? {};
    final normalizedInputs =
        prov['normalized_inputs'] as Map<String, dynamic>? ?? {};
    final gases = entry.gasEmissions ?? {};

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.verified_rounded, color: CIColors.forest800),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Audit Provenance: Entry ${entry.id.substring(0, 8)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Provenance Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: CIColors.surfaceOffWhite,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: CIColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Formula: ${prov["formula"] ?? "normalized_quantity * factor_val"}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'GWP Version: ${entry.gwpVersion} • Method: ${entry.calculationMethod}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: CIColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '1. Activity Input Lineage',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Original Raw: ${originalInputs["quantity"]} ${originalInputs["unit"]}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Normalized Value: ${normalizedInputs["quantity"]} ${normalizedInputs["unit"]}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '2. Resolved Emission Factor Provenance',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Factor ID: ${factorDetails["id"]} (v${factorDetails["version"]})',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Name: ${factorDetails["name"]}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Source: ${factorDetails["source"]} (${factorDetails["geography"]})',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Rate: ${factorDetails["factor_value"]} ${factorDetails["factor_unit"]}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '3. Individual Greenhouse Gases Breakdown',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  if (gases.isEmpty)
                    const Text(
                      'Direct CO2e conversion (composite factor applied).',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: CIColors.textSecondary,
                      ),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 320),
                        child: Table(
                          border: TableBorder.all(color: CIColors.borderLight),
                          defaultColumnWidth: const IntrinsicColumnWidth(),
                          children: [
                            const TableRow(
                              decoration: BoxDecoration(
                                color: CIColors.surfaceOffWhite,
                              ),
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Text(
                                    'Gas',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Text(
                                    'Mass (kg)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Text(
                                    'GWP',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Text(
                                    'CO2e (kg)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ...gases.entries.map((g) {
                              final gm = g.value as Map<String, dynamic>? ?? {};
                              return TableRow(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Text(
                                      g.key,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Text(
                                      '${gm["mass_kg"]}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Text(
                                      '${gm["gwp"]}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Text(
                                      '${gm["co2e_kg"]}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  const Text(
                    '4. Calculated Outcome',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Emissions kg CO2e: ${entry.emissionsKgCo2e.toStringAsFixed(4)} kg',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Emissions tCO2e: ${entry.emissionsTco2e.toStringAsFixed(6)} tCO2e',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: CIColors.forest800,
                    ),
                  ),
                  if (entry.isSuperseded) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'AUDIT NOTE: RECORD SUPERSEDED',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                              color: Color(0xFF991B1B),
                            ),
                          ),
                          Text(
                            'Reason: ${entry.recalculationReason ?? "Period recalculation"}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF7F1D1D),
                            ),
                          ),
                          Text(
                            'Superseding ID: ${entry.supersededById ?? "N/A"}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF7F1D1D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: CIColors.forest800,
                foregroundColor: Colors.white,
              ),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

class _Scope3CategoryItem {
  final String key;
  final String label;
  const _Scope3CategoryItem(this.key, this.label);
}

const List<_Scope3CategoryItem> _scope3DisplayList = [
  _Scope3CategoryItem('PURCHASED_GOODS', '1. Purchased Goods & Services'),
  _Scope3CategoryItem('CAPITAL_GOODS', '2. Capital Goods'),
  _Scope3CategoryItem(
    'FUEL_AND_ENERGY_ACTIVITIES',
    '3. Fuel & Energy Activities',
  ),
  _Scope3CategoryItem('UPSTREAM_TRANSPORTATION', '4. Upstream Transportation'),
  _Scope3CategoryItem('WASTE_GENERATED', '5. Waste in Operations'),
  _Scope3CategoryItem('BUSINESS_TRAVEL', '6. Business Travel'),
  _Scope3CategoryItem('EMPLOYEE_COMMUTING', '7. Employee Commuting'),
  _Scope3CategoryItem('UPSTREAM_LEASED_ASSETS', '8. Upstream Leased Assets'),
  _Scope3CategoryItem('DOWNSTREAM_TRANSPORTATION', '9. Downstream Transport'),
  _Scope3CategoryItem(
    'PROCESSING_OF_SOLD_PRODUCTS',
    '10. Processing Sold Products',
  ),
  _Scope3CategoryItem('USE_OF_SOLD_PRODUCTS', '11. Use of Sold Products'),
  _Scope3CategoryItem('END_OF_LIFE_TREATMENT', '12. End-of-Life of Products'),
  _Scope3CategoryItem(
    'DOWNSTREAM_LEASED_ASSETS',
    '13. Downstream Leased Assets',
  ),
  _Scope3CategoryItem('FRANCHISES', '14. Franchises'),
  _Scope3CategoryItem('INVESTMENTS', '15. Investments'),
];
