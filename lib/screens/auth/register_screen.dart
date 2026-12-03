import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/auth_session_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../onboarding/business_type_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _termsAccepted = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    if (name.length < 2) {
      setState(() => _errorMessage = 'Enter your full name.');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _errorMessage = 'Enter a valid email address.');
      return;
    }
    if (password.length < 8) {
      setState(
        () => _errorMessage = 'Password must be at least 8 characters long.',
      );
      return;
    }
    if (!_termsAccepted) {
      setState(
        () => _errorMessage =
            'Please accept the RetailOS Merchant Terms and Privacy Policy.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final session = context.read<AuthSessionService>();
      await session.signUp(
        email: email,
        password: password,
        name: name,
        phone: phone.isEmpty ? null : phone,
      );

      if (!mounted) return;

      // Registered and signed in: next step is business onboarding.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const BusinessTypeScreen()),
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
              'Something went wrong while creating your account. Please try again.',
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

              AppTextField(
                label: 'Full Name',
                hintText: 'e.g. Harish Kumar',
                controller: _nameController,
                prefixIcon: const Icon(Icons.person_outline_rounded, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Business Email',
                hintText: 'e.g. store@retailos.in',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Mobile Number',
                hintText: '+91 98450 12345',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_outlined, size: 20, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Password',
                hintText: 'Minimum 8 characters',
                controller: _passwordController,
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.textMuted),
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

              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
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

              const SizedBox(height: 24),

              AppButton(
                text: 'Create Account & Continue',
                width: double.infinity,
                height: 50,
                isLoading: _isLoading,
                onPressed: _handleRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
