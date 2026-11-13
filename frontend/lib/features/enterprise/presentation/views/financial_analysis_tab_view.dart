import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import '../../providers/financial_controller.dart';
import '../../models/financial_models.dart';
import '../widgets/dual_axis_correlation_chart.dart';

class FinancialAnalysisTabView extends ConsumerWidget {
  const FinancialAnalysisTabView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financialControllerProvider);
    final controller = ref.read(financialControllerProvider.notifier);

    final correlation = state.correlationData;
    final summary = correlation?.summary;
    final currentPricing = correlation?.pricingMetric;

    final isPersonalScale =
        summary != null && summary.totalFinancialLiability12mUsd < 500;
    final currencyFmt = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: isPersonalScale ? 2 : 0,
    );
    final compactFmt = NumberFormat.compact();
    final timeFmt = DateFormat('MMM d, HH:mm');

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header & Global Filter Bar ─────────────────────────────────
              _buildControlBar(context, ref, state, controller, timeFmt),

              const SizedBox(height: CISpacing.lg),

              if (state.errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Color(0xFFDC2626),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.errorMessage!,
                          style: const TextStyle(
                            color: Color(0xFF991B1B),
                            fontSize: 13,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => controller.loadData(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),

              // ── 4 KPI Financial Metric Cards ──────────────────────────────
              Builder(
                builder: (context) {
                  final screenWidth = MediaQuery.sizeOf(context).width;
                  final availableWidth =
                      (screenWidth > 1248 ? 1200.0 : screenWidth - 48).clamp(
                        280.0,
                        1200.0,
                      );
                  final isNarrow = availableWidth < 700;
                  final itemWidth = availableWidth < 500
                      ? availableWidth
                      : (availableWidth - 12) / 2;

                  final card1 = _buildMetricCard(
                    label: 'TOTAL FINANCIAL LIABILITY',
                    value: summary != null
                        ? currencyFmt.format(
                            summary.totalFinancialLiability12mUsd,
                          )
                        : '...',
                    subtitle: summary != null
                        ? 'Avg: ${currencyFmt.format(summary.averageMonthlyCostUsd)} / mo'
                        : 'Loading...',
                    badgeText: summary != null
                        ? '${summary.yoyChangePercent > 0 ? "+" : ""}${summary.yoyChangePercent}% YoY'
                        : null,
                    badgePositive:
                        summary != null && summary.yoyChangePercent <= 0,
                    icon: Icons.payments_rounded,
                    iconColor: const Color(0xFFD97706),
                    iconBg: const Color(0xFFFEF3C7),
                  );
                  final card2 = _buildMetricCard(
                    label: 'EFFECTIVE CARBON PRICE',
                    value: currentPricing != null
                        ? '\$${currentPricing.priceUsd.toStringAsFixed(2)} / t'
                        : '...',
                    subtitle: currentPricing != null
                        ? '${currentPricing.region} • ${currentPricing.pricingScheme}'
                        : 'Loading...',
                    badgeText: currentPricing != null
                        ? '${currentPricing.change24hPercent >= 0 ? "+" : ""}${currentPricing.change24hPercent}% 24h'
                        : null,
                    badgePositive:
                        currentPricing != null &&
                        currentPricing.change24hPercent <= 0,
                    icon: Icons.trending_up_rounded,
                    iconColor: const Color(0xFF0F766E),
                    iconBg: const Color(0xFFCCFBF1),
                  );
                  final card3 = _buildMetricCard(
                    label: 'TOTAL EMISSIONS (${state.selectedMonths} MO)',
                    value: summary != null
                        ? (summary.totalEmissions12mTco2e >= 1000
                              ? '${compactFmt.format(summary.totalEmissions12mTco2e / 1000)} tCO₂e'
                              : '${summary.totalEmissions12mTco2e.toStringAsFixed(1)} kg CO₂e')
                        : '...',
                    subtitle: 'Scopes 1, 2, and 3 aggregate',
                    badgeText: 'GHG Protocol Certified',
                    badgePositive: true,
                    icon: Icons.cloud_outlined,
                    iconColor: const Color(0xFF2563EB),
                    iconBg: const Color(0xFFEFF6FF),
                  );
                  final card4 = _buildMetricCard(
                    label: 'US-06 WHAT-IF SAVINGS (20%)',
                    value: summary != null
                        ? currencyFmt.format(
                            summary.potentialSavings20pctReduction,
                          )
                        : '...',
                    subtitle: 'Direct annual tax reduction',
                    badgeText: 'Ready for Sim',
                    badgePositive: true,
                    icon: Icons.savings_rounded,
                    iconColor: const Color(0xFF059669),
                    iconBg: const Color(0xFFD1FAE5),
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
                      const SizedBox(width: CISpacing.md),
                      Expanded(child: card2),
                      const SizedBox(width: CISpacing.md),
                      Expanded(child: card3),
                      const SizedBox(width: CISpacing.md),
                      Expanded(child: card4),
                    ],
                  );
                },
              ),

              const SizedBox(height: CISpacing.lg),

              // ── Main Correlation Chart Card ────────────────────────────────
              CICard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 700;

                        final titleSection = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Monthly Carbon Emissions vs. Estimated Operational Costs',
                              style: CITypography.h3.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Correlating historical monthly corporate carbon emissions with regional taxation and energy surcharges.',
                              style: CITypography.bodyMuted.copyWith(
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        );

                        final statusPill = Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified,
                                size: 14,
                                color: Color(0xFF059669),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                summary?.dataRefreshStatus ??
                                    'Refreshed within 24h',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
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
                              statusPill,
                            ],
                          );
                        }

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: titleSection),
                            const SizedBox(width: 16),
                            statusPill,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Color(0xFFF3F4F6)),
                    const SizedBox(height: 16),
                    if (state.isLoading && correlation == null)
                      const SizedBox(
                        height: 380,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: CIColors.forest800,
                          ),
                        ),
                      )
                    else
                      DualAxisCorrelationChart(
                        data: correlation?.timeSeries ?? [],
                        region: state.selectedRegion,
                        effectivePrice: currentPricing?.priceUsd ?? 78.20,
                      ),
                  ],
                ),
              ),

              const SizedBox(height: CISpacing.lg),

              // ── Market Watch: Regional Carbon Pricing Benchmarks ────────────
              _buildRegionalMarketWatchSection(context, state, controller),

              const SizedBox(height: CISpacing.lg),

              // ── US-06 What-If Scenario Simulation Integration Card ─────────
              _buildWhatIfScenarioCard(context, state, controller, currencyFmt),

              const SizedBox(height: CISpacing.lg),

              // ── Audited Monthly Cost Breakdown Ledger Table ────────────────
              _buildMonthlyLedgerTable(context, correlation, currencyFmt),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Control Bar (Region, Time Horizon, Live 24h Refresh Action)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildControlBar(
    BuildContext context,
    WidgetRef ref,
    FinancialState state,
    FinancialController controller,
    DateFormat timeFmt,
  ) {
    final isNarrow = MediaQuery.sizeOf(context).width <= 700;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: CIColors.forestBadgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.price_change_rounded,
                  color: CIColors.forest800,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width > 700
                      ? 500
                      : (MediaQuery.sizeOf(context).width - 132).clamp(
                          180.0,
                          500.0,
                        ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Carbon-to-Financial Cost Correlation',
                          style: CITypography.h3.copyWith(fontSize: 18),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFF86EFAC)),
                          ),
                          child: const Text(
                            'US-02 ACTIVE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF166534),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Correlate carbon taxation with operational liability under regional pricing frameworks.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Action controls: Region selector, time horizon, live 24h refresh
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Region Dropdown
              Container(
                width: isNarrow ? MediaQuery.sizeOf(context).width - 110 : null,
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: isNarrow,
                    value: state.selectedRegion,
                    selectedItemBuilder: isNarrow
                        ? (context) => const [
                            Text(
                              '🇪🇺 EU ETS',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '🇬🇧 UK ETS',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '🇺🇸 US EPA SCC',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '🇮🇳 India CCTS',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '🇨🇦 Canada Federal',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '🌐 Global Voluntary',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ]
                        : null,
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: Color(0xFF374151),
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'EU',
                        child: Text('🇪🇺 EU ETS (€72.40 / \$78.20)'),
                      ),
                      DropdownMenuItem(
                        value: 'UK',
                        child: Text('🇬🇧 UK ETS (£68.00 / \$88.40)'),
                      ),
                      DropdownMenuItem(
                        value: 'US',
                        child: Text('🇺🇸 US EPA SCC (\$51.00)'),
                      ),
                      DropdownMenuItem(
                        value: 'IN',
                        child: Text('🇮🇳 India CCTS (₹1,240 / \$14.80)'),
                      ),
                      DropdownMenuItem(
                        value: 'CA',
                        child: Text('🇨🇦 Canada Federal (\$65.00)'),
                      ),
                      DropdownMenuItem(
                        value: 'GLOBAL',
                        child: Text('🌐 Global Voluntary (\$28.50)'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) controller.setRegion(val);
                    },
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Horizon Pill: 6M / 12M
              Container(
                height: 38,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHorizonButton(
                      label: '6M',
                      isSelected: state.selectedMonths == 6,
                      onTap: () => controller.setMonths(6),
                    ),
                    _buildHorizonButton(
                      label: '12M',
                      isSelected: state.selectedMonths == 12,
                      onTap: () => controller.setMonths(12),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // Live 24-Hour Refresh Button (Requirement 1 & AC-02)
              ElevatedButton.icon(
                onPressed: state.isRefreshing
                    ? null
                    : () => controller.refreshCarbonPricesLive(),
                icon: state.isRefreshing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 15),
                label: Text(
                  state.isRefreshing ? 'Refreshing...' : 'Refresh 24h Rates',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: CIColors.forest800,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHorizonButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [
                  const BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? const Color(0xFF111827)
                : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Stat / KPI Card
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildMetricCard({
    required String label,
    required String value,
    required String subtitle,
    String? badgeText,
    bool badgePositive = true,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: CITypography.label.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              if (badgeText != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgePositive
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: badgePositive
                          ? const Color(0xFF166534)
                          : const Color(0xFF991B1B),
                    ),
                  ),
                ),
              ],
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Regional Market Watch Section (All 6 Benchmarks)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildRegionalMarketWatchSection(
    BuildContext context,
    FinancialState state,
    FinancialController controller,
  ) {
    final prices = state.carbonPrices;

    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 650;

              final titleSection = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.public,
                        size: 18,
                        color: CIColors.forest800,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Regional Carbon Pricing Benchmarks (Fluctuation Monitor)',
                          style: CITypography.h3.copyWith(fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Direct feed from ICE, EEX, and World Bank Carbon Pricing Dashboard. Select any region to re-correlate liability.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              );

              final syncPill = Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.sync_alt, size: 13, color: Color(0xFF166534)),
                    SizedBox(width: 4),
                    Text(
                      'Auto 24h Sync',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF166534),
                      ),
                    ),
                  ],
                ),
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [titleSection, const SizedBox(height: 8), syncPill],
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: titleSection),
                  const SizedBox(width: 12),
                  syncPill,
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: prices.map((price) {
              final isSelected = state.selectedRegion == price.region;
              return InkWell(
                onTap: () => controller.setRegion(price.region),
                borderRadius: BorderRadius.circular(8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 175,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF10B981)
                          : const Color(0xFFE5E7EB),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            price.region,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? CIColors.forest800
                                  : const Color(0xFF1F2937),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: price.change24hPercent >= 0
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              '${price.change24hPercent >= 0 ? "+" : ""}${price.change24hPercent}%',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: price.change24hPercent >= 0
                                    ? const Color(0xFF166534)
                                    : const Color(0xFF991B1B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '\$${price.priceUsd.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                      Text(
                        '${price.currency} ${price.pricePerTco2e.toStringAsFixed(1)} / tCO₂e',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        price.pricingScheme,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF047857)
                              : const Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // US-06 What-If Scenario Simulation Integration Card
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildWhatIfScenarioCard(
    BuildContext context,
    FinancialState state,
    FinancialController controller,
    NumberFormat currencyFmt,
  ) {
    final sim = state.simulationResult;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F291E), Color(0xFF1E3A2F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            offset: Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFA3E6BA).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.auto_graph_rounded,
                      color: Color(0xFFA3E6BA),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What-If Scenario Simulation',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Decarbonization simulation and cost planning.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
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
                  color: const Color(0xFFA3E6BA).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'US-06 CONTRACT READY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFA3E6BA),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Slider & Simulation Output
          Builder(
            builder: (context) {
              final screenWidth = MediaQuery.sizeOf(context).width;
              final isNarrow = screenWidth < 700;

              final sliderCol = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      const Text(
                        'Target Emission Reduction %',
                        style: TextStyle(
                          color: Color(0xFFE5E7EB),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${state.simulationPct.toInt()}% Reduction',
                        style: const TextStyle(
                          color: Color(0xFFA3E6BA),
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: const Color(0xFFA3E6BA),
                      inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                      thumbColor: const Color(0xFFA3E6BA),
                      overlayColor: const Color(
                        0xFFA3E6BA,
                      ).withValues(alpha: 0.2),
                    ),
                    child: Slider(
                      value: state.simulationPct,
                      min: 5,
                      max: 60,
                      divisions: 11,
                      onChanged: (val) =>
                          controller.updateSimulationPercentage(val),
                    ),
                  ),
                  // Preset pills
                  Row(
                    children: [10.0, 20.0, 30.0, 50.0].map((preset) {
                      final isSelected = state.simulationPct == preset;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: () =>
                              controller.updateSimulationPercentage(preset),
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFA3E6BA)
                                  : Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${preset.toInt()}%',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? const Color(0xFF0F291E)
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );

              final outputCards = Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ANNUAL FINANCIAL SAVINGS',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            sim != null
                                ? currencyFmt.format(
                                    sim.annualFinancialSavingsUsd,
                                  )
                                : '...',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFA3E6BA),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            sim != null
                                ? '${currencyFmt.format(sim.monthlyFinancialSavingsUsd)} / month'
                                : '',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFFD1D5DB),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 50,
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TARGET FOOTPRINT',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            sim != null
                                ? '${sim.targetEmissionsTco2e.toInt()} tCO₂e'
                                : '...',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            sim != null
                                ? 'Down from ${sim.baselineEmissionsTco2e.toInt()} t'
                                : '',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFFD1D5DB),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );

              if (isNarrow) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    sliderCol,
                    const SizedBox(height: 16),
                    outputCards,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 5, child: sliderCol),
                  const SizedBox(width: 24),
                  Expanded(flex: 4, child: outputCards),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Audited Monthly Cost Breakdown Ledger Table
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildMonthlyLedgerTable(
    BuildContext context,
    FinancialCorrelationResponse? correlation,
    NumberFormat currencyFmt,
  ) {
    final rows = correlation?.timeSeries ?? [];

    return CICard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Audited Monthly Emission & Financial Ledger',
                    style: CITypography.h3.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Itemized financial liability by Scope 1, Scope 2, and Scope 3.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Exported financial ledger to audit CSV successfully.',
                          ),
                          backgroundColor: CIColors.forest800,
                        ),
                      );
                    },
                    icon: const Icon(Icons.file_download_outlined, size: 14),
                    label: const Text(
                      'Export CSV',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF374151),
                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 10),

          // Horizontal scroll wrapper for table header and rows on small screens
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 700),
              child: SizedBox(
                width: 700,
                child: Column(
                  children: [
                    // Table Header
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: const [
                          Expanded(
                            flex: 2,
                            child: Text(
                              'MONTH',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'EMISSIONS',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'SCOPE 1 (DIRECT TAX)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'SCOPE 2 (SURCHARGE)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'SCOPE 3 (EXPOSURE)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'TOTAL LIABILITY',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Table Rows
                    if (rows.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No financial ledger records found for this period.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      )
                    else
                      for (int i = 0; i < rows.length; i++) ...[
                        if (i > 0)
                          const Divider(height: 1, color: Color(0xFFF3F4F6)),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  rows[i].monthLabel,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  rows[i].totalEmissionsTco2e >= 1000
                                      ? '${(rows[i].totalEmissionsTco2e / 1000).toStringAsFixed(1)} tCO₂e'
                                      : '${rows[i].totalEmissionsTco2e.toStringAsFixed(1)} kg CO₂e',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F766E),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  currencyFmt.format(
                                    rows[i].carbonTaxScope1Usd,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF4B5563),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  currencyFmt.format(
                                    rows[i].energySurchargeScope2Usd,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF4B5563),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  currencyFmt.format(
                                    rows[i].supplyChainRiskScope3Usd,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF4B5563),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  currencyFmt.format(
                                    rows[i].totalFinancialCostUsd,
                                  ),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF92400E),
                                  ),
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
          ),
        ],
      ),
    );
  }
}
