import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../navigation/app_router.dart';
import '../../../../shared/widgets/ft_button.dart';
import '../providers/auth_provider.dart';
import '../../domain/auth_state.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  const OtpScreen({super.key, required this.phoneNumber});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _pinController = TextEditingController();
  int _secondsLeft = 60;
  Timer? _timer;
  String? _verificationId;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _sendOtp();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _resetTimer() {
    setState(() => _secondsLeft = 60);
    _startTimer();
  }

  Future<void> _sendOtp() async {
    // Firebase phone auth — verificationId stored for verification step
    // In a real flow, FirebaseAuth.instance.verifyPhoneNumber is called here.
    // For Phase 0, we scaffold the UI; the actual Firebase call is wired in Phase 1.
    debugPrint('OTP requested for ${widget.phoneNumber}');
  }

  void _onOtpComplete(String pin) {
    if (pin.length == 6) _verify(pin);
  }

  Future<void> _verify(String otp) async {
    // In production: use verificationId + otp to get Firebase credential,
    // then call ref.read(authProvider.notifier).signInWithPhoneToken(firebaseToken)
    debugPrint('Verifying OTP: $otp for ${widget.phoneNumber}');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authProvider, (_, next) {
      if (next is AuthAuthenticated && mounted) {
        context.go(AppRoutes.pinSetup);
      }
      if (next is AuthError && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.message), backgroundColor: AppColors.critical),
        );
      }
    });

    final isLoading = ref.watch(authProvider) is AuthLoading;

    final defaultPinTheme = PinTheme(
      width: 52,
      height: 56,
      textStyle: AppTypography.headlineMedium,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.xxl),
            Text('Enter the code sent to', style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.xs),
            Text(widget.phoneNumber, style: AppTypography.headlineMedium),
            const SizedBox(height: AppSpacing.xxxl),

            Center(
              child: Pinput(
                controller: _pinController,
                length: 6,
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: defaultPinTheme.copyWith(
                  decoration: defaultPinTheme.decoration!.copyWith(
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                ),
                submittedPinTheme: defaultPinTheme.copyWith(
                  decoration: defaultPinTheme.decoration!.copyWith(
                    color: AppColors.primary.withOpacity(0.08),
                  ),
                ),
                onCompleted: _onOtpComplete,
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            Center(
              child: _secondsLeft > 0
                  ? Text(
                      'Resend in 0:${_secondsLeft.toString().padLeft(2, '0')}',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                    )
                  : TextButton(
                      onPressed: () {
                        _resetTimer();
                        _sendOtp();
                      },
                      child: Text('Resend OTP', style: AppTypography.labelLarge.copyWith(color: AppColors.primary)),
                    ),
            ),

            const SizedBox(height: AppSpacing.xxxl),

            FTButton(
              label: 'Verify & Continue',
              isLoading: isLoading,
              onPressed: isLoading
                  ? null
                  : () {
                      final pin = _pinController.text;
                      if (pin.length == 6) _verify(pin);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
