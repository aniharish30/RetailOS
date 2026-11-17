import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  bool _isSent = false;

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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reset Password',
                style: AppTypography.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Enter the email or phone linked to your store. We will send a secure 6-digit verification code.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 32),

              if (!_isSent) ...[
                const AppTextField(
                  label: 'Registered Email or Mobile',
                  hintText: 'e.g. harish@retailos.in',
                  prefixIcon: Icon(Icons.security_rounded, size: 20, color: AppColors.textMuted),
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Send Verification OTP',
                  width: double.infinity,
                  height: 50,
                  onPressed: () => setState(() => _isSent = true),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'OTP code dispatched to registered mobile ending with ••2345.',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const AppTextField(
                  label: '6-Digit Verification Code',
                  hintText: 'Enter OTP',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Verify & Reset Password',
                  width: double.infinity,
                  height: 50,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
