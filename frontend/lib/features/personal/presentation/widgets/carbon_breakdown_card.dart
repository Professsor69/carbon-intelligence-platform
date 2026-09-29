import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import 'package:carbon_intelligence/features/personal/models/carbon_models.dart';

class CarbonBreakdownCard extends StatelessWidget {
  final BreakdownCarbonModel? breakdown;
  final bool isLoading;

  const CarbonBreakdownCard({
    super.key,
    required this.breakdown,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final total = breakdown?.total ?? 0.0;
    final transport = breakdown?.transportation ?? 0.0;
    final electricity = breakdown?.electricity ?? 0.0;

    final transportPct = breakdown?.percentages['transportation'] ?? 0.0;
    final electricityPct = breakdown?.percentages['electricity'] ?? 0.0;

    return CICard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Category Breakdown',
                style: CITypography.h3.copyWith(fontSize: 16),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${total.toStringAsFixed(1)} kg CO₂e',
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: CIColors.forest800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Horizontal Split Stacked Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 12,
              width: double.infinity,
              child: total == 0
                  ? Container(color: CIColors.surfaceSubtle)
                  : Row(
                      children: [
                        if (transportPct > 0)
                          Expanded(
                            flex: (transportPct * 10).toInt().clamp(1, 1000),
                            child: Container(color: const Color(0xFF1B3826)),
                          ),
                        if (electricityPct > 0)
                          Expanded(
                            flex: (electricityPct * 10).toInt().clamp(1, 1000),
                            child: Container(color: const Color(0xFF3F7554)),
                          ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 18),

          // Itemized Categories
          _buildCategoryRow(
            icon: Icons.directions_car_outlined,
            iconColor: CIColors.forest800,
            bgColor: const Color(0xFFF0FDF4),
            title: 'Transportation',
            subtitle: 'Vehicular travel, commute & public transit',
            amountKg: transport,
            percentage: transportPct,
          ),

          const Divider(color: CIColors.borderLight, height: 24),

          _buildCategoryRow(
            icon: Icons.bolt_outlined,
            iconColor: const Color(0xFF3F7554),
            bgColor: const Color(0xFFE8F5E9),
            title: 'Household Electricity',
            subtitle: 'Grid power & residential utility consumption',
            amountKg: electricity,
            percentage: electricityPct,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required double amountKg,
    required double percentage,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(CISpacing.radiusSm),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: CIColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: CIColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${amountKg.toStringAsFixed(2)} kg',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: CIColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: CIColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${percentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: CIColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
