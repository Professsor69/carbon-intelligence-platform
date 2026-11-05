import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import 'package:carbon_intelligence/features/personal/models/carbon_models.dart';

class HistoricalChartCard extends StatefulWidget {
  final HistoryCarbonModel? history;
  final int selectedDays;
  final ValueChanged<int> onDaysChanged;
  final bool isLoading;

  const HistoricalChartCard({
    super.key,
    required this.history,
    required this.selectedDays,
    required this.onDaysChanged,
    this.isLoading = false,
  });

  @override
  State<HistoricalChartCard> createState() => _HistoricalChartCardState();
}

class _HistoricalChartCardState extends State<HistoricalChartCard> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final data = widget.history?.data ?? [];
    final totalKg = widget.history?.totalEmissionsKg ?? 0.0;
    final hasData = data.any((d) => d.emissionsKg > 0);

    return CICard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Title & Range Switcher
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emissions Trend',
                      style: CITypography.h3.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.selectedDays == 365
                          ? 'Total ${totalKg.toStringAsFixed(2)} kg CO₂e over past 12 months'
                          : 'Total ${totalKg.toStringAsFixed(2)} kg CO₂e in past ${widget.selectedDays} days',
                      style: CITypography.subtitle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // 7D / 30D / 12M Toggle Pill (compact)
              Container(
                decoration: BoxDecoration(
                  color: CIColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(CISpacing.radiusSm),
                  border: Border.all(color: CIColors.borderLight, width: 1),
                ),
                padding: const EdgeInsets.all(2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildPillButton('7 Days', 7),
                    _buildPillButton('30 Days', 30),
                    _buildPillButton('12 Months', 365),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Chart Canvas or Empty State
          if (widget.isLoading)
            const SizedBox(
              height: 220,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(CIColors.forest800),
                ),
              ),
            )
          else if (!hasData && data.isEmpty)
            _buildEmptyChartState()
          else
            SizedBox(
              height: 220,
              width: double.infinity,
              child: MouseRegion(
                onExit: (_) => setState(() => _hoveredIndex = null),
                child: CustomPaint(
                  painter: _HistoricalChartPainter(
                    data: data,
                    hoveredIndex: _hoveredIndex,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return GestureDetector(
                        onPanUpdate: (details) => _handleInteraction(details.localPosition, constraints.maxWidth, data.length),
                        onTapDown: (details) => _handleInteraction(details.localPosition, constraints.maxWidth, data.length),
                        child: Container(color: Colors.transparent),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _handleInteraction(Offset localPosition, double totalWidth, int count) {
    if (count == 0) return;
    final step = totalWidth / count;
    final idx = (localPosition.dx / step).floor().clamp(0, count - 1);
    setState(() {
      _hoveredIndex = idx;
    });
  }

  Widget _buildPillButton(String label, int days) {
    final isSelected = widget.selectedDays == days;
    return GestureDetector(
      onTap: () => widget.onDaysChanged(days),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? CIColors.surfaceWhite : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? CIColors.forest800 : CIColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyChartState() {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        color: CIColors.surfaceOffWhite,
        borderRadius: BorderRadius.circular(CISpacing.radiusMd),
        border: Border.all(color: CIColors.borderLight, width: 1),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart, size: 36, color: CIColors.textMuted.withValues(alpha: 0.6)),
            const SizedBox(height: 8),
            Text(
              'No emissions logged in this time window',
              style: CITypography.bodyMuted.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              'Add your first transportation or electricity activity to visualize trends.',
              style: CITypography.subtitle.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoricalChartPainter extends CustomPainter {
  final List<HistoryDataPointModel> data;
  final int? hoveredIndex;

  _HistoricalChartPainter({
    required this.data,
    this.hoveredIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const leftPadding = 36.0;
    const bottomPadding = 28.0;
    const topPadding = 16.0;

    final chartWidth = size.width - leftPadding;
    final chartHeight = size.height - bottomPadding - topPadding;

    final maxVal = data.fold<double>(0.0, (prev, d) => math.max(prev, d.emissionsKg));
    final ceiling = maxVal == 0 ? 5.0 : (maxVal * 1.25);

    // 1. Draw Grid Lines & Y-axis labels
    final gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;

    const gridSteps = 4;
    for (int i = 0; i <= gridSteps; i++) {
      final y = topPadding + (chartHeight / gridSteps) * (gridSteps - i);
      canvas.drawLine(Offset(leftPadding, y), Offset(size.width, y), gridPaint);

      final val = (ceiling / gridSteps) * i;
      final textSpan = TextSpan(
        text: val.toStringAsFixed(1),
        style: const TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(leftPadding - textPainter.width - 6, y - 6));
    }

    // 2. Compute Points
    final points = <Offset>[];
    final stepX = chartWidth / (data.length > 1 ? (data.length - 1) : 1);

    for (int i = 0; i < data.length; i++) {
      final x = leftPadding + (i * stepX);
      final ratio = (data[i].emissionsKg / ceiling).clamp(0.0, 1.0);
      final y = topPadding + chartHeight - (ratio * chartHeight);
      points.add(Offset(x, y));
    }

    if (points.isNotEmpty) {
      // 3. Draw Gradient Area
      final areaPath = Path()..moveTo(points.first.dx, topPadding + chartHeight);
      for (final p in points) {
        areaPath.lineTo(p.dx, p.dy);
      }
      areaPath.lineTo(points.last.dx, topPadding + chartHeight);
      areaPath.close();

      final areaPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x331B3826),
            Color(0x051B3826),
          ],
        ).createShader(Rect.fromLTWH(leftPadding, topPadding, chartWidth, chartHeight));
      canvas.drawPath(areaPath, areaPaint);

      // 4. Draw Line
      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }

      final linePaint = Paint()
        ..color = CIColors.forest800
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(linePath, linePaint);

      // 5. Draw Points / Dots
      final dotPaint = Paint()..color = CIColors.forest800;
      final dotFillPaint = Paint()..color = Colors.white;

      for (int i = 0; i < points.length; i++) {
        // Show dots if sparse or hovered
        final isHovered = hoveredIndex == i;
        if (data.length <= 10 || isHovered) {
          final radius = isHovered ? 5.0 : 3.0;
          canvas.drawCircle(points[i], radius, dotPaint);
          canvas.drawCircle(points[i], radius - 1.5, dotFillPaint);
        }
      }

      // 6. Draw X-axis Date Labels (sampled so they don't crowd)
      final labelInterval = data.length > 15 ? 5 : (data.length > 7 ? 2 : 1);
      for (int i = 0; i < data.length; i += labelInterval) {
        final parts = data[i].date.split('-');
        final monthDay = parts.length == 3 ? '${parts[1]}/${parts[2]}' : data[i].date;

        final labelSpan = TextSpan(
          text: monthDay,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 10,
            fontWeight: FontWeight.w400,
          ),
        );
        final labelPainter = TextPainter(
          text: labelSpan,
          textDirection: TextDirection.ltr,
        )..layout();
        final x = points[i].dx - (labelPainter.width / 2);
        labelPainter.paint(canvas, Offset(x, topPadding + chartHeight + 8));
      }

      // 7. Tooltip on Hover
      if (hoveredIndex != null && hoveredIndex! < points.length) {
        final p = points[hoveredIndex!];
        final item = data[hoveredIndex!];

        // Draw vertical highlight line
        final highlightPaint = Paint()
          ..color = const Color(0xFF94A3B8).withValues(alpha: 0.5)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(p.dx, topPadding),
          Offset(p.dx, topPadding + chartHeight),
          highlightPaint,
        );

        // Tooltip bubble
        final tooltipText = '${item.date}\n${item.emissionsKg.toStringAsFixed(2)} kg CO₂e';
        final tipSpan = TextSpan(
          text: tooltipText,
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
        );
        final tipPainter = TextPainter(
          text: tipSpan,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout();

        final tipWidth = tipPainter.width + 16;
        final tipHeight = tipPainter.height + 10;
        var tipX = p.dx - (tipWidth / 2);
        var tipY = p.dy - tipHeight - 8;

        if (tipX < leftPadding) tipX = leftPadding;
        if (tipX + tipWidth > size.width) tipX = size.width - tipWidth;
        if (tipY < 0) tipY = p.dy + 8;

        final tipRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(tipX, tipY, tipWidth, tipHeight),
          const Radius.circular(6),
        );

        canvas.drawRRect(tipRRect, Paint()..color = const Color(0xFF1E293B));
        tipPainter.paint(canvas, Offset(tipX + 8, tipY + 5));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HistoricalChartPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.hoveredIndex != hoveredIndex;
  }
}
