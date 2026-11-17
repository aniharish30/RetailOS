import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_status_badge.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('RetailOS Subscription', style: AppTypography.cardHeading),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current active plan
              AppCard(
                backgroundColor: AppColors.surfaceVariant,
                border: Border.all(color: AppColors.primary),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('CURRENT ACTIVE PLAN', style: AppTypography.labelSmall),
                        const AppStatusBadge(label: 'Active & Verified', type: BadgeType.success),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text('RetailOS Growth Pro', style: AppTypography.displayMedium.copyWith(fontSize: 22)),
                    const SizedBox(height: 4),
                    Text('₹2,499 / month · Renews 28 Nov 2026', style: AppTypography.bodySmall),
                    const Divider(height: 20),
                    _buildFeature('Unlimited POS Billing & Invoicing'),
                    _buildFeature('Up to 5 Branch Network Sync'),
                    _buildFeature('Automated GST E-way & Tax Statements'),
                    _buildFeature('Live Cloud Inventory Webhooks'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text('Available Enterprise Tiers', style: AppTypography.cardHeading),
              const SizedBox(height: 12),

              _buildPlanTier(
                title: 'RetailOS Enterprise Hub',
                price: '₹5,999 / month',
                desc: 'For multi-city retail chains with centralized warehousing & ERP hooks.',
                isPopular: false,
              ),

              const SizedBox(height: 24),

              AppButton(
                text: 'Manage Billing & Invoices',
                variant: AppButtonVariant.secondary,
                width: double.infinity,
                height: 48,
                icon: Icons.credit_card_rounded,
                onPressed: () {},
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 16),
          const SizedBox(width: 8),
          Text(text, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildPlanTier({
    required String title,
    required String price,
    required String desc,
    required bool isPopular,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTypography.cardHeading.copyWith(fontSize: 15)),
              Text(price, style: AppTypography.financialSmall.copyWith(color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 6),
          Text(desc, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}
