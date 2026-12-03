import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/auth_session_service.dart';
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
  final _businessNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _branchNameController = TextEditingController();

  final String _currency = 'INR (₹)';
  final String _taxType = 'GST (5%, 12%, 18%)';

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _branchNameController.dispose();
    super.dispose();
  }

  /// Creates the business through the real backend onboarding endpoint.
  /// The backend creates the Business, OWNER membership and default
  /// Branch in one transaction; this screen only collects and maps the
  /// form fields (address -> branchLocation, business phone ->
  /// branchPhone, displayed currency "INR (₹)" -> code "INR").
  Future<void> _handleSubmit() async {
    final businessName = _businessNameController.text.trim();
    if (businessName.length < 2) {
      setState(() => _errorMessage = 'Enter your business name.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final session = context.read<AuthSessionService>();
      final result = await session.completeOnboarding(
        name: businessName,
        category: widget.businessCategory,
        branchName: _branchNameController.text.trim().isEmpty
            ? 'Main Branch'
            : _branchNameController.text.trim(),
        branchLocation: _addressController.text.trim(),
        branchPhone: _phoneController.text.trim(),
        currency: _currency.split(' ').first,
      );

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => OnboardingCompletionScreen(
            businessName: result.business.name,
            branchName: result.branch.name,
          ),
        ),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.message);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage =
              'Something went wrong while setting up your store. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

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

              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.error.withOpacity(0.35),
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 32),

              AppButton(
                text: 'Save & Launch RetailOS',
                width: double.infinity,
                height: 50,
                isLoading: _isLoading,
                onPressed: _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
