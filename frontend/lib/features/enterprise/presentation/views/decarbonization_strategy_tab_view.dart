import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import '../../models/strategy_models.dart';
import '../../providers/enterprise_strategy_controller.dart';

class DecarbonizationStrategyTabView extends ConsumerStatefulWidget {
  final String organizationId;

  const DecarbonizationStrategyTabView({
    super.key,
    required this.organizationId,
  });

  @override
  ConsumerState<DecarbonizationStrategyTabView> createState() =>
      _DecarbonizationStrategyTabViewState();
}

class _DecarbonizationStrategyTabViewState
    extends ConsumerState<DecarbonizationStrategyTabView> {
  int _activeSubSection =
      0; // 0: Targets & Progress, 1: Simulation Sandbox, 2: Scenario Comparison

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(enterpriseStrategyControllerProvider.notifier)
          .loadStrategyData(widget.organizationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(enterpriseStrategyControllerProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context, state),
              const SizedBox(height: 20),
              if (state.errorMessage != null) ...[
                _buildErrorBanner(state.errorMessage!),
                const SizedBox(height: 16),
              ],
              _buildSubSectionNav(),
              const SizedBox(height: 20),
              if (state.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(color: CIColors.forest800),
                  ),
                )
              else ...[
                if (_activeSubSection == 0)
                  _buildTargetsAndProgressSection(state),
                if (_activeSubSection == 1)
                  _buildSimulationSandboxSection(state),
                if (_activeSubSection == 2)
                  _buildScenarioComparisonSection(state),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, StrategyState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 750;

        final titleSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                const Icon(
                  Icons.track_changes_rounded,
                  color: CIColors.forest800,
                  size: 24,
                ),
                Text(
                  'Decarbonization Strategy & What-If Simulation',
                  style: CITypography.h2,
                ),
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
                    'PHASE 5',
                    style: CITypography.badge.copyWith(fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'GHG Protocol Corporate Targets, Science-aligned Pathways, Deterministic Interventions & Financial Impact',
              style: CITypography.caption.copyWith(
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        );

        final buttonSection = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _showAddTargetDialog(context),
              icon: const Icon(
                Icons.add_task_rounded,
                size: 16,
                color: CIColors.forest800,
              ),
              label: const Text(
                'Set Target',
                style: TextStyle(
                  color: CIColors.forest800,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: CIColors.forest800),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showCreateScenarioDialog(context),
              icon: const Icon(
                Icons.add_rounded,
                size: 16,
                color: Colors.white,
              ),
              label: const Text(
                'New Scenario',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: CIColors.forest800,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        );

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleSection, const SizedBox(height: 12), buttonSection],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: titleSection),
            const SizedBox(width: 16),
            buttonSection,
          ],
        );
      },
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFDC2626),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFF991B1B), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubSectionNav() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildNavTab(0, Icons.flag_rounded, 'Targets & Measured Progress'),
            const SizedBox(width: 4),
            _buildNavTab(
              1,
              Icons.auto_graph_rounded,
              'What-If Simulation Sandbox',
            ),
            const SizedBox(width: 4),
            _buildNavTab(
              2,
              Icons.compare_arrows_rounded,
              'Scenario Comparison',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTab(int index, IconData icon, String title) {
    final isSelected = _activeSubSection == index;
    return InkWell(
      onTap: () => setState(() => _activeSubSection = index),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? CIColors.forest800 : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF111827)
                    : const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 1. TARGETS & MEASURED PROGRESS ─────────────────────────────────────────

  Widget _buildTargetsAndProgressSection(StrategyState state) {
    final targets = state.targets;
    final selectedTarget = state.selectedTarget;
    final prog = state.targetProgress;

    if (targets.isEmpty) {
      return CICard(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Icon(
                Icons.track_changes_rounded,
                size: 48,
                color: Color(0xFF9CA3AF),
              ),
              const SizedBox(height: 12),
              Text('No Reduction Targets Defined', style: CITypography.h3),
              const SizedBox(height: 6),
              const Text(
                'Create measurable enterprise emission reduction targets anchored in actual Phase 3 verified accounting baselines.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _showAddTargetDialog(context),
                icon: const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                label: const Text('Define Target'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: CIColors.forest800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // KPI Summary Cards
        Builder(
          builder: (context) {
            final screenWidth = MediaQuery.sizeOf(context).width;
            final isNarrow = screenWidth < 700;
            final itemWidth = screenWidth < 500
                ? (screenWidth - 32).clamp(200.0, 500.0)
                : (screenWidth - 64).clamp(200.0, 400.0) / 2;

            final card1 = _buildKpiCard(
              'Active Target',
              selectedTarget?.name ?? 'Target',
              '${selectedTarget?.baselineYear ?? 2024} -> ${selectedTarget?.targetYear ?? 2030}',
              Icons.flag_rounded,
              CIColors.forest800,
            );
            final card2 = _buildKpiCard(
              'Baseline Emissions',
              '${selectedTarget?.baselineValue.toStringAsFixed(1) ?? '0.0'} tCO2e',
              '${selectedTarget?.scope2Method ?? 'LOCATION_BASED'} Basis',
              Icons.analytics_rounded,
              const Color(0xFF2563EB),
            );
            final card3 = _buildKpiCard(
              'Target Reduction',
              '-${selectedTarget?.targetReductionPercentage.toStringAsFixed(0) ?? '0'}%',
              'Target: ${selectedTarget?.targetValue.toStringAsFixed(1) ?? '0.0'} tCO2e',
              Icons.trending_down_rounded,
              const Color(0xFF059669),
            );
            final card4 = _buildKpiCard(
              'Progress Status',
              prog?.status ?? 'ON_TRACK',
              'Verified Ledger Data Only',
              Icons.verified_rounded,
              prog?.status == 'BEHIND'
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF059669),
            );

            if (isNarrow) {
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(width: itemWidth, child: card1),
                  SizedBox(width: itemWidth, child: card2),
                  SizedBox(width: itemWidth, child: card3),
                  SizedBox(width: itemWidth, child: card4),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: card1),
                const SizedBox(width: 16),
                Expanded(child: card2),
                const SizedBox(width: 16),
                Expanded(child: card3),
                const SizedBox(width: 16),
                Expanded(child: card4),
              ],
            );
          },
        ),
        const SizedBox(height: 20),

        // Progress Tracking Card
        if (prog != null) ...[
          CICard(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          const Icon(
                            Icons.verified_user_rounded,
                            color: CIColors.forest800,
                            size: 20,
                          ),
                          Text(
                            'Target Achievement Tracker (${prog.currentYear})',
                            style: CITypography.h3,
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              prog.status == 'AHEAD' ||
                                  prog.status == 'ON_TRACK'
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color:
                                prog.status == 'AHEAD' ||
                                    prog.status == 'ON_TRACK'
                                ? const Color(0xFFA7F3D0)
                                : const Color(0xFFFECACA),
                          ),
                        ),
                        child: Text(
                          prog.status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color:
                                prog.status == 'AHEAD' ||
                                    prog.status == 'ON_TRACK'
                                ? const Color(0xFF065F46)
                                : const Color(0xFF991B1B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Progress Bar
                  LinearProgressIndicator(
                    value: (prog.targetAchievementPercentage / 100.0).clamp(
                      0.0,
                      1.0,
                    ),
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                    backgroundColor: const Color(0xFFE5E7EB),
                    color: prog.status == 'BEHIND'
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF059669),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: 4,
                    children: [
                      Text(
                        'Measured Reduction: ${prog.reductionAchievedTco2e.toStringAsFixed(1)} tCO2e (${prog.reductionAchievedPercentage.toStringAsFixed(1)}%)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Target Goal: ${prog.targetAchievementPercentage.toStringAsFixed(1)}% Achieved',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: CIColors.forest800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'Scope Breakdown (Verified Historical Performance)',
                    style: CITypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 600;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: prog.scopeBreakdown.map((s) {
                          return SizedBox(
                            width: isMobile ? constraints.maxWidth : null,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.scope,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Baseline: ${s.baselineEmissionsTco2e.toStringAsFixed(1)} tCO2e',
                                    softWrap: true,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                  Text(
                                    'Current: ${s.currentEmissionsTco2e.toStringAsFixed(1)} tCO2e (${s.reductionPercentage >= 0 ? '-' : '+'}${s.reductionPercentage.abs().toStringAsFixed(1)}%)',
                                    softWrap: true,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: s.reductionPercentage >= 0
                                          ? const Color(0xFF059669)
                                          : const Color(0xFFDC2626),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ── 2. WHAT-IF SIMULATION SANDBOX ──────────────────────────────────────────

  Widget _buildSimulationSandboxSection(StrategyState state) {
    final scenarios = state.scenarios;
    final selectedScenario = state.selectedScenario;
    final sim = selectedScenario?.simulationResult;

    if (scenarios.isEmpty) {
      return CICard(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Icon(
                Icons.auto_graph_rounded,
                size: 48,
                color: Color(0xFF9CA3AF),
              ),
              const SizedBox(height: 12),
              Text('No Decarbonization Scenarios', style: CITypography.h3),
              const SizedBox(height: 6),
              const Text(
                'Build deterministic What-If simulation pathways with solar, fleet electrification, boiler tuning, and supply chain interventions.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _showCreateScenarioDialog(context),
                icon: const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                label: const Text('Create First Scenario'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: CIColors.forest800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Scenario Selection & Version Snapshot Bar
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                DropdownButton<String>(
                  value: selectedScenario?.id,
                  items: scenarios.map((s) {
                    return DropdownMenuItem<String>(
                      value: s.id,
                      child: Text('${s.name} (v${s.currentVersion})'),
                    );
                  }).toList(),
                  onChanged: (id) {
                    if (id != null) {
                      ref
                          .read(enterpriseStrategyControllerProvider.notifier)
                          .selectScenario(widget.organizationId, id);
                    }
                  },
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${selectedScenario?.scope2Method ?? 'LOCATION_BASED'} • ${selectedScenario?.currency ?? 'INR'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                ),
              ],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: () =>
                      _showFreezeVersionDialog(context, selectedScenario!),
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    size: 15,
                    color: Color(0xFF374151),
                  ),
                  label: const Text(
                    'Save Version Snapshot',
                    style: TextStyle(fontSize: 12, color: Color(0xFF374151)),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddInterventionDialog(
                    context,
                    selectedScenario!,
                    state.interventionLibrary,
                  ),
                  icon: const Icon(
                    Icons.add_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Add Intervention',
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CIColors.forest800,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Double-Counting Overlap Warning Banner
        if (sim != null && sim.overlapsDetected.isNotEmpty) ...[
          _buildOverlapWarningBanner(sim.overlapsDetected),
          const SizedBox(height: 16),
        ],

        // Simulation Pathway Overview Card
        if (sim != null) ...[
          CICard(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Simulated Decarbonization Pathway (${sim.baselineYear} -> ${sim.targetYear})',
                            style: CITypography.h3,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Deterministic simulation from verified baseline (${sim.baselineEmissionsTco2e.toStringAsFixed(1)} tCO2e)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: Text(
                          '-${sim.reductionPercentage.toStringAsFixed(1)}% Abatement',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF065F46),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Annual Pathway Table
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        const Color(0xFFF9FAFB),
                      ),
                      columns: const [
                        DataColumn(
                          label: Text(
                            'Year',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'Baseline',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'Simulated Footprint',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'Annual Reduction',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'Cumulative Avoided',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'Active Interventions',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                      rows: sim.pathway.map((p) {
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                '${p.year}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${p.baselineEmissionsTco2e.toStringAsFixed(1)} tCO2e',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${p.simulatedEmissionsTco2e.toStringAsFixed(1)} tCO2e',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: CIColors.forest800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                '-${p.annualReductionTco2e.toStringAsFixed(1)} tCO2e',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF059669),
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${p.cumulativeReductionTco2e.toStringAsFixed(1)} tCO2e',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${p.activeInterventionsCount}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Financial Assessment Card
          _buildFinancialCard(sim.financialAssessment),
          const SizedBox(height: 20),
        ],

        // Configured Interventions List
        Text(
          'Configured Decarbonization Interventions',
          style: CITypography.h3,
        ),
        const SizedBox(height: 12),
        if (selectedScenario != null && selectedScenario.interventions.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'No interventions configured in this scenario yet. Click "Add Intervention" to configure solar, fleet, or efficiency measures.',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
            ),
          )
        else ...[
          Column(
            children: selectedScenario!.interventions.map((itv) {
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: itv.isEligible
                              ? const Color(0xFFE0F2FE)
                              : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          itv.isEligible
                              ? Icons.energy_savings_leaf_rounded
                              : Icons.block_rounded,
                          color: itv.isEligible
                              ? const Color(0xFF0369A1)
                              : const Color(0xFFDC2626),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  itv.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    itv.interventionType,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: itv.isEligible
                                        ? const Color(0xFFECFDF5)
                                        : const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    itv.isEligible ? 'ELIGIBLE' : 'INELIGIBLE',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: itv.isEligible
                                          ? const Color(0xFF065F46)
                                          : const Color(0xFF991B1B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${itv.scope} • ${itv.category} • Timeline: ${itv.startYear} -> ${itv.completionYear}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  'Baseline: ${itv.baselineEmissionsTco2e.toStringAsFixed(1)} tCO2e',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  'Reduction: -${itv.reductionPercentage.toStringAsFixed(0)}% (${itv.annualReductionTco2e.toStringAsFixed(1)} tCO2e/yr)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF059669),
                                  ),
                                ),
                                if (itv.paybackPeriodYears != null) ...[
                                  const SizedBox(width: 16),
                                  Text(
                                    'Payback: ${itv.paybackPeriodYears!.toStringAsFixed(1)} yrs',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2563EB),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (!itv.isEligible &&
                                itv.eligibilityReason != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                itv.eligibilityReason!,
                                style: const TextStyle(
                                  color: Color(0xFFDC2626),
                                  fontSize: 11,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFF9CA3AF),
                          size: 18,
                        ),
                        onPressed: () {
                          ref
                              .read(
                                enterpriseStrategyControllerProvider.notifier,
                              )
                              .deleteIntervention(
                                widget.organizationId,
                                selectedScenario.id,
                                itv.id,
                              );
                        },
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildOverlapWarningBanner(List<OverlapWarningModel> overlaps) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFD97706),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Double-Counting Prevention Active (Sequential Residual Abatement)',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF92400E),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...overlaps.map((o) {
            return Text(
              '• ${o.explanation}',
              style: const TextStyle(color: Color(0xFF78350F), fontSize: 12),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFinancialCard(FinancialAssessmentModel fin) {
    return CICard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: CIColors.forest800,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Financial & Business Impact Assessment',
                      style: CITypography.h3,
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: fin.isComplete
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: fin.isComplete
                          ? const Color(0xFFA7F3D0)
                          : const Color(0xFFFDE68A),
                    ),
                  ),
                  child: Text(
                    fin.isComplete ? 'COMPLETE INPUTS' : 'INCOMPLETE INPUTS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: fin.isComplete
                          ? const Color(0xFF065F46)
                          : const Color(0xFF92400E),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!fin.isComplete && fin.missingInputs.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Missing financial inputs: ${fin.missingInputs.join(", ")}. Financial metrics are only evaluated when inputs are supplied; zero returns are invented.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Builder(
              builder: (context) {
                final isMobile = MediaQuery.sizeOf(context).width < 700;
                final items = [
                  _buildFinancialMetricTile(
                    'Total CAPEX',
                    fin.totalCapex != null
                        ? '${fin.currency} ${fin.totalCapex!.toStringAsFixed(0)}'
                        : 'N/A',
                  ),
                  _buildFinancialMetricTile(
                    'Annual Net Savings',
                    fin.netAnnualSavings != null
                        ? '${fin.currency} ${fin.netAnnualSavings!.toStringAsFixed(0)}/yr'
                        : 'N/A',
                  ),
                  _buildFinancialMetricTile(
                    'Payback Period',
                    fin.paybackPeriodYears != null
                        ? '${fin.paybackPeriodYears!.toStringAsFixed(1)} yrs'
                        : 'N/A',
                  ),
                  _buildFinancialMetricTile(
                    'Net Present Value (NPV)',
                    fin.npv != null
                        ? '${fin.currency} ${fin.npv!.toStringAsFixed(0)}'
                        : 'N/A',
                  ),
                  _buildFinancialMetricTile(
                    'Cost per tCO2e Avoided',
                    fin.costPerTco2eAvoided != null
                        ? '${fin.currency} ${fin.costPerTco2eAvoided!.toStringAsFixed(1)}'
                        : 'N/A',
                  ),
                ];

                if (isMobile) {
                  return Wrap(
                    spacing: 16,
                    runSpacing: 14,
                    children: items.map((tile) {
                      final itemWidth =
                          (MediaQuery.sizeOf(context).width - 88) / 2;
                      return SizedBox(
                        width: itemWidth.clamp(130.0, 300.0),
                        child: tile,
                      );
                    }).toList(),
                  );
                }

                return Row(
                  children: items.map((tile) => Expanded(child: tile)).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialMetricTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  // ── 3. SCENARIO COMPARISON SECTION ─────────────────────────────────────────

  Widget _buildScenarioComparisonSection(StrategyState state) {
    final scenarios = state.scenarios;
    if (scenarios.length < 2) {
      return CICard(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Icon(
                Icons.compare_arrows_rounded,
                size: 48,
                color: Color(0xFF9CA3AF),
              ),
              const SizedBox(height: 12),
              Text('At Least 2 Scenarios Required', style: CITypography.h3),
              const SizedBox(height: 6),
              const Text(
                'Create multiple decarbonization scenarios (e.g. "Conservative Pathway" vs "Aggressive Net-Zero") to evaluate side-by-side trade-offs.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Side-by-Side Pathway Comparison', style: CITypography.h3),
            ElevatedButton.icon(
              onPressed: () {
                final ids = scenarios.take(3).map((s) => s.id).toList();
                ref
                    .read(enterpriseStrategyControllerProvider.notifier)
                    .compareScenarios(widget.organizationId, ids);
              },
              icon: const Icon(
                Icons.refresh_rounded,
                size: 15,
                color: Colors.white,
              ),
              label: const Text(
                'Run Comparison',
                style: TextStyle(fontSize: 12, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: CIColors.forest800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Comparison Cards
        Builder(
          builder: (context) {
            final isMobile = MediaQuery.sizeOf(context).width < 700;
            final cards = scenarios.map((s) {
              final sim = s.simulationResult;
              return Card(
                elevation: 0,
                margin: EdgeInsets.only(
                  right: isMobile ? 0 : 12,
                  bottom: isMobile ? 12 : 0,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'v${s.currentVersion} • ${s.baselineYear} -> ${s.targetYear}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildMetricRow(
                        'Baseline Footprint',
                        '${sim?.baselineEmissionsTco2e.toStringAsFixed(1) ?? s.baselineYear} tCO2e',
                      ),
                      _buildMetricRow(
                        'Target Year Simulated',
                        '${sim?.targetYearSimulatedEmissionsTco2e.toStringAsFixed(1) ?? 'N/A'} tCO2e',
                      ),
                      _buildMetricRow(
                        'Annual Reduction',
                        '-${sim?.totalAnnualReductionTco2e.toStringAsFixed(1) ?? 'N/A'} tCO2e',
                      ),
                      _buildMetricRow(
                        'Total Abatement',
                        '-${sim?.reductionPercentage.toStringAsFixed(1) ?? 'N/A'}%',
                      ),
                      _buildMetricRow(
                        'Active Interventions',
                        '${s.interventions.length}',
                      ),
                      if (sim?.financialAssessment.totalCapex != null)
                        _buildMetricRow(
                          'CAPEX',
                          '${sim!.financialAssessment.currency} ${sim.financialAssessment.totalCapex!.toStringAsFixed(0)}',
                        ),
                      if (sim?.financialAssessment.paybackPeriodYears != null)
                        _buildMetricRow(
                          'Payback',
                          '${sim!.financialAssessment.paybackPeriodYears!.toStringAsFixed(1)} yrs',
                        ),
                    ],
                  ),
                ),
              );
            }).toList();

            if (isMobile) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: cards,
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: cards.map((c) => Expanded(child: c)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(
    String title,
    String value,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return CICard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(icon, color: color, size: 18),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10.5,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── MODALS ─────────────────────────────────────────────────────────────────

  void _showAddTargetDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: '2030 Climate Net-50 Goal');
    final descCtrl = TextEditingController(
      text: '50% reduction against verified base year',
    );
    final baseYearCtrl = TextEditingController(text: '2024');
    final targetYearCtrl = TextEditingController(text: '2030');
    final redPctCtrl = TextEditingController(text: '50.0');
    String scope2Method = 'LOCATION_BASED';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 24,
              ),
              title: const Text('Define Enterprise Reduction Target'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Target Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: baseYearCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Baseline Year',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: targetYearCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Target Year',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: redPctCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Reduction Target (%)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: scope2Method,
                      decoration: const InputDecoration(
                        labelText: 'Scope 2 Accounting Method',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'LOCATION_BASED',
                          child: Text('Location-Based (Grid)'),
                        ),
                        DropdownMenuItem(
                          value: 'MARKET_BASED',
                          child: Text('Market-Based (Contractual)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => scope2Method = v);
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CIColors.forest800,
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await ref
                        .read(enterpriseStrategyControllerProvider.notifier)
                        .createTarget(widget.organizationId, {
                          'name': nameCtrl.text.trim(),
                          'description': descCtrl.text.trim(),
                          'baseline_year':
                              int.tryParse(baseYearCtrl.text) ?? 2024,
                          'target_year':
                              int.tryParse(targetYearCtrl.text) ?? 2030,
                          'target_reduction_percentage':
                              double.tryParse(redPctCtrl.text) ?? 50.0,
                          'scope2_method': scope2Method,
                          'pathway_type': 'LINEAR',
                        });
                  },
                  child: const Text(
                    'Create Target',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showCreateScenarioDialog(BuildContext context) {
    final nameCtrl = TextEditingController(
      text: 'Accelerated Clean Energy 2030',
    );
    final baseYearCtrl = TextEditingController(text: '2024');
    final targetYearCtrl = TextEditingController(text: '2030');
    String currency = 'INR';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Create Decarbonization Scenario'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Scenario Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: baseYearCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Baseline Year',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: targetYearCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Target Year',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: currency,
                      decoration: const InputDecoration(
                        labelText: 'Currency',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'INR', child: Text('INR (₹)')),
                        DropdownMenuItem(value: 'USD', child: Text('USD (\$)')),
                        DropdownMenuItem(value: 'EUR', child: Text('EUR (€)')),
                        DropdownMenuItem(value: 'GBP', child: Text('GBP (£)')),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => currency = v);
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CIColors.forest800,
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await ref
                        .read(enterpriseStrategyControllerProvider.notifier)
                        .createScenario(widget.organizationId, {
                          'name': nameCtrl.text.trim(),
                          'baseline_year':
                              int.tryParse(baseYearCtrl.text) ?? 2024,
                          'target_year':
                              int.tryParse(targetYearCtrl.text) ?? 2030,
                          'currency': currency,
                          'scope2_method': 'LOCATION_BASED',
                        });
                  },
                  child: const Text(
                    'Create Scenario',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddInterventionDialog(
    BuildContext context,
    DecarbonizationScenarioModel scenario,
    List<InterventionTemplateItemModel> library,
  ) {
    InterventionTemplateItemModel selectedTpl = library.isNotEmpty
        ? library.first
        : const InterventionTemplateItemModel(
            interventionType: 'SOLAR_PV',
            title: 'Solar PV Installation',
            description: '',
            defaultScope: 'SCOPE_2_LOCATION',
            defaultCategory: 'PURCHASED_ELECTRICITY',
            typicalReductionRange: '30%',
            typicalPaybackYears: '4 yrs',
            requiredInputs: [],
            assumptionsSummary: '',
          );

    final nameCtrl = TextEditingController(text: selectedTpl.title);
    final redPctCtrl = TextEditingController(text: '35.0');
    final startYearCtrl = TextEditingController(
      text: '${scenario.baselineYear + 1}',
    );
    final compYearCtrl = TextEditingController(
      text: '${scenario.baselineYear + 2}',
    );
    final capexCtrl = TextEditingController();
    final savingsCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 24,
              ),
              title: const Text('Add Decarbonization Intervention'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (library.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        initialValue: selectedTpl.interventionType,
                        decoration: const InputDecoration(
                          labelText: 'Template Library',
                          border: OutlineInputBorder(),
                        ),
                        items: library.map((t) {
                          return DropdownMenuItem<String>(
                            value: t.interventionType,
                            child: Text(
                              t.title,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (type) {
                          if (type != null) {
                            final found = library.firstWhere(
                              (t) => t.interventionType == type,
                            );
                            setDialogState(() {
                              selectedTpl = found;
                              nameCtrl.text = found.title;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Intervention Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: startYearCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Start Year',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: compYearCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Completion Year',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: redPctCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Reduction Potential (%)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: capexCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'CAPEX (${scenario.currency})',
                              border: const OutlineInputBorder(),
                              hintText: 'Optional',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: savingsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Annual OPEX Savings',
                              border: const OutlineInputBorder(),
                              hintText: 'Optional',
                            ),
                          ),
                        ),
                      ],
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CIColors.forest800,
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await ref
                        .read(enterpriseStrategyControllerProvider.notifier)
                        .addIntervention(widget.organizationId, scenario.id, {
                          'name': nameCtrl.text.trim(),
                          'intervention_type': selectedTpl.interventionType,
                          'scope': selectedTpl.defaultScope,
                          'category': selectedTpl.defaultCategory,
                          'start_year':
                              int.tryParse(startYearCtrl.text) ??
                              (scenario.baselineYear + 1),
                          'completion_year':
                              int.tryParse(compYearCtrl.text) ??
                              (scenario.baselineYear + 2),
                          'reduction_percentage':
                              double.tryParse(redPctCtrl.text) ?? 35.0,
                          if (capexCtrl.text.isNotEmpty)
                            'capex': double.tryParse(capexCtrl.text),
                          if (savingsCtrl.text.isNotEmpty)
                            'annual_opex_savings': double.tryParse(
                              savingsCtrl.text,
                            ),
                        });
                  },
                  child: const Text(
                    'Add Intervention',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showFreezeVersionDialog(
    BuildContext context,
    DecarbonizationScenarioModel scenario,
  ) {
    final nameCtrl = TextEditingController(
      text: 'v${scenario.currentVersion}.0 Approved Plan',
    );
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Freeze Scenario Version Snapshot'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Version Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Audit Notes / Approver',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: CIColors.forest800,
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                await ref
                    .read(enterpriseStrategyControllerProvider.notifier)
                    .freezeVersion(
                      widget.organizationId,
                      scenario.id,
                      nameCtrl.text.trim(),
                      descCtrl.text.trim(),
                    );
              },
              child: const Text(
                'Freeze Snapshot',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
