import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';

class CICard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;
  final VoidCallback? onTap;

  const CICard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(CISpacing.md),
    this.backgroundColor = CIColors.surfaceCard,
    this.borderColor = CIColors.borderLight,
    this.borderRadius = CISpacing.radiusMd,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final border = Border.all(color: borderColor, width: 1.0);
    final radius = BorderRadius.circular(borderRadius);

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: radius,
            border: border,
          ),
          child: child,
        ),
      );
    }

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: border,
      ),
      child: child,
    );
  }
}
