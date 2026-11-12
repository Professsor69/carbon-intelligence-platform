import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/colors.dart';
import '../../models/hotspot_detection_model.dart';

class HotspotDrillDownDialog extends StatelessWidget {
  final DepartmentHotspotModel hotspot;

  const HotspotDrillDownDialog({super.key, required this.hotspot});

  static void show(BuildContext context, DepartmentHotspotModel hotspot) {
    showDialog(
      context: context,
      builder: (ctx) => HotspotDrillDownDialog(hotspot: hotspot),
    );
  }

  @override
  Widget build(BuildContext context) {
    final numFmt = NumberFormat('#,##0.1');
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final dialogWidth = isMobile
        ? screenWidth * 0.94
        : (screenWidth * 0.75).clamp(500.0, 820.0);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 20,
        vertical: 24,
      ),
      child: Container(
        width: dialogWidth,
        constraints: const BoxConstraints(maxHeight: 700),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ──────────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
              decoration: BoxDecoration(
                color: hotspot.intensityBgColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: hotspot.intensityColor.withValues(alpha: 0.2),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: hotspot.intensityColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      hotspot.isTop3Hotspot
                          ? Icons.local_fire_department_rounded
                          : Icons.apartment_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            Text(
                              hotspot.department,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                              ),
                            ),
                            if (hotspot.hotspotBadge != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: hotspot.intensityColor,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  hotspot.hotspotBadge!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${hotspot.facility ?? "Corporate Site"} • Rank #${hotspot.rank} of Enterprise Departments • ${hotspot.activitiesBreakdown.length} Contributing Sources',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF6B7280),
                    ),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),

            // ── Summary KPI Strip ────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              color: const Color(0xFFF9FAFB),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildMetricPill(
                      label: 'TOTAL EMISSIONS',
                      value:
                          '${numFmt.format(hotspot.totalEmissionsTco2e)} tCO₂e',
                      color: hotspot.intensityColor,
                    ),
                    const SizedBox(width: 24),
                    _buildMetricPill(
                      label: 'ENTERPRISE SHARE',
                      value: '${hotspot.percentageOfTotal.toStringAsFixed(1)}%',
                      color: const Color(0xFF1F2937),
                    ),
                    const SizedBox(width: 24),
                    _buildMetricPill(
                      label: 'SCOPE 1 (DIRECT)',
                      value: '${numFmt.format(hotspot.scope1Tco2e)} t',
                      color: const Color(0xFF047857),
                    ),
                    const SizedBox(width: 24),
                    _buildMetricPill(
                      label: 'SCOPE 2 (ELECTRICITY)',
                      value: '${numFmt.format(hotspot.scope2Tco2e)} t',
                      color: const Color(0xFF2563EB),
                    ),
                    const SizedBox(width: 24),
                    _buildMetricPill(
                      label: 'SCOPE 3 (VALUE CHAIN)',
                      value: '${numFmt.format(hotspot.scope3Tco2e)} t',
                      color: const Color(0xFF7C3AED),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),

            // ── Activity Drill-Down Title ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.format_list_bulleted_rounded,
                        size: 18,
                        color: CIColors.forest800,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Contributing Activity Breakdown (AC-02)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'Ranked by Emission Contribution',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),

            // ── Activities List ──────────────────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Column(
                  children: [
                    if (hotspot.activitiesBreakdown.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        alignment: Alignment.center,
                        child: const Text(
                          'No individual activity records available for this department.',
                          style: TextStyle(color: Color(0xFF6B7280)),
                        ),
                      )
                    else
                      for (final act in hotspot.activitiesBreakdown) ...[
                        _buildActivityCard(act, numFmt),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
              ),
            ),

            // ── Footer ───────────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: Color(0xFFD97706),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Action recommendations are prioritized to achieve highest decarbonization ROI.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CIColors.forest800,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricPill({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF9CA3AF),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityCard(ActivityBreakdownModel act, NumberFormat numFmt) {
    Color scopeColor;
    Color scopeBg;
    if (act.scope.contains('1')) {
      scopeColor = const Color(0xFF047857);
      scopeBg = const Color(0xFFECFDF5);
    } else if (act.scope.contains('2')) {
      scopeColor = const Color(0xFF2563EB);
      scopeBg = const Color(0xFFEFF6FF);
    } else {
      scopeColor = const Color(0xFF7C3AED);
      scopeBg = const Color(0xFFF5F3FF);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  act.activityName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: scopeBg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: scopeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  act.scope,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scopeColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  act.category,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '${numFmt.format(act.emissionsTco2e)} tCO₂e',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '(${act.percentageOfDepartment.toStringAsFixed(1)}%)',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Percentage Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (act.percentageOfDepartment / 100.0).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: const Color(0xFFF3F4F6),
              valueColor: AlwaysStoppedAnimation<Color>(scopeColor),
            ),
          ),
          const SizedBox(height: 8),

          // Recommended Action
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt, size: 14, color: Color(0xFF0F766E)),
                const SizedBox(width: 6),
                const Text(
                  'Recommended Action: ',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F766E),
                  ),
                ),
                Expanded(
                  child: Text(
                    act.recommendedAction,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF334155),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
