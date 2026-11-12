import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import 'package:carbon_intelligence/features/personal/models/carbon_models.dart';

class KpiSummaryCards extends StatelessWidget {
  final TodayCarbonModel? todayCarbon;
  final BreakdownCarbonModel? breakdown;
  final int totalActivities;
  final bool isLoading;

  const KpiSummaryCards({
    super.key,
    required this.todayCarbon,
    required this.breakdown,
    required this.totalActivities,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final todayEmissions = todayCarbon?.totalEmissionsKg ?? 0.0;
    final transportEmissions = breakdown?.transportation ?? 0.0;
    final electricityEmissions = breakdown?.electricity ?? 0.0;

    return Builder(
      builder: (context) {
        final screenWidth = MediaQuery.sizeOf(context).width;
        final cards = [
          _buildKpiCard(
            title: "Today's Emissions",
            value: '${todayEmissions.toStringAsFixed(2)} kg',
            unit: 'CO₂e today',
            icon: Icons.today_outlined,
            iconColor: CIColors.forest800,
            bgColor: const Color(0xFFF0FDF4),
            badgeText: todayCarbon != null && todayCarbon!.activityCount > 0
                ? '${todayCarbon!.activityCount} logged'
                : 'No logs today',
          ),
          _buildKpiCard(
            title: 'Transportation',
            value: '${transportEmissions.toStringAsFixed(2)} kg',
            unit: 'CO₂e total',
            icon: Icons.directions_car_outlined,
            iconColor: const Color(0xFF2563EB),
            bgColor: const Color(0xFFEFF6FF),
            badgeText: breakdown != null && breakdown!.total > 0
                ? '${breakdown!.percentages["transportation"]?.toStringAsFixed(0) ?? 0}%'
                : '0%',
          ),
          _buildKpiCard(
            title: 'Household Power',
            value: '${electricityEmissions.toStringAsFixed(2)} kg',
            unit: 'CO₂e total',
            icon: Icons.bolt_outlined,
            iconColor: const Color(0xFFD97706),
            bgColor: const Color(0xFFFFFBEB),
            badgeText: breakdown != null && breakdown!.total > 0
                ? '${breakdown!.percentages["electricity"]?.toStringAsFixed(0) ?? 0}%'
                : '0%',
          ),
          _buildKpiCard(
            title: 'Recorded Entries',
            value: '$totalActivities',
            unit: 'activities logged',
            icon: Icons.fact_check_outlined,
            iconColor: const Color(0xFF059669),
            bgColor: const Color(0xFFECFDF5),
            badgeText: 'Active ledger',
          ),
        ];

        if (screenWidth < 640) {
          // Mobile: Vertical stack
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: cards
                .map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: CISpacing.sm),
                    child: c,
                  ),
                )
                .toList(),
          );
        }

        if (screenWidth < 1100) {
          // Tablet: 2x2 Grid
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: CISpacing.sm),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: CISpacing.sm),
              Row(
                children: [
                  Expanded(child: cards[2]),
                  const SizedBox(width: CISpacing.sm),
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          );
        }

        // Desktop: 4 cards in a row
        return Row(
          children: cards
              .map(
                (c) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: c,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String badgeText,
  }) {
    return CICard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: CITypography.bodyMuted.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: CIColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(CISpacing.radiusSm),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: CIColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  unit,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    color: CIColors.textSecondary.withValues(alpha: 0.8),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: CIColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: CIColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
