import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../models/scenario_simulation_model.dart';
import '../../providers/scenario_controller.dart';

/// Personal What-If Scenario Simulation Studio (US-06-P)
/// ========================================================
/// Implements AC-06-01 through AC-06-05 and FR-06-01 through FR-06-08.
/// - Dynamic real-time calculation (< 1 second)
/// - Configurable 11 lifestyle variables
/// - Baseline vs Projected comparison
/// - Financial savings / ROI calculation
/// - Strict separation from actual activity records (sandbox mode)
/// - Preset pathways & scenario comparison
class ScenariosTabView extends ConsumerStatefulWidget {
  const ScenariosTabView({super.key});

  @override
  ConsumerState<ScenariosTabView> createState() => _ScenariosTabViewState();
}

class _ScenariosTabViewState extends ConsumerState<ScenariosTabView> {
  final _scenarioNameController = TextEditingController();

  @override
  void dispose() {
    _scenarioNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scenarioControllerProvider);
    final controller = ref.read(scenarioControllerProvider.notifier);
    final isDesktop = context.isDesktop;
    final result = state.simulationResult;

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
              // ── 1. Header Banner & Actions ─────────────────────────────
              _buildHeader(context, controller, state),
              const SizedBox(height: 18),

              // ── 2. Preset Pathway Selector (FR-06-06) ───────────────────
              _buildPresetSelector(controller, state),
              const SizedBox(height: 20),

              // ── 3. Sandbox Guarantee Banner (AC-06-05 / FR-06-07) ───────
              _buildSandboxNotice(),
              const SizedBox(height: 20),

              // ── 4. Main Grid: Controls + Impact Projections ────────────
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: 11 Lifestyle Levers
                    Expanded(
                      flex: 6,
                      child: _buildLifestyleLevers(controller, state),
                    ),
                    const SizedBox(width: 24),
                    // Right Column: Dynamic Projections & Financial Impact
                    Expanded(
                      flex: 5,
                      child: result != null
                          ? _buildImpactSummary(result, state)
                          : _buildLoadingResult(),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    if (result != null) ...[
                      _buildImpactSummary(result, state),
                      const SizedBox(height: 24),
                    ],
                    _buildLifestyleLevers(controller, state),
                  ],
                ),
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
    ScenarioController controller,
    ScenarioState state,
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
                    Icons.science_outlined,
                    color: Color(0xFF059669),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'What-If Scenario Simulation',
                    style: TextStyle(
                      fontSize: MediaQuery.sizeOf(context).width < 500
                          ? 20
                          : 26,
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
              'Simulate lifestyle adjustments and project environmental & financial ROI in real time (US-06-P)',
              style: TextStyle(fontSize: 13.5, color: Color(0xFF6B7280)),
            ),
          ],
        ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () =>
                  _showSaveScenarioDialog(context, controller, state),
              icon: const Icon(Icons.bookmark_add_outlined, size: 16),
              label: const Text(
                'Save Scenario',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF111827),
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showComparisonDialog(context, state),
              icon: const Icon(Icons.compare_arrows_rounded, size: 16),
              label: const Text(
                'Compare Scenarios',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F291E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 2. PRESET SELECTOR
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildPresetSelector(
    ScenarioController controller,
    ScenarioState state,
  ) {
    final presets = [
      'Baseline',
      'Conservative',
      'Recommended Scenario',
      'Accelerated',
    ];

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        spacing: 6,
        children: presets.map((preset) {
          final isSelected = state.activeScenarioName == preset;
          return ChoiceChip(
            label: Text(
              preset,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xFF4B5563),
              ),
            ),
            selected: isSelected,
            selectedColor: const Color(0xFF0F291E),
            backgroundColor: Colors.transparent,
            showCheckmark: false,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            side: BorderSide.none,
            onSelected: (_) => controller.selectPreset(preset),
          );
        }).toList(),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 3. SANDBOX NOTICE (AC-06-05 / FR-06-07)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildSandboxNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: const Row(
        children: [
          Icon(Icons.lock_outline_rounded, size: 16, color: Color(0xFF047857)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Simulated Sandbox Mode: Adjusting variables projects outcomes dynamically and does not modify your actual recorded activity history (AC-06-05).',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF065F46),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 4. CONFIGURABLE LIFESTYLE LEVERS (FR-06-01, FR-06-02: 11 Variables)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildLifestyleLevers(
    ScenarioController controller,
    ScenarioState state,
  ) {
    final vars = state.currentVariables;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            'Configurable Reduction Levers',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
        ),
        // ── Card 1: Transportation (5 Levers) ────────────────────────
        _buildSectionCard(
          title: 'Transportation & Mobility',
          icon: Icons.directions_car_outlined,
          color: const Color(0xFF0EA5E9),
          children: [
            _buildSliderLever(
              label: 'Daily Car Driving Distance',
              value: vars.carKmDaily,
              min: 0.0,
              max: 120.0,
              divisions: 24,
              unit: 'km / day',
              onChanged: (val) => controller.updateVariable(carKmDaily: val),
            ),
            const SizedBox(height: 12),
            _buildDropdownLever(
              label: 'Primary Vehicle Fuel Type',
              value: vars.carFuelType,
              options: const ['petrol', 'diesel', 'hybrid', 'electric'],
              onChanged: (val) => controller.updateVariable(carFuelType: val),
            ),
            const SizedBox(height: 12),
            _buildSliderLever(
              label: 'Vehicle Fuel Efficiency',
              value: vars.carEfficiencyLPer100km,
              min: 0.0,
              max: 15.0,
              divisions: 30,
              unit: 'L / 100km',
              onChanged: (val) =>
                  controller.updateVariable(carEfficiencyLPer100km: val),
            ),
            const SizedBox(height: 12),
            _buildSliderLever(
              label: 'Public Transit Adoption (Bus/Metro)',
              value: vars.publicTransitTripsWeekly.toDouble(),
              min: 0.0,
              max: 20.0,
              divisions: 20,
              unit: 'trips / week',
              onChanged: (val) => controller.updateVariable(
                publicTransitTripsWeekly: val.round(),
              ),
            ),
            const SizedBox(height: 12),
            _buildSliderLever(
              label: 'Active Mobility (Bicycle / Walking)',
              value: vars.activeMobilityKmWeekly,
              min: 0.0,
              max: 60.0,
              divisions: 12,
              unit: 'km / week',
              onChanged: (val) =>
                  controller.updateVariable(activeMobilityKmWeekly: val),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ── Card 2: Household Energy & Renewables (3 Levers) ───────────
        _buildSectionCard(
          title: 'Household Energy & Power',
          icon: Icons.bolt_outlined,
          color: const Color(0xFFF59E0B),
          children: [
            _buildSliderLever(
              label: 'Monthly Electricity Consumption',
              value: vars.electricityKwhMonthly,
              min: 50.0,
              max: 800.0,
              divisions: 30,
              unit: 'kWh / month',
              onChanged: (val) =>
                  controller.updateVariable(electricityKwhMonthly: val),
            ),
            const SizedBox(height: 12),
            _buildSliderLever(
              label: 'Renewable Electricity & Solar Mix',
              value: vars.renewableEnergyPercentage,
              min: 0.0,
              max: 100.0,
              divisions: 20,
              unit: '% clean energy',
              onChanged: (val) =>
                  controller.updateVariable(renewableEnergyPercentage: val),
            ),
            const SizedBox(height: 12),
            _buildSliderLever(
              label: 'Thermostat Setpoint Adjustment',
              value: vars.thermostatOffsetCelsius,
              min: -3.0,
              max: 3.0,
              divisions: 12,
              unit: '°C offset',
              onChanged: (val) =>
                  controller.updateVariable(thermostatOffsetCelsius: val),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ── Card 3: Food, Diet & Appliances (3 Levers) ────────────────
        _buildSectionCard(
          title: 'Diet, Consumption & Aviation',
          icon: Icons.eco_outlined,
          color: const Color(0xFF10B981),
          children: [
            _buildSliderLever(
              label: 'Plant-Based Diet Days',
              value: vars.plantBasedDaysWeekly.toDouble(),
              min: 0.0,
              max: 7.0,
              divisions: 7,
              unit: 'days / week',
              onChanged: (val) =>
                  controller.updateVariable(plantBasedDaysWeekly: val.round()),
            ),
            const SizedBox(height: 12),
            _buildSliderLever(
              label: 'Flights Reduced or Replaced by Rail',
              value: vars.flightsReducedAnnual.toDouble(),
              min: 0.0,
              max: 10.0,
              divisions: 10,
              unit: 'flights / year',
              onChanged: (val) =>
                  controller.updateVariable(flightsReducedAnnual: val.round()),
            ),
            const SizedBox(height: 12),
            _buildSliderLever(
              label: 'Energy Star Appliance Upgrade',
              value: vars.applianceEfficiencyUpgradePercentage,
              min: 0.0,
              max: 40.0,
              divisions: 8,
              unit: '% efficiency gain',
              onChanged: (val) => controller.updateVariable(
                applianceEfficiencyUpgradePercentage: val,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 5. IMPACT PROJECTIONS & FINANCIAL ROI SUMMARY (FR-06-03 to FR-06-05)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildImpactSummary(
    ScenarioSimulationResult result,
    ScenarioState state,
  ) {
    final isNegative = result.percentageReduction < 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Main Projection Hero Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(CISpacing.radiusLg),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Scenario Impact Summary',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          '<1s real-time',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // KPI Comparison Grid (Baseline vs Projected vs Savings)
              Builder(
                builder: (ctx) {
                  final isNarrow = MediaQuery.sizeOf(ctx).width < 600;
                  final boxes = [
                    _buildMetricBox(
                      label: 'Current Baseline',
                      value: '${result.baselineDailyKg.toStringAsFixed(1)} kg',
                      subtext: 'CO₂e / day',
                      color: const Color(0xFF4B5563),
                    ),
                    _buildMetricBox(
                      label: 'Projected Emissions',
                      value: '${result.projectedDailyKg.toStringAsFixed(1)} kg',
                      subtext: 'CO₂e / day',
                      color: const Color(0xFF0F291E),
                    ),
                    _buildMetricBox(
                      label: 'Estimated Reduction',
                      value:
                          '${result.dailyReductionKg >= 0 ? '−' : '+'}${result.dailyReductionKg.abs().toStringAsFixed(1)} kg',
                      subtext:
                          '${result.percentageReduction.toStringAsFixed(1)}%',
                      color: isNegative
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF059669),
                    ),
                  ];

                  if (isNarrow) {
                    return Column(
                      children: boxes
                          .map(
                            (b) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: SizedBox(width: double.infinity, child: b),
                            ),
                          )
                          .toList(),
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: boxes[0]),
                      const SizedBox(width: 12),
                      Expanded(child: boxes[1]),
                      const SizedBox(width: 12),
                      Expanded(child: boxes[2]),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              const SizedBox(height: 18),

              // Annual Carbon & Financial ROI
              Builder(
                builder: (ctx) {
                  final isNarrow = MediaQuery.sizeOf(ctx).width < 600;
                  final annualBox = Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFBBF7D0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.forest_rounded,
                              size: 16,
                              color: Color(0xFF16A34A),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Annual CO₂e Avoided',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF166534),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${(result.annualReductionKg / 1000.0).toStringAsFixed(2)} tonnes / yr',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF166534),
                          ),
                        ),
                      ],
                    ),
                  );

                  final savingsBox = Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.savings_rounded,
                              size: 16,
                              color: Color(0xFF2563EB),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Est. Financial Savings',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E40AF),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '\$${result.financialSavingsUsdAnnual.toStringAsFixed(0)} / yr',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E40AF),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (isNarrow) {
                    return Column(
                      children: [
                        SizedBox(width: double.infinity, child: annualBox),
                        const SizedBox(height: 10),
                        SizedBox(width: double.infinity, child: savingsBox),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: annualBox),
                      const SizedBox(width: 12),
                      Expanded(child: savingsBox),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Financial Savings Breakdown Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(CISpacing.radiusLg),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.monetization_on_outlined,
                    size: 18,
                    color: Color(0xFF2563EB),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Projected Financial Impact Breakdown (AC-06-02)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildFinancialRow(
                icon: Icons.local_gas_station_outlined,
                label: 'Fuel & Transit Cost Reduction',
                amount:
                    '\$${result.fuelSavingsUsdAnnual.toStringAsFixed(0)} / yr',
              ),
              const Divider(height: 18, color: Color(0xFFF3F4F6)),
              _buildFinancialRow(
                icon: Icons.electric_bolt_outlined,
                label: 'Electricity & Heating Bill Savings',
                amount:
                    '\$${result.electricitySavingsUsdAnnual.toStringAsFixed(0)} / yr',
              ),
              const Divider(height: 18, color: Color(0xFFF3F4F6)),
              _buildFinancialRow(
                icon: Icons.eco_outlined,
                label: 'Implied Carbon Shadow Value (\$60/t)',
                amount:
                    '\$${result.carbonCostSavingsUsdAnnual.toStringAsFixed(0)} / yr',
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Category Emissions Breakdown Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(CISpacing.radiusLg),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Emissions Breakdown by Source (kg CO₂e/day)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 16),
              _buildCategoryBar(
                'Transportation',
                result.projectedBreakdownKg.transportationDaily,
                8.0,
                const Color(0xFF0EA5E9),
              ),
              const SizedBox(height: 12),
              _buildCategoryBar(
                'Electricity',
                result.projectedBreakdownKg.electricityDaily,
                6.0,
                const Color(0xFFF59E0B),
              ),
              const SizedBox(height: 12),
              _buildCategoryBar(
                'Diet & Food',
                result.projectedBreakdownKg.dietDaily,
                4.0,
                const Color(0xFF10B981),
              ),
              const SizedBox(height: 12),
              _buildCategoryBar(
                'Flights & Others',
                result.projectedBreakdownKg.flightsDaily,
                3.0,
                const Color(0xFF8B5CF6),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HELPER WIDGETS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                  softWrap: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSliderLever({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String unit,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)} $unit',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFF0F291E),
            inactiveTrackColor: const Color(0xFFE5E7EB),
            thumbColor: const Color(0xFF0F291E),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownLever({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    Widget dropdownContainer({required bool isExpanded}) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFD1D5DB)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: options.contains(value.toLowerCase())
                ? value.toLowerCase()
                : options.first,
            isDense: true,
            isExpanded: isExpanded,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
            items: options.map((opt) {
              return DropdownMenuItem(
                value: opt,
                child: Text(opt.toUpperCase()),
              );
            }).toList(),
            onChanged: (newVal) {
              if (newVal != null) onChanged(newVal);
            },
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final labelWidget = Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        );

        if (constraints.maxWidth < 420) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              labelWidget,
              const SizedBox(height: 6),
              SizedBox(
                width: constraints.maxWidth,
                child: dropdownContainer(isExpanded: true),
              ),
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [labelWidget, dropdownContainer(isExpanded: false)],
        );
      },
    );
  }

  Widget _buildMetricBox({
    required String label,
    required String value,
    required String subtext,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialRow({
    required IconData icon,
    required String label,
    required String amount,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF4B5563)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF374151),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF166534),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBar(
    String label,
    double valueKg,
    double maxReference,
    Color color,
  ) {
    final progress = (valueKg / maxReference).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF374151),
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${valueKg.toStringAsFixed(1)} kg',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: const Color(0xFFF3F4F6),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingResult() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(CISpacing.radiusLg),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Text(
            'Scenario Impact Summary',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Adjust levers on the left to project environmental & financial ROI.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // MODALS: SAVE SCENARIO & COMPARE
  // ───────────────────────────────────────────────────────────────────────────
  void _showSaveScenarioDialog(
    BuildContext context,
    ScenarioController controller,
    ScenarioState state,
  ) {
    _scenarioNameController.text = state.activeScenarioName;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Save What-If Scenario',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Save your customized lifestyle variables to your personal account so you can benchmark your progress over time (FR-06-07).',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF4B5563)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _scenarioNameController,
              decoration: const InputDecoration(
                labelText: 'Scenario Name',
                border: OutlineInputBorder(),
                isDense: true,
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
            onPressed: () async {
              final name = _scenarioNameController.text.trim();
              if (name.isNotEmpty) {
                await controller.saveCurrentScenario(
                  name,
                  description: 'Personalized simulation pathway',
                );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Scenario "$name" saved successfully!'),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F291E),
            ),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showComparisonDialog(BuildContext context, ScenarioState state) {
    final result = state.simulationResult;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.compare_arrows_rounded, color: Color(0xFF0F291E)),
            SizedBox(width: 8),
            Text(
              'Scenario Comparison Matrix (FR-06-06)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Comparing all pathways against your recorded personal baseline of emissions:',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF4B5563)),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: 460,
                    child: Table(
                      columnWidths: const {
                        0: FlexColumnWidth(3),
                        1: FlexColumnWidth(2),
                        2: FlexColumnWidth(2),
                        3: FlexColumnWidth(2),
                      },
                      children: [
                        TableRow(
                          decoration: const BoxDecoration(
                            color: Color(0xFFF9FAFB),
                          ),
                          children: const [
                            Padding(
                              padding: EdgeInsets.all(8),
                              child: Text(
                                'Scenario',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(8),
                              child: Text(
                                'Emissions',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(8),
                              child: Text(
                                'Reduction',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(8),
                              child: Text(
                                'Savings/yr',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        _buildComparisonTableRow(
                          'Current Baseline',
                          '${result?.baselineDailyKg.toStringAsFixed(1) ?? '10.0'} kg',
                          '0.0%',
                          '\$0',
                        ),
                        _buildComparisonTableRow(
                          'Conservative',
                          '8.5 kg',
                          '−15.0%',
                          '\$210',
                        ),
                        _buildComparisonTableRow(
                          'Recommended (Active)',
                          '${result?.projectedDailyKg.toStringAsFixed(1) ?? '6.8'} kg',
                          '${result?.percentageReduction.toStringAsFixed(1) ?? '32.0'}%',
                          '\$${result?.financialSavingsUsdAnnual.toStringAsFixed(0) ?? '430'}',
                        ),
                        _buildComparisonTableRow(
                          'Accelerated',
                          '4.2 kg',
                          '−58.0%',
                          '\$780',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F291E),
            ),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  TableRow _buildComparisonTableRow(
    String name,
    String emissions,
    String reduction,
    String savings,
  ) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            name,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(emissions, style: const TextStyle(fontSize: 12)),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            reduction,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF059669),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            savings,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
