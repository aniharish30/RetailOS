import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';

enum BadgeType { success, warning, error, info, neutral }

class AppStatusBadge extends StatelessWidget {
  final String label;
  final BadgeType type;
  final IconData? icon;

  const AppStatusBadge({
    required this.label,
    this.type = BadgeType.neutral,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (type) {
      case BadgeType.success:
        color = AppColors.success;
        break;
      case BadgeType.warning:
        color = AppColors.warning;
        break;
      case BadgeType.error:
        color = AppColors.error;
        break;
      case BadgeType.info:
        color = AppColors.info;
        break;
      case BadgeType.neutral:
        color = AppColors.textMuted;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
