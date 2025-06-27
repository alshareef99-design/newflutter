import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  final int strength; // Strength score from 0 to 5

  const PasswordStrengthIndicator({super.key, required this.strength});

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return Container(
          width: 50,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: index < strength
                ? _getColor(strength, customColors)
                : Colors.grey[300],
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Color _getColor(int strength, AppColors customColors) {
    switch (strength) {
      case 1:
        return customColors.danger;
      case 2:
        return customColors.warning;
      case 3:
        // A blend between warning and success for a nice progression
        return Color.lerp(customColors.warning, customColors.success, 0.5)!;
      case 4:
        return customColors.success;
      case 5:
        return customColors.success;
      default:
        return Colors.grey[300]!;
    }
  }
}
