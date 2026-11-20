import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import 'onboarding_completion_screen.dart';

class BusinessInfoScreen extends StatefulWidget {
  final String businessCategory;

  const BusinessInfoScreen({Key? key, required this.businessCategory}) : super(key: key);

  @override
  State<BusinessInfoScreen> createState() => _BusinessInfoScreenState();
}

class _BusinessInfoScreenState extends State<BusinessInfoScreen> {
  final _businessNameController = TextEditingController(text: 'Harish Supermarket');
  final _ownerNameController = TextEditingController(text: 'Harish Kumar');
  final _phoneController = TextEditingController(text: '+91 98450 12345');
  final _addressController = TextEditingController(text: '100 Feet Rd, Indiranagar, Bangalore');
  final _branchNameController = TextEditingController(text: 'Main Branch - Indiranagar');

  String _currency = 'INR (₹)';
  String _taxType = 'GST (5%, 12%, 18%)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Step 2 of 3: Store Details', style: AppTypography.cardHeading),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Store & Branch Setup',
                style: AppTypography.displayMedium.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 6),
              Text(
                'Configure your primary trading entity and default branch location.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 24),

              AppTextField(
                label: 'Business Name',
                hintText: 'e.g. Harish Supermarket',
                controller: _businessNameController,
                prefixIcon: const Icon(Icons.store_rounded, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Owner / Signatory Name',
                hintText: 'e.g. Harish Kumar',
                controller: _ownerNameController,
                prefixIcon: const Icon(Icons.badge_rounded, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Business Phone',
                      hintText: '+91 98450 12345',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Primary Branch',
                      hintText: 'Main Branch',
                      controller: _branchNameController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Store Address',
                hintText: 'Street, Locality, City, Pincode',
                controller: _addressController,
                maxLines: 2,
                prefixIcon: const Icon(Icons.location_on_outlined, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),

              // Configuration cards
              Text('Financial & Tax Preference', style: AppTypography.cardHeading),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Base Currency', style: AppTypography.bodyMedium),
                        Text(_currency, style: AppTypography.cardHeading.copyWith(color: AppColors.primary)),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tax Regime', style: AppTypography.bodyMedium),
                        Text(_taxType, style: AppTypography.cardHeading.copyWith(color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              AppButton(
                text: 'Save & Launch RetailOS',
                width: double.infinity,
                height: 50,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => OnboardingCompletionScreen(
                        businessName: _businessNameController.text,
                        branchName: _branchNameController.text,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
