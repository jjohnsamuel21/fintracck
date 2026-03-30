import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../navigation/app_router.dart';
import '../providers/auth_provider.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  String _pin = '';
  String? _firstPin;
  bool _confirming = false;
  String? _error;

  void _onDigit(String digit) {
    if (_pin.length >= 6) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length == 6) _onPinComplete();
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _onPinComplete() async {
    if (!_confirming) {
      setState(() {
        _firstPin = _pin;
        _pin = '';
        _confirming = true;
      });
    } else {
      if (_pin == _firstPin) {
        final storage = ref.read(secureStorageProvider);
        await storage.savePin(_pin);
        if (mounted) context.go(AppRoutes.home);
      } else {
        setState(() {
          _error = 'PINs do not match. Try again.';
          _pin = '';
          _firstPin = null;
          _confirming = false;
        });
      }
    }
  }

  Future<void> _useBiometrics() async {
    final auth = LocalAuthentication();
    final available = await auth.canCheckBiometrics;
    if (!available) {
      setState(() => _error = 'Biometrics not available on this device');
      return;
    }
    final authenticated = await auth.authenticate(
      localizedReason: 'Set up biometric unlock for FinTrack',
      options: const AuthenticationOptions(biometricOnly: true),
    );
    if (authenticated && mounted) {
      final storage = ref.read(secureStorageProvider);
      await storage.savePin('BIOMETRIC');
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.huge),
              const Icon(Icons.lock_outline, size: 40, color: AppColors.primary),
              const SizedBox(height: AppSpacing.lg),
              Text(
                _confirming ? 'Confirm your PIN' : 'Set Your App PIN',
                style: AppTypography.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'This protects your financial data locally',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),

              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(_error!, style: AppTypography.bodySmall.copyWith(color: AppColors.critical)),
              ],

              const SizedBox(height: AppSpacing.xxxl),

              // PIN dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  6,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _pin.length
                          ? AppColors.primary
                          : AppColors.borderLight,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xxxl),

              // Number pad
              ..._buildKeypad(),

              const SizedBox(height: AppSpacing.xxl),

              TextButton.icon(
                onPressed: _useBiometrics,
                icon: const Icon(Icons.fingerprint, color: AppColors.primary),
                label: Text(
                  'Or use Biometrics',
                  style: AppTypography.labelLarge.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildKeypad() {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '⌫'],
    ];

    return rows.map((row) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: row.map((key) {
          if (key.isEmpty) return const SizedBox(width: 80, height: 56);
          return GestureDetector(
            onTap: () => key == '⌫' ? _onBackspace() : _onDigit(key),
            child: Container(
              width: 80,
              height: 56,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Center(
                child: key == '⌫'
                    ? const Icon(Icons.backspace_outlined, color: AppColors.textPrimary, size: 22)
                    : Text(key, style: AppTypography.headlineMedium),
              ),
            ),
          );
        }).toList(),
      ),
    )).toList();
  }
}
