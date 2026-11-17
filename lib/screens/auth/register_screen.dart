import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../onboarding/business_type_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _termsAccepted = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create Store Account',
                style: AppTypography.displayMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Set up your merchant identity and take control of your business.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 28),

              const AppTextField(
                label: 'Full Name',
                hintText: 'e.g. Harish Kumar',
                prefixIcon: Icon(Icons.person_outline_rounded, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              const AppTextField(
                label: 'Business Email',
                hintText: 'e.g. store@retailos.in',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icon(Icons.mail_outline_rounded, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              const AppTextField(
                label: 'Mobile Number',
                hintText: '+91 98450 12345',
                keyboardType: TextInputType.phone,
                prefixIcon: Icon(Icons.phone_outlined, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              const AppTextField(
                label: 'Password',
                hintText: 'Minimum 8 characters',
                obscureText: true,
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Checkbox(
                    value: _termsAccepted,
                    activeColor: AppColors.primary,
                    checkColor: const Color(0xFF101312),
                    onChanged: (v) => setState(() => _termsAccepted = v ?? false),
                  ),
                  Expanded(
                    child: Text(
                      'I accept the RetailOS Merchant Terms and Privacy Policy',
                      style: AppTypography.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              AppButton(
                text: 'Create Account & Continue',
                width: double.infinity,
                height: 50,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BusinessTypeScreen()),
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
