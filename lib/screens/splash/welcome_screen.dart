import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/retailos_logo.dart';
import '../../widgets/app_button.dart';
import '../auth/login_screen.dart';
import '../onboarding/business_type_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // Hero Logo
              const RetailOSLogo(
                iconSize: 72,
                fontSize: 30,
                showTagline: false,
              ),

              const SizedBox(height: 28),

              // Title & Description
              Text(
                'One platform.\nEvery retail business.',
                style: AppTypography.displayMedium.copyWith(
                  height: 1.2,
                  letterSpacing: -0.4,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 14),

              Text(
                'High-performance POS billing, live stock intelligence, sales analytics and multi-branch management in one dark interface.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(flex: 3),

              // Feature Badges
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildFeatureItem(Icons.bolt_rounded, 'Fast POS'),
                    _buildDivider(),
                    _buildFeatureItem(Icons.inventory_2_rounded, 'Real-time Stock'),
                    _buildDivider(),
                    _buildFeatureItem(Icons.analytics_rounded, 'Fintech P&L'),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Action Buttons
              AppButton(
                text: 'Get Started with RetailOS',
                width: double.infinity,
                height: 52,
                icon: Icons.arrow_forward_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BusinessTypeScreen()),
                  );
                },
              ),

              const SizedBox(height: 12),

              AppButton(
                text: 'Sign in to existing store',
                variant: AppButtonVariant.outline,
                width: double.infinity,
                height: 50,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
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

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 6),
        Text(
          text,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 16,
      color: AppColors.outline,
    );
  }
}
