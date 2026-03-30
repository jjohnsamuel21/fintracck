import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../navigation/app_router.dart';
import '../../../../shared/widgets/ft_button.dart';
import '../providers/auth_provider.dart';
import '../../domain/auth_state.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  String? _phoneError;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  bool _isValidIndianPhone(String phone) =>
      RegExp(r'^[6-9]\d{9}$').hasMatch(phone);

  void _onSendOtp() {
    final phone = _phoneController.text.trim();
    if (!_isValidIndianPhone(phone)) {
      setState(() => _phoneError = 'Enter a valid 10-digit Indian mobile number');
      return;
    }
    setState(() => _phoneError = null);
    context.push(AppRoutes.otp, extra: '+91$phone');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authProvider, (_, next) {
      if (next is AuthAuthenticated && mounted) {
        context.go(AppRoutes.home);
      }
      if (next is AuthError && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: AppColors.critical,
          ),
        );
      }
    });

    final authState = ref.watch(authProvider);
    final isLoading = authState is AuthLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenH,
            vertical: AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xxxl),

              // Header
              Text('Welcome to', style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary))
                  .animate().fadeIn(duration: 400.ms),
              const SizedBox(height: AppSpacing.xs),
              Text('FinTrack', style: AppTypography.displayLarge)
                  .animate().fadeIn(delay: 100.ms, duration: 400.ms),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Sign in to continue',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

              const SizedBox(height: AppSpacing.huge),

              // Google Sign In
              FTButton(
                label: 'Continue with Google',
                isLoading: isLoading,
                prefixIcon: const Icon(Icons.g_mobiledata, color: Colors.white, size: 24),
                onPressed: isLoading ? null : () => ref.read(authProvider.notifier).signInWithGoogle(),
              ).animate().fadeIn(delay: 300.ms, duration: 400.ms),

              const SizedBox(height: AppSpacing.xxl),

              // Divider
              Row(
                children: [
                  const Expanded(child: Divider(color: AppColors.borderLight)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Text('or', style: AppTypography.bodySmall),
                  ),
                  const Expanded(child: Divider(color: AppColors.borderLight)),
                ],
              ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

              const SizedBox(height: AppSpacing.xxl),

              // Phone input
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: _phoneError != null
                            ? AppColors.critical
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Country code
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.md,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(
                              right: BorderSide(color: AppColors.borderLight),
                            ),
                          ),
                          child: Text(
                            '+91',
                            style: AppTypography.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            onChanged: (_) {
                              if (_phoneError != null) setState(() => _phoneError = null);
                            },
                            decoration: InputDecoration(
                              hintText: 'Phone Number',
                              hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              counterText: '',
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.md,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_phoneError != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _phoneError!,
                      style: AppTypography.bodySmall.copyWith(color: AppColors.critical),
                    ),
                  ],
                ],
              ).animate().fadeIn(delay: 500.ms, duration: 400.ms),

              const SizedBox(height: AppSpacing.lg),

              FTButton(
                label: 'Send OTP',
                variant: FTButtonVariant.secondary,
                onPressed: isLoading ? null : _onSendOtp,
              ).animate().fadeIn(delay: 600.ms, duration: 400.ms),

              const SizedBox(height: AppSpacing.xxxl),

              // Terms
              Center(
                child: Text(
                  'By continuing, you agree to our Terms & Privacy Policy.',
                  style: AppTypography.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ).animate().fadeIn(delay: 700.ms, duration: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}
