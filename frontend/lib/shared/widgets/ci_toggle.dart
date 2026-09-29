import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';

class CIToggleOption<T> {
  final T value;
  final String label;
  final IconData? icon;

  const CIToggleOption({
    required this.value,
    required this.label,
    this.icon,
  });
}

class CIToggle<T> extends StatelessWidget {
  final List<CIToggleOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  const CIToggle({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: CIColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(CISpacing.radiusMd),
        border: Border.all(color: CIColors.borderLight, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((option) {
          final isSelected = option.value == selectedValue;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? CIColors.surfaceWhite : Colors.transparent,
                  borderRadius: BorderRadius.circular(CISpacing.radiusSm),
                  boxShadow: isSelected
                      ? [
                          BoxSide(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (option.icon != null) ...[
                      Icon(
                        option.icon,
                        size: 15,
                        color: isSelected ? CIColors.forest800 : CIColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        option.label,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? CIColors.forest800 : CIColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class BoxSide extends BoxShadow {
  const BoxSide({
    super.color,
    super.offset,
    super.blurRadius,
  });
}
