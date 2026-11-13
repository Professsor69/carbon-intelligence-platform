import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../models/personal_initiative_model.dart';
import '../../providers/personal_initiatives_controller.dart';
import '../widgets/initiative_attribution_dialog.dart';

/// Personal Reduction Attribution & Initiatives View (US-10-P & US-07)
/// ====================================================================
/// Implements AC-10-01 through AC-10-06 and FR-10-01 through FR-10-10.
class InsightsTabView extends ConsumerStatefulWidget {
  const InsightsTabView({super.key});

  @override
  ConsumerState<InsightsTabView> createState() => _InsightsTabViewState();
}

class _InsightsTabViewState extends ConsumerState<InsightsTabView> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'transportation';
  DateTime _selectedStartDate = DateTime.now().subtract(
    const Duration(days: 14),
  );
  double _targetReduction = 20.0;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initiativesState = ref.watch(personalInitiativesControllerProvider);
    final initiativesController = ref.read(
      personalInitiativesControllerProvider.notifier,
    );
    final isDesktop = context.isDesktop;
    final initiatives = initiativesState.initiatives;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── 1. Header Banner & Record Action ───────────────────────
              _buildHeader(context, initiativesController),
              const SizedBox(height: 20),

              // ── 2. Summary KPI Ribbon ──────────────────────────────────
              _buildSummaryRibbon(initiatives),
              const SizedBox(height: 24),

              // ── 3. Initiatives List (AC-10-04, FR-10-08) ───────────────
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  const Text(
                    'Active Reduction Initiatives',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  Text(
                    '${initiatives.length} initiatives tracked',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: CIColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (initiativesState.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Loading reduction initiatives...',
                      style: TextStyle(
                        fontSize: 13,
                        color: CIColors.textSecondary,
                      ),
                    ),
                  ),
                )
              else if (initiatives.isEmpty)
                _buildEmptyState(context, initiativesController)
              else
                ...initiatives.map(
                  (init) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildInitiativeCard(
                      context,
                      init,
                      initiativesController,
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // ── 4. Decarbonization Hotspots & AI Linkage (US-07 & US-10)
              _buildHotspotsAndIntegrationCard(context),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 1. HEADER & ACTIONS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildHeader(
    BuildContext context,
    PersonalInitiativesNotifier controller,
  ) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.track_changes_rounded,
                    color: Color(0xFF059669),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Reduction Attribution Tracking',
                    style: TextStyle(
                      fontSize: MediaQuery.sizeOf(context).width < 500
                          ? 19
                          : 24,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF111827),
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Measure before-and-after emission trends and attribute real impact to your lifestyle changes (US-10-P)',
              style: TextStyle(fontSize: 13.5, color: Color(0xFF6B7280)),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => _showCreateInitiativeDialog(context, controller),
          icon: const Icon(Icons.add, size: 16),
          label: const Text(
            'Record New Initiative',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F291E),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 2. SUMMARY RIBBON
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildSummaryRibbon(List<InitiativeSummaryModel> list) {
    final verified = list.where((i) => i.hasSufficientData).toList();
    final double totalDailySaving = verified.fold(
      0.0,
      (acc, i) => acc + (i.estimatedDailySavingKg ?? 0.0),
    );
    final double avgPct = verified.isNotEmpty
        ? verified.fold(0.0, (acc, i) => acc + (i.percentageReduction ?? 0.0)) /
              verified.length
        : 0.0;

    return Builder(
      builder: (context) {
        final isNarrow = MediaQuery.sizeOf(context).width < 600;
        final item1 = _buildRibbonItem(
          label: 'Total Initiatives',
          value: '${list.length}',
          subtext: '${verified.length} verified attribution',
        );
        final item2 = _buildRibbonItem(
          label: 'Measured Daily Reduction',
          value: '−${totalDailySaving.toStringAsFixed(1)} kg',
          subtext: 'CO₂e saved / day',
        );
        final item3 = _buildRibbonItem(
          label: 'Average Footprint Drop',
          value: '${avgPct.toStringAsFixed(1)}%',
          subtext: 'across active changes',
        );

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F291E),
            borderRadius: BorderRadius.circular(10),
          ),
          child: isNarrow
              ? Column(
                  children: [
                    item1,
                    const Divider(height: 20, color: Color(0xFF1B3B2B)),
                    item2,
                    const Divider(height: 20, color: Color(0xFF1B3B2B)),
                    item3,
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    item1,
                    Container(
                      width: 1,
                      height: 36,
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                    item2,
                    Container(
                      width: 1,
                      height: 36,
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                    item3,
                  ],
                ),
        );
      },
    );
  }

  Widget _buildRibbonItem({
    required String label,
    required String value,
    required String subtext,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF86EFAC),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtext,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 3. INITIATIVE CARD (AC-10-02, AC-10-04, AC-10-06)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildInitiativeCard(
    BuildContext context,
    InitiativeSummaryModel init,
    PersonalInitiativesNotifier controller,
  ) {
    return Builder(
      builder: (context) {
        final isNarrow = MediaQuery.sizeOf(context).width < 600;
        final resultsChip = init.hasSufficientData
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Column(
                  crossAxisAlignment: isNarrow
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Text(
                      '−${init.estimatedDailySavingKg?.toStringAsFixed(1) ?? '0.0'} kg/day',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF047857),
                      ),
                    ),
                    Text(
                      '${init.percentageReduction?.toStringAsFixed(1) ?? '0.0'}% achieved',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF065F46),
                      ),
                    ),
                  ],
                ),
              )
            : Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Pending Data',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB45309),
                      ),
                    ),
                    Text(
                      '< 7 days post-start (AC-10-06)',
                      style: TextStyle(fontSize: 10, color: Color(0xFF92400E)),
                    ),
                  ],
                ),
              );

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(CISpacing.radiusLg),
            border: Border.all(
              color: init.hasSufficientData
                  ? const Color(0xFFE5E7EB)
                  : const Color(0xFFFDE68A),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: init.categoryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.bolt,
                      color: init.categoryColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          init.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        if (init.description != null &&
                            init.description!.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            init.description!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CIColors.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                init.category.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF4B5563),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFFBBF7D0),
                                ),
                              ),
                              child: Text(
                                'Target: −${init.targetReductionPercentage.toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF166534),
                                ),
                              ),
                            ),
                            Text(
                              'Started ${init.startDate}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                        if (isNarrow) ...[
                          const SizedBox(height: 10),
                          resultsChip,
                        ],
                      ],
                    ),
                  ),
                  if (!isNarrow) resultsChip,
                ],
              ),

              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              const SizedBox(height: 12),

              // Actions Row (View Attribution Report)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  const Text(
                    'Estimates isolated using paired pre/post period normalization (FR-10-09)',
                    style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await controller.loadAttributionReport(init.id);
                      final state = ref.read(
                        personalInitiativesControllerProvider,
                      );
                      if (state.selectedReport != null && context.mounted) {
                        InitiativeAttributionDialog.show(
                          context,
                          state.selectedReport!,
                        );
                      }
                    },
                    icon: const Icon(Icons.analytics_outlined, size: 14),
                    label: const Text(
                      'View Attribution Report & Trend (US-10-P)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F291E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 4. HOTSPOTS & AI INTEGRATION (US-07 & US-10)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildHotspotsAndIntegrationCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 16,
                  color: Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Emissions Hotspots',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Recommended Opportunities',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF047857),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Based on your tracked activity logs, your top two emission drivers are Daily Commuting (58% of footprint) and Grid Electricity (27%). Initiatives addressing these areas have the highest reduction potential.',
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF4B5563),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildOpportunityChip(
                label:
                    'Replace 2 car commutes with public transit (Est: −3.2 kg/day)',
                onAdopt: () => _adoptQuickInitiative(
                  'Subway & Cycling Commute on Tuesdays/Thursdays',
                  'transportation',
                  25.0,
                ),
              ),
              _buildOpportunityChip(
                label:
                    'Thermostat 1.5°C lower & off-peak washing (Est: −1.4 kg/day)',
                onAdopt: () => _adoptQuickInitiative(
                  'Smart Thermostat & Off-Peak Electricity',
                  'electricity',
                  15.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOpportunityChip({
    required String label,
    required VoidCallback onAdopt,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final adoptButton = InkWell(
            onTap: onAdopt,
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0F291E),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Adopt Initiative',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          );
          final opportunityText = Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF374151),
              fontWeight: FontWeight.w500,
            ),
          );

          if (constraints.maxWidth < 500) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                opportunityText,
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerRight, child: adoptButton),
              ],
            );
          }

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [opportunityText, const SizedBox(width: 10), adoptButton],
          );
        },
      ),
    );
  }

  void _adoptQuickInitiative(String title, String category, double targetPct) {
    ref
        .read(personalInitiativesControllerProvider.notifier)
        .createInitiative(
          title: title,
          description: 'Adopted from AI recommendation hotspot analysis.',
          startDate: DateTime.now(),
          category: category,
          targetReductionPercentage: targetPct,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Adopted "$title" as a reduction initiative!')),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    PersonalInitiativesNotifier controller,
  ) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.track_changes_outlined,
            size: 40,
            color: Color(0xFF9CA3AF),
          ),
          const SizedBox(height: 12),
          const Text(
            'No lifestyle initiatives recorded yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Create an initiative to track before-and-after emission trends and verify which strategies truly reduce your carbon footprint (US-10-P).',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () => _showCreateInitiativeDialog(context, controller),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F291E),
            ),
            child: const Text(
              'Record First Initiative',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CREATE INITIATIVE DIALOG (AC-10-01)
  // ───────────────────────────────────────────────────────────────────────────
  void _showCreateInitiativeDialog(
    BuildContext context,
    PersonalInitiativesNotifier controller,
  ) {
    _titleController.clear();
    _descriptionController.clear();
    _selectedCategory = 'transportation';
    _selectedStartDate = DateTime.now();
    _targetReduction = 20.0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text(
            'Record Reduction Initiative (US-10-P)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Specify the lifestyle change you are implementing. The system will benchmark your emissions before and after the start date to measure attribution.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Initiative Title *',
                      hintText:
                          'e.g. Switch Midweek Commute to Metro & Cycling',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descriptionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      hintText:
                          'Take the subway on Tuesdays and Thursdays instead of driving personal car',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Target Activity Category',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'transportation',
                        child: Text('Transportation & Commuting'),
                      ),
                      DropdownMenuItem(
                        value: 'electricity',
                        child: Text('Electricity & Household Power'),
                      ),
                      DropdownMenuItem(
                        value: 'diet',
                        child: Text('Diet & Food'),
                      ),
                      DropdownMenuItem(
                        value: 'waste',
                        child: Text('Waste & Goods'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null)
                        setModalState(() => _selectedCategory = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Implementation Date: ${_selectedStartDate.year}-${_selectedStartDate.month.toString().padLeft(2, '0')}-${_selectedStartDate.day.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedStartDate,
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 90),
                            ),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setModalState(() => _selectedStartDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today, size: 14),
                        label: const Text('Pick Date'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Target Reduction: ${_targetReduction.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Slider(
                    value: _targetReduction,
                    min: 5.0,
                    max: 60.0,
                    divisions: 11,
                    label: '${_targetReduction.toStringAsFixed(0)}%',
                    activeColor: const Color(0xFF0F291E),
                    onChanged: (val) =>
                        setModalState(() => _targetReduction = val),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = _titleController.text.trim();
                if (title.isNotEmpty) {
                  await controller.createInitiative(
                    title: title,
                    description: _descriptionController.text.trim(),
                    startDate: _selectedStartDate,
                    category: _selectedCategory,
                    targetReductionPercentage: _targetReduction,
                  );
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Initiative "$title" recorded and tracking started!',
                        ),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F291E),
              ),
              child: const Text(
                'Record Initiative',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
