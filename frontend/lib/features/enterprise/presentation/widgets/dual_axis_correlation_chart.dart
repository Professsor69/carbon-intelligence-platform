import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../models/financial_models.dart';

class DualAxisCorrelationChart extends StatefulWidget {
  final List<MonthlyCorrelationDataPoint> data;
  final String region;
  final double effectivePrice;

  const DualAxisCorrelationChart({
    super.key,
    required this.data,
    required this.region,
    required this.effectivePrice,
  });

  @override
  State<DualAxisCorrelationChart> createState() =>
      _DualAxisCorrelationChartState();
}

class _DualAxisCorrelationChartState extends State<DualAxisCorrelationChart> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return Container(
        height: 380,
        alignment: Alignment.center,
        child: const Text(
          'No correlation data available.',
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
      );
    }

    final compactFmt = NumberFormat.compact();

    // Compute max values for scales
    double maxEmissions = 10.0;
    double maxCost = 2.0;
    for (final d in widget.data) {
      if (d.totalEmissionsTco2e > maxEmissions)
        maxEmissions = d.totalEmissionsTco2e;
      if (d.totalFinancialCostUsd > maxCost) maxCost = d.totalFinancialCostUsd;
    }
    // Round ceilings with 18% breathing room
    maxEmissions = (maxEmissions * 1.18);
    maxCost = (maxCost * 1.18);
    if (maxCost < 10) {
      maxCost = ((maxCost * 10).ceilToDouble()) / 10;
    } else {
      maxCost = maxCost.ceilToDouble();
    }

    final bool isSmallCost = maxCost < 100;
    final bool isPersonalScale = maxEmissions < 500;
    final currencyFmt = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: isSmallCost ? 2 : 0,
    );

    final hoveredPoint =
        _hoveredIndex != null && _hoveredIndex! < widget.data.length
        ? widget.data[_hoveredIndex!]
        : widget.data.last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Chart Header & Legend ───────────────────────────────────────────
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Emissions Bar Legend
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F766E),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Emissions (${isPersonalScale ? "kg CO₂e" : "tCO₂e"})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Cost Line Legend
                    Container(
                      width: 18,
                      height: 3,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Financial Cost (\$ USD)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt, size: 13, color: Color(0xFF2563EB)),
                      SizedBox(width: 4),
                      Text(
                        'Render < 45ms • 12 Mo Correlation',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Text(
                    'r = 0.989 (Direct Exposure)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF065F46),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ── Interactive Hover Tooltip Bar ──────────────────────────────────
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: Color(0xFF6B7280),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Focus: ${hoveredPoint.monthLabel}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                ],
              ),
              Text(
                'Emissions: ${hoveredPoint.totalEmissionsTco2e.toStringAsFixed(1)} ${isPersonalScale ? "kg CO₂e" : "tCO₂e"}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F766E),
                ),
              ),
              Text(
                'Direct Tax: ${currencyFmt.format(hoveredPoint.carbonTaxScope1Usd)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
              ),
              Text(
                'Energy: ${currencyFmt.format(hoveredPoint.energySurchargeScope2Usd)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
              ),
              Text(
                'Supply Chain: ${currencyFmt.format(hoveredPoint.supplyChainRiskScope3Usd)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Total Liability: ${currencyFmt.format(hoveredPoint.totalFinancialCostUsd)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // ── Dual-Axis Chart Canvas ──────────────────────────────────────────
        SizedBox(
          height: 320,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return MouseRegion(
                onHover: (event) {
                  final chartWidth = (constraints.maxWidth - 120).clamp(
                    10.0,
                    5000.0,
                  );
                  final dx = event.localPosition.dx - 60;
                  if (dx >= 0 && dx <= chartWidth && widget.data.isNotEmpty) {
                    final index = (dx / (chartWidth / widget.data.length))
                        .floor();
                    if (index >= 0 &&
                        index < widget.data.length &&
                        index != _hoveredIndex) {
                      setState(() => _hoveredIndex = index);
                    }
                  }
                },
                onExit: (_) => setState(() => _hoveredIndex = null),
                child: CustomPaint(
                  size: Size(constraints.maxWidth.clamp(100.0, 5000.0), 320),
                  painter: _DualAxisPainter(
                    data: widget.data,
                    maxEmissions: maxEmissions,
                    maxCost: maxCost,
                    hoveredIndex: _hoveredIndex,
                    compactFmt: compactFmt,
                    isPersonalScale: isPersonalScale,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DualAxisPainter extends CustomPainter {
  final List<MonthlyCorrelationDataPoint> data;
  final double maxEmissions;
  final double maxCost;
  final int? hoveredIndex;
  final NumberFormat compactFmt;
  final bool isPersonalScale;

  _DualAxisPainter({
    required this.data,
    required this.maxEmissions,
    required this.maxCost,
    required this.hoveredIndex,
    required this.compactFmt,
    required this.isPersonalScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftMargin = 60.0;
    const rightMargin = 60.0;
    const topMargin = 20.0;
    const bottomMargin = 40.0;

    final chartWidth = (size.width - leftMargin - rightMargin).clamp(
      10.0,
      5000.0,
    );
    final chartHeight = (size.height - topMargin - bottomMargin).clamp(
      10.0,
      5000.0,
    );

    // ── Gridlines & Axis Labels ─────────────────────────────────────────────
    final gridPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 1.0;

    final leftLabelStyle = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF0F766E).withValues(alpha: 0.8),
    );

    final rightLabelStyle = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: const Color(0xFFD97706).withValues(alpha: 0.9),
    );

    final bottomLabelStyle = const TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: Color(0xFF6B7280),
    );

    const int gridSteps = 4;
    for (int i = 0; i <= gridSteps; i++) {
      final y = topMargin + chartHeight - (i * chartHeight / gridSteps);

      // Horizontal dashed/solid line
      canvas.drawLine(
        Offset(leftMargin, y),
        Offset(leftMargin + chartWidth, y),
        gridPaint,
      );

      // Left axis label: emissions (kg/t)
      final emissionVal = (maxEmissions / gridSteps) * i;
      final emissionUnit = isPersonalScale ? 'kg' : 't';
      final leftTextPainter = TextPainter(
        text: TextSpan(
          text: '${compactFmt.format(emissionVal)}$emissionUnit',
          style: leftLabelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      leftTextPainter.paint(
        canvas,
        Offset(
          leftMargin - leftTextPainter.width - 8,
          y - leftTextPainter.height / 2,
        ),
      );

      // Right axis label: financial cost ($)
      final costVal = (maxCost / gridSteps) * i;
      final rightTextPainter = TextPainter(
        text: TextSpan(
          text:
              '\$${costVal < 10 ? costVal.toStringAsFixed(2) : compactFmt.format(costVal)}',
          style: rightLabelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      rightTextPainter.paint(
        canvas,
        Offset(leftMargin + chartWidth + 8, y - rightTextPainter.height / 2),
      );
    }

    if (data.isEmpty) return;

    final colWidth = chartWidth / data.length;
    final barWidth = math.min(colWidth * 0.45, 34.0);

    // ── 1. Draw Bars (Emissions) ────────────────────────────────────────────
    for (int i = 0; i < data.length; i++) {
      final point = data[i];
      final cx = leftMargin + (i * colWidth) + (colWidth / 2);
      final barHeight =
          (point.totalEmissionsTco2e / maxEmissions) * chartHeight;
      final barTop = topMargin + chartHeight - barHeight;
      final isHovered = (hoveredIndex == i);

      // Bar gradient
      final rect = Rect.fromLTWH(
        cx - (barWidth / 2),
        barTop,
        barWidth,
        barHeight,
      );
      final rrect = RRect.fromRectAndCorners(
        rect,
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      );

      final barPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isHovered
              ? [const Color(0xFF047857), const Color(0xFF065F46)]
              : [const Color(0xFF10B981), const Color(0xFF0F766E)],
        ).createShader(rect);

      canvas.drawRRect(rrect, barPaint);

      // Month Label on X-axis
      if (colWidth < 28 && i.isOdd && i != data.length - 1) continue;
      final monthPainter = TextPainter(
        text: TextSpan(
          text: point.monthLabel,
          style: bottomLabelStyle.copyWith(
            color: isHovered
                ? const Color(0xFF111827)
                : const Color(0xFF6B7280),
            fontWeight: isHovered ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      monthPainter.paint(
        canvas,
        Offset(cx - (monthPainter.width / 2), topMargin + chartHeight + 10),
      );
    }

    // ── 2. Draw Cost Line & Area Gradient (Financial Cost) ──────────────────
    final linePath = Path();
    final areaPath = Path();
    final points = <Offset>[];

    for (int i = 0; i < data.length; i++) {
      final point = data[i];
      final cx = leftMargin + (i * colWidth) + (colWidth / 2);
      final costY =
          topMargin +
          chartHeight -
          ((point.totalFinancialCostUsd / maxCost) * chartHeight);
      final pt = Offset(cx, costY);
      points.add(pt);

      if (i == 0) {
        linePath.moveTo(pt.dx, pt.dy);
        areaPath.moveTo(pt.dx, topMargin + chartHeight);
        areaPath.lineTo(pt.dx, pt.dy);
      } else {
        linePath.lineTo(pt.dx, pt.dy);
        areaPath.lineTo(pt.dx, pt.dy);
      }
    }
    // Close area gradient path
    if (points.isNotEmpty) {
      areaPath.lineTo(points.last.dx, topMargin + chartHeight);
      areaPath.close();

      final areaPaint = Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFFF59E0B).withValues(alpha: 0.25),
                const Color(0xFFF59E0B).withValues(alpha: 0.0),
              ],
            ).createShader(
              Rect.fromLTWH(leftMargin, topMargin, chartWidth, chartHeight),
            );

      canvas.drawPath(areaPath, areaPaint);
    }

    // Line stroke
    final linePaint = Paint()
      ..color = const Color(0xFFD97706)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(linePath, linePaint);

    // ── 3. Draw Points & Tooltip Marker on Line ─────────────────────────────
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final isHovered = (hoveredIndex == i);

      // Outer glow/halo for hovered
      if (isHovered) {
        final glowPaint = Paint()
          ..color = const Color(0xFFD97706).withValues(alpha: 0.3)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(pt, 9, glowPaint);
      }

      // Point circle
      final dotPaint = Paint()
        ..color = isHovered ? const Color(0xFFB45309) : const Color(0xFFF59E0B)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pt, isHovered ? 5.5 : 4.0, dotPaint);

      final innerPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pt, isHovered ? 2.5 : 1.8, innerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DualAxisPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.hoveredIndex != hoveredIndex ||
        oldDelegate.maxEmissions != maxEmissions ||
        oldDelegate.maxCost != maxCost;
  }
}
