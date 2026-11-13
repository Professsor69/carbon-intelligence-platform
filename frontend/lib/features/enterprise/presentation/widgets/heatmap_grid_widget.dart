import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/hotspot_detection_model.dart';
import 'hotspot_drilldown_dialog.dart';

class HeatmapGridWidget extends StatelessWidget {
  final List<DepartmentHotspotModel> departments;
  final ValueChanged<DepartmentHotspotModel>? onSelectHotspot;

  const HeatmapGridWidget({
    super.key,
    required this.departments,
    this.onSelectHotspot,
  });

  @override
  Widget build(BuildContext context) {
    if (departments.isEmpty) {
      return Container(
        height: 220,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Text(
          'No department data available. Please upload a CSV or load sample data.',
          style: TextStyle(color: Color(0xFF6B7280)),
        ),
      );
    }

    final numFmt = NumberFormat('#,##0.1');

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // Desktop: 3 to 4 columns; Tablet: 2 columns; Mobile: 1 column
        final crossAxisCount = width > 1100
            ? 4
            : (width > 1024 ? 3 : (width >= 600 ? 2 : 1));
        final childAspectRatio = width >= 600 ? 1.65 : 1.45;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Heatmap Legend & Summary ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      const Icon(
                        Icons.grid_view_rounded,
                        size: 16,
                        color: Color(0xFF111827),
                      ),
                      Text(
                        'Department Emission Intensity Matrix (${departments.length} Analyzed)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      const Text(
                        'Intensity:',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      _buildLegendItem(
                        'Low (<15%)',
                        const Color(0xFF059669),
                        const Color(0xFFECFDF5),
                      ),
                      _buildLegendItem(
                        'Medium (15-40%)',
                        const Color(0xFFD97706),
                        const Color(0xFFFEFCE8),
                      ),
                      _buildLegendItem(
                        'High (40-70%)',
                        const Color(0xFFEA580C),
                        const Color(0xFFFFF7ED),
                      ),
                      _buildLegendItem(
                        'Hotspot (≥70%)',
                        const Color(0xFFDC2626),
                        const Color(0xFFFEF2F2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Grid of Department Heatmap Cells ─────────────────────────────────
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: departments.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: childAspectRatio,
              ),
              itemBuilder: (context, index) {
                final d = departments[index];
                return _HeatmapCell(
                  hotspot: d,
                  numFmt: numFmt,
                  onTap: () {
                    if (onSelectHotspot != null) {
                      onSelectHotspot!(d);
                    } else {
                      HotspotDrillDownDialog.show(context, d);
                    }
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildLegendItem(String label, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _HeatmapCell extends StatefulWidget {
  final DepartmentHotspotModel hotspot;
  final NumberFormat numFmt;
  final VoidCallback onTap;

  const _HeatmapCell({
    required this.hotspot,
    required this.numFmt,
    required this.onTap,
  });

  @override
  State<_HeatmapCell> createState() => _HeatmapCellState();
}

class _HeatmapCellState extends State<_HeatmapCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.hotspot;
    final isTop3 = d.isTop3Hotspot;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _isHovered
                ? d.intensityBgColor
                : (isTop3
                      ? d.intensityBgColor.withValues(alpha: 0.8)
                      : Colors.white),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isTop3
                  ? d.intensityColor
                  : (_isHovered ? d.intensityColor : const Color(0xFFE5E7EB)),
              width: isTop3 ? 1.8 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isTop3
                    ? d.intensityColor.withValues(alpha: 0.18)
                    : (_isHovered
                          ? const Color(0x12000000)
                          : const Color(0x06000000)),
                blurRadius: _isHovered ? 8 : (isTop3 ? 6 : 2),
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Row: Rank & Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isTop3
                          ? d.intensityColor
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '#${d.rank}',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isTop3 ? Colors.white : const Color(0xFF374151),
                      ),
                    ),
                  ),
                  if (d.hotspotBadge != null)
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: d.intensityColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          d.hotspotBadge!.split('(').first.trim(),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: d.intensityColor,
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      '${d.activityCount} acts',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                ],
              ),

              // Middle: Department Name & Facility
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    d.department,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                      height: 1.2,
                    ),
                  ),
                  if (d.facility != null && d.facility!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      d.facility!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ],
              ),

              // Bottom: Emissions & %
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${widget.numFmt.format(d.totalEmissionsTco2e)} t',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: d.intensityColor,
                          ),
                        ),
                        Text(
                          '${d.percentageOfTotal.toStringAsFixed(1)}% of total',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Drill-down',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: d.intensityColor,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 9,
                        color: d.intensityColor,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
