import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import '../../models/emission_factor_model.dart';
import '../../providers/enterprise_factors_controller.dart';

class EmissionFactorsTabView extends ConsumerStatefulWidget {
  const EmissionFactorsTabView({super.key});

  @override
  ConsumerState<EmissionFactorsTabView> createState() =>
      _EmissionFactorsTabViewState();
}

class _EmissionFactorsTabViewState
    extends ConsumerState<EmissionFactorsTabView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(enterpriseFactorsControllerProvider.notifier).loadFactors();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(enterpriseFactorsControllerProvider);
    final controller = ref.read(enterpriseFactorsControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header & Action Controls ────────────────────────────────
              LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 700;

                  final titleSection = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Authoritative Emission Factor Registry',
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
                              'VERIFIED REPOSITORY',
                              style: CITypography.badge.copyWith(fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Centralized, versioned emission factors from India CEA, UK DEFRA, US EPA eGRID, and enterprise sources.',
                        style: CITypography.bodyMuted,
                      ),
                    ],
                  );

                  final actionBtn = ElevatedButton.icon(
                    key: const Key('btn_add_custom_factor'),
                    onPressed: () => _showAddCustomFactorDialog(context),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Custom Factor'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CIColors.forest800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  );

                  if (isNarrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        titleSection,
                        const SizedBox(height: 12),
                        actionBtn,
                      ],
                    );
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: titleSection),
                      const SizedBox(width: 16),
                      actionBtn,
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // ── Notifications / Alerts ──────────────────────────────────
              if (state.errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.red,
                        ),
                        onPressed: controller.clearAlerts,
                      ),
                    ],
                  ),
                ),
              if (state.successMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF81C784)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: CIColors.forest800,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.successMessage!,
                          style: const TextStyle(
                            color: CIColors.forest800,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 16,
                          color: CIColors.forest800,
                        ),
                        onPressed: controller.clearAlerts,
                      ),
                    ],
                  ),
                ),

              // ── Summary KPI Cards ───────────────────────────────────────
              Builder(
                builder: (context) {
                  final screenWidth = MediaQuery.sizeOf(context).width;
                  final isNarrow = screenWidth < 700;
                  final itemWidth = screenWidth < 500
                      ? (screenWidth - 32).clamp(200.0, 500.0)
                      : (screenWidth - 64).clamp(200.0, 400.0) / 2;

                  final card1 = _buildMetricCard(
                    title: 'Active Registry Factors',
                    value: '${state.factors.length}',
                    subtitle: 'Version-controlled factors',
                    icon: Icons.hub_rounded,
                    color: CIColors.forest800,
                  );
                  final card2 = _buildMetricCard(
                    title: 'India CEA Electricity',
                    value:
                        '${state.factors.where((f) => f.geography == 'IN' || f.sourceOrganization.contains('CEA')).length}',
                    subtitle: 'CO2 baseline database v19',
                    icon: Icons.electric_bolt_rounded,
                    color: const Color(0xFFD97706),
                  );
                  final card3 = _buildMetricCard(
                    title: 'UK DEFRA Factors',
                    value:
                        '${state.factors.where((f) => f.geography == 'GB' || f.sourceOrganization.contains('DEFRA')).length}',
                    subtitle: '2024 Conversion factors',
                    icon: Icons.public_rounded,
                    color: const Color(0xFF059669),
                  );
                  final card4 = _buildMetricCard(
                    title: 'US EPA eGRID',
                    value:
                        '${state.factors.where((f) => f.geography == 'US' || f.sourceOrganization.contains('EPA')).length}',
                    subtitle: 'Subregion emission factors',
                    icon: Icons.eco_rounded,
                    color: const Color(0xFF2563EB),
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
              const SizedBox(height: 24),

              // ── Search & Filter Controls ────────────────────────────────
              CICard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search bar
                    TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText:
                            'Search factor name, activity or geography (e.g. CEA, DEFRA, Diesel, Grid)...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 16),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  controller.setSearchQuery('');
                                },
                              )
                            : null,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (val) => controller.setSearchQuery(val),
                    ),
                    const SizedBox(height: 12),

                    // Geography pills
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            'ALL',
                            'All Geographies',
                            state.selectedGeography,
                            controller.setGeography,
                          ),
                          _buildFilterChip(
                            'IN',
                            'India (CEA)',
                            state.selectedGeography,
                            controller.setGeography,
                          ),
                          _buildFilterChip(
                            'GB',
                            'United Kingdom (DEFRA)',
                            state.selectedGeography,
                            controller.setGeography,
                          ),
                          _buildFilterChip(
                            'US',
                            'United States (EPA eGRID)',
                            state.selectedGeography,
                            controller.setGeography,
                          ),
                          _buildFilterChip(
                            'GLOBAL',
                            'Global / International',
                            state.selectedGeography,
                            controller.setGeography,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Category pills
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            'ALL',
                            'All Categories',
                            state.selectedCategory,
                            controller.setCategory,
                          ),
                          _buildFilterChip(
                            'ELECTRICITY',
                            'Electricity',
                            state.selectedCategory,
                            controller.setCategory,
                          ),
                          _buildFilterChip(
                            'STATIONARY_FUEL',
                            'Stationary Fuel',
                            state.selectedCategory,
                            controller.setCategory,
                          ),
                          _buildFilterChip(
                            'COMPANY_VEHICLES',
                            'Vehicles',
                            state.selectedCategory,
                            controller.setCategory,
                          ),
                          _buildFilterChip(
                            'REFRIGERANTS',
                            'Refrigerants',
                            state.selectedCategory,
                            controller.setCategory,
                          ),
                          _buildFilterChip(
                            'BUSINESS_TRAVEL',
                            'Business Travel',
                            state.selectedCategory,
                            controller.setCategory,
                          ),
                          _buildFilterChip(
                            'FREIGHT_TRANSPORTATION',
                            'Freight',
                            state.selectedCategory,
                            controller.setCategory,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Emission Factors Table ──────────────────────────────────
              CICard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          Text(
                            'Authoritative Emission Factors',
                            style: CITypography.h3,
                          ),
                          Text(
                            'Showing ${state.factors.length} registry entries',
                            style: CITypography.caption.copyWith(
                              color: CIColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: CIColors.borderLight,
                    ),
                    if (state.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: CIColors.forest800,
                          ),
                        ),
                      )
                    else if (state.factors.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          children: [
                            Icon(
                              Icons.policy_outlined,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No emission factors found',
                              style: CITypography.h3,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try adjusting your search criteria or register a custom emission factor.',
                              style: CITypography.bodyMuted,
                            ),
                          ],
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            const Color(0xFFF9FAFB),
                          ),
                          dataRowMaxHeight: 64,
                          columnSpacing: 20,
                          columns: const [
                            DataColumn(
                              label: Text(
                                'FACTOR NAME / CATEGORY',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'GEOGRAPHY',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'ACTIVITY / UNIT',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'EMISSION FACTOR',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'GAS COVERAGE',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'SOURCE / PUB YEAR',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'VERSION',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'STATUS',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'ACTIONS',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ],
                          rows: state.factors.map((f) {
                            return DataRow(
                              cells: [
                                DataCell(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        f.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        f.category,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: CIColors.forest800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      f.geography,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                        color: Colors.blue.shade800,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${f.applicableActivity} (${f.unit})',
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${f.co2eFactor.toStringAsFixed(4)} ${f.factorUnit}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: CIColors.forest800,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Wrap(
                                    spacing: 4,
                                    children: f.gasCoverage.keys.map((g) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                        child: Text(
                                          g,
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                DataCell(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        f.sourceOrganization,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        '${f.publicationYear}',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: CIColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    'v${f.version}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                                DataCell(_buildApprovalBadge(f.approvalStatus)),
                                DataCell(
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_calendar_rounded,
                                      size: 18,
                                      color: CIColors.forest800,
                                    ),
                                    tooltip: 'Publish New Version',
                                    onPressed: () =>
                                        _showVersionFactorDialog(context, f),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return CICard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: CITypography.caption.copyWith(
                    color: CIColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: CITypography.h2.copyWith(color: color)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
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

  Widget _buildFilterChip(
    String key,
    String label,
    String selected,
    ValueChanged<String> onSelect,
  ) {
    final isSelected = selected == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelect(key),
        selectedColor: CIColors.forestBadgeBg,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? CIColors.forest800 : const Color(0xFF4B5563),
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: isSelected ? CIColors.forest800 : CIColors.borderMedium,
          ),
        ),
      ),
    );
  }

  Widget _buildApprovalBadge(String status) {
    Color bg = Colors.green.shade50;
    Color fg = Colors.green.shade800;
    if (status != 'APPROVED') {
      bg = Colors.amber.shade50;
      fg = Colors.amber.shade800;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 10.5,
        ),
      ),
    );
  }

  // ── Add Custom Factor Dialog ──────────────────────────────────────────────
  void _showAddCustomFactorDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String name = '';
    String category = 'ELECTRICITY';
    String geography = 'IN';
    String applicableActivity = '';
    String unit = 'kWh';
    String factorValueStr = '';
    String sourceOrg = '';
    String sourceRef = '';
    int pubYear = DateTime.now().year;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isSubmitting = ref
                .watch(enterpriseFactorsControllerProvider)
                .isSubmitting;

            final screenSize = MediaQuery.sizeOf(context);
            final screenWidth = screenSize.width;
            final viewInsets = MediaQuery.viewInsetsOf(context);
            final maxFormHeight = (screenSize.height - viewInsets.bottom - 220)
                .clamp(0.0, 600.0)
                .toDouble();

            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Row(
                children: [
                  const Icon(Icons.add_box_outlined, color: CIColors.forest800),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Register Authoritative Emission Factor',
                      style: CITypography.h3,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: screenWidth < 600 ? double.maxFinite : 500.0,
                child: Form(
                  key: formKey,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxFormHeight),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'Factor Name (e.g. State Grid Factor)',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                            onSaved: (v) => name = v?.trim() ?? '',
                          ),
                          const SizedBox(height: 12),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final fieldWidth = screenWidth < 600
                                  ? constraints.maxWidth
                                  : (constraints.maxWidth - 8) / 2;
                              return Wrap(
                                spacing: 8,
                                runSpacing: 12,
                                children: [
                                  SizedBox(
                                    width: fieldWidth,
                                    child: DropdownButtonFormField<String>(
                                      initialValue: category,
                                      decoration: const InputDecoration(
                                        labelText: 'Category',
                                        border: OutlineInputBorder(),
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'ELECTRICITY',
                                          child: Text('Electricity'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'STATIONARY_FUEL',
                                          child: Text('Stationary Fuel'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'COMPANY_VEHICLES',
                                          child: Text('Vehicles'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'REFRIGERANTS',
                                          child: Text('Refrigerants'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'BUSINESS_TRAVEL',
                                          child: Text('Travel'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'FREIGHT_TRANSPORTATION',
                                          child: Text('Freight'),
                                        ),
                                      ],
                                      onChanged: (v) => setDialogState(
                                        () => category = v ?? 'ELECTRICITY',
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: fieldWidth,
                                    child: TextFormField(
                                      initialValue: geography,
                                      decoration: const InputDecoration(
                                        labelText:
                                            'Geography (e.g. IN, GB, US)',
                                        border: OutlineInputBorder(),
                                      ),
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                          ? 'Required'
                                          : null,
                                      onSaved: (v) => geography =
                                          v?.trim().toUpperCase() ?? 'IN',
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            decoration: const InputDecoration(
                              labelText:
                                  'Applicable Activity (e.g. Grid Electricity)',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                            onSaved: (v) =>
                                applicableActivity = v?.trim() ?? '',
                          ),
                          const SizedBox(height: 12),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final availableWidth = constraints.maxWidth - 8;
                              final isNarrow = screenWidth < 600;
                              return Wrap(
                                spacing: 8,
                                runSpacing: 12,
                                children: [
                                  SizedBox(
                                    width: isNarrow
                                        ? constraints.maxWidth
                                        : availableWidth * 0.6,
                                    child: TextFormField(
                                      decoration: const InputDecoration(
                                        labelText: 'Factor Value (kg CO2e)',
                                        border: OutlineInputBorder(),
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty)
                                          return 'Required';
                                        final n = double.tryParse(v);
                                        if (n == null || n <= 0)
                                          return 'Must be > 0';
                                        return null;
                                      },
                                      onSaved: (v) =>
                                          factorValueStr = v?.trim() ?? '',
                                    ),
                                  ),
                                  SizedBox(
                                    width: isNarrow
                                        ? constraints.maxWidth
                                        : availableWidth * 0.4,
                                    child: TextFormField(
                                      initialValue: unit,
                                      decoration: const InputDecoration(
                                        labelText: 'Activity Unit',
                                        border: OutlineInputBorder(),
                                      ),
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                          ? 'Required'
                                          : null,
                                      onSaved: (v) => unit = v?.trim() ?? '',
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            decoration: const InputDecoration(
                              labelText:
                                  'Source Organization (e.g. India CEA, DEFRA)',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                            onSaved: (v) => sourceOrg = v?.trim() ?? '',
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            decoration: const InputDecoration(
                              labelText:
                                  'Source Reference / Publication Document',
                              border: OutlineInputBorder(),
                            ),
                            onSaved: (v) => sourceRef = v?.trim() ?? '',
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            initialValue: '$pubYear',
                            decoration: const InputDecoration(
                              labelText: 'Publication Year',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onSaved: (v) =>
                                pubYear = int.tryParse(v ?? '') ?? 2024,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (formKey.currentState?.validate() == true) {
                            formKey.currentState?.save();
                            final success = await ref
                                .read(
                                  enterpriseFactorsControllerProvider.notifier,
                                )
                                .createCustomFactor({
                                  'name': name,
                                  'category': category,
                                  'geography': geography,
                                  'applicable_activity': applicableActivity,
                                  'unit': unit,
                                  'co2e_factor': double.parse(factorValueStr),
                                  'factor_unit':
                                      'kg_co2e_per_${unit.toLowerCase()}',
                                  'source_organization': sourceOrg,
                                  if (sourceRef.isNotEmpty)
                                    'source_reference': sourceRef,
                                  'publication_year': pubYear,
                                  'gas_coverage': {
                                    'CO2': true,
                                    'CH4': false,
                                    'N2O': false,
                                  },
                                });
                            if (success && dialogCtx.mounted) {
                              Navigator.of(dialogCtx).pop();
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CIColors.forest800,
                    foregroundColor: Colors.white,
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Publish Factor'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ── Version Factor Dialog ─────────────────────────────────────────────────
  void _showVersionFactorDialog(
    BuildContext context,
    EmissionFactorModel factor,
  ) {
    final formKey = GlobalKey<FormState>();
    String newVersion = '1.1';
    try {
      final v = double.tryParse(factor.version);
      if (v != null) {
        newVersion = (v + 0.1).toStringAsFixed(1);
      }
    } catch (_) {}

    String newFactorValue = factor.co2eFactor.toString();
    String sourceRef = factor.sourceReference ?? '';
    int pubYear = DateTime.now().year;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isSubmitting = ref
                .watch(enterpriseFactorsControllerProvider)
                .isSubmitting;

            final screenWidth = MediaQuery.sizeOf(context).width;

            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Row(
                children: [
                  const Icon(
                    Icons.history_edu_rounded,
                    color: CIColors.forest800,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Publish New Version for ${factor.name}',
                      style: CITypography.h3,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: screenWidth < 520 ? double.maxFinite : 480.0,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Current version: v${factor.version} (${factor.co2eFactor} ${factor.factorUnit}). Superseding this factor will deprecate previous active version.',
                        style: CITypography.bodyMuted,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        initialValue: newVersion,
                        decoration: const InputDecoration(
                          labelText: 'New Version Label (e.g. 1.1 or 2.0)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                        onSaved: (v) => newVersion = v?.trim() ?? '',
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: newFactorValue,
                        decoration: InputDecoration(
                          labelText: 'New CO2e Factor (${factor.factorUnit})',
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Required';
                          final n = double.tryParse(v);
                          if (n == null || n <= 0) return 'Must be > 0';
                          return null;
                        },
                        onSaved: (v) => newFactorValue = v?.trim() ?? '',
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: sourceRef,
                        decoration: const InputDecoration(
                          labelText: 'Updated Source Reference / Document',
                          border: OutlineInputBorder(),
                        ),
                        onSaved: (v) => sourceRef = v?.trim() ?? '',
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: '$pubYear',
                        decoration: const InputDecoration(
                          labelText: 'Publication Year',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onSaved: (v) => pubYear = int.tryParse(v ?? '') ?? 2024,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (formKey.currentState?.validate() == true) {
                            formKey.currentState?.save();
                            final success = await ref
                                .read(
                                  enterpriseFactorsControllerProvider.notifier,
                                )
                                .versionFactor(factor.id, {
                                  'version': newVersion,
                                  'co2e_factor': double.parse(newFactorValue),
                                  'publication_year': pubYear,
                                  if (sourceRef.isNotEmpty)
                                    'source_reference': sourceRef,
                                });
                            if (success && dialogCtx.mounted) {
                              Navigator.of(dialogCtx).pop();
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CIColors.forest800,
                    foregroundColor: Colors.white,
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Publish Version'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
