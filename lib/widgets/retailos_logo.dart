import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';

class RetailOSLogo extends StatelessWidget {
  final double iconSize;
  final double fontSize;
  final bool showTagline;
  final bool isHorizontal;

  const RetailOSLogo({
    this.iconSize = 48,
    this.fontSize = 24,
    this.showTagline = true,
    this.isHorizontal = false,
  });

  Widget _buildIcon() {
    // The RetailOS brand mark: the "hp" monogram (emerald on charcoal).
    // The artwork is a full rounded tile, so it is clipped to the same
    // corner radius the old drawn tile used.
    return Container(
      width: iconSize,
      height: iconSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(iconSize * 0.25),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: 20,
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(iconSize * 0.25),
        child: Image.asset(
          'assets/logo/hp_logo.png',
          width: iconSize,
          height: iconSize,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isHorizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildIcon(),
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RetailOS',
                style: AppTypography.cardHeading.copyWith(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
              if (showTagline)
                Text(
                  'One platform. Every retail business.',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.primary.withOpacity(0.8),
                    fontSize: fontSize * 0.45,
                  ),
                ),
            ],
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildIcon(),
        const SizedBox(width: 0, height: 16),
        Text(
          'RetailOS',
          style: AppTypography.displayMedium.copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 6),
          Text(
            'One platform. Every retail business.',
            style: AppTypography.label.copyWith(
              color: AppColors.primary.withOpacity(0.85),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
