import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../main_shell.dart';

class OnboardingCompletionScreen extends StatelessWidget {
  final String businessName;
  final String branchName;

  const OnboardingCompletionScreen({
    Key? key,
    required this.businessName,
    required this.branchName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),

              // Success Icon with Glow
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.35),
                      blurRadius: 32,
                      spreadRadius: -4,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: AppColors.primary,
                    size: 52,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              Text(
                'Store Ready!',
                style: AppTypography.displayMedium,
              ),

              const SizedBox(height: 12),

              Text(
                '$businessName ($branchName) has been successfully provisioned on RetailOS.',
                style: AppTypography.bodyMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  children: [
                    _buildCheckRow('High-speed POS billing engine activated'),
                    const SizedBox(height: 10),
                    _buildCheckRow('Default INR currency & GST tax rates loaded'),
                    const SizedBox(height: 10),
                    _buildCheckRow('Sample supermarket inventory & SKUs initialized'),
                  ],
                ),
              ),

              const Spacer(),

              AppButton(
                text: 'Enter Store Dashboard',
                width: double.infinity,
                height: 52,
                icon: Icons.dashboard_rounded,
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const MainShell()),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckRow(String text) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
        ),
      ],
    );
  }
}
