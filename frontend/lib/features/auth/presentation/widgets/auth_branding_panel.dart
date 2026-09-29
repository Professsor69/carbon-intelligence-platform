import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';

class AuthBrandingPanel extends StatelessWidget {
  final bool isCompact;

  const AuthBrandingPanel({
    super.key,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      // Mobile compact top header
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: const BoxDecoration(
          color: CIColors.forest800,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildLogoIcon(size: 28),
                const SizedBox(width: CISpacing.xs),
                Expanded(
                  child: Text(
                    'Carbon Intelligence',
                    style: CITypography.brandHeading.copyWith(fontSize: 18),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _buildEnterpriseBadge(),
              ],
            ),
            const SizedBox(height: CISpacing.xs),
            Text(
              'Enterprise-grade carbon accounting, compliance & reduction intelligence.',
              style: CITypography.brandBody.copyWith(fontSize: 12),
            ),
          ],
        ),
      );
    }

    // Full Desktop / Tablet Panel
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth < 360 ? 20.0 : 40.0;
        final verticalPadding = constraints.maxHeight < 600 ? 24.0 : 48.0;

        return Container(
          decoration: const BoxDecoration(
            color: CIColors.forest800,
          ),
          child: Stack(
            children: [
              // Subtle architectural lines
              Positioned.fill(
                child: CustomPaint(
                  painter: _SubtleGridPainter(),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top: ENTERPRISE SUITE badge
                    _buildEnterpriseBadge(),

                    const Spacer(flex: 3),

                    // Center-left: Logo Icon + Brand
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildLogoIcon(size: 40),
                        const SizedBox(width: CISpacing.sm),
                        Expanded(
                          child: Text(
                            'Carbon Intelligence',
                            style: CITypography.brandHeading.copyWith(
                              fontSize: constraints.maxWidth < 360 ? 22 : 28,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: CISpacing.md),

                    // Subtitle description
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Text(
                        'Measure, manage, and reduce your carbon footprint with accuracy, auditability, and enterprise-grade intelligence.',
                        style: CITypography.brandBody.copyWith(
                          fontSize: constraints.maxWidth < 360 ? 13 : 15,
                        ),
                      ),
                    ),

                    const Spacer(flex: 4),

                    // Bottom Credibility Footer
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Carbon Intelligence Platform',
                          style: CITypography.credibilityFooter.copyWith(
                            color: CIColors.forestTextLight.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Trusted by 150+ Global Enterprises & ESG Auditors',
                          style: CITypography.credibilityFooter,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEnterpriseBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: CIColors.forestBadgeBg,
        borderRadius: BorderRadius.circular(CISpacing.radiusXs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.nature_people_outlined,
            size: 13,
            color: CIColors.forestBadge,
          ),
          const SizedBox(width: 4),
          Text(
            'ENTERPRISE SUITE',
            style: CITypography.badge.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoIcon({required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFE3EDE6),
        borderRadius: BorderRadius.circular(size * 0.24),
      ),
      padding: EdgeInsets.all(size * 0.16),
      child: Center(
        child: Icon(
          Icons.energy_savings_leaf_rounded,
          size: size * 0.65,
          color: CIColors.forest800,
        ),
      ),
    );
  }
}

class _SubtleGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF234731).withValues(alpha: 0.4)
      ..strokeWidth = 1.0;

    const lineCount = 10;
    final spacing = size.height / (lineCount + 1);

    for (int i = 1; i <= lineCount; i++) {
      final y = spacing * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
