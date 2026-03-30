import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../navigation/app_router.dart';
import '../providers/auth_provider.dart';
import '../../domain/auth_state.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Minimum 2s for branding, then react to auth state
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;

    final auth = ref.read(authProvider);
    switch (auth) {
      case AuthAuthenticated():
        context.go(AppRoutes.home);
      case AuthUnauthenticated():
        context.go(AppRoutes.onboarding);
      case AuthLoading():
      case AuthError():
        // Still loading — listener in build will handle redirect
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authProvider, (prev, next) {
      if (!mounted) return;
      switch (next) {
        case AuthAuthenticated():
          context.go(AppRoutes.home);
        case AuthUnauthenticated():
          context.go(AppRoutes.onboarding);
        case AuthLoading():
        case AuthError():
          break;
      }
    });

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo ring
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accent,
                  width: 3,
                ),
              ),
              child: const Center(
                child: Text(
                  'FT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            )
                .animate()
                .scale(begin: const Offset(0.8, 0.8), duration: 600.ms)
                .fadeIn(duration: 600.ms),

            const SizedBox(height: AppSpacing.xxl),

            Text(
              'FinTrack',
              style: AppTypography.displayLarge.copyWith(
                color: Colors.white,
                letterSpacing: 1,
              ),
            )
                .animate()
                .slideY(begin: 0.3, duration: 500.ms, delay: 300.ms)
                .fadeIn(duration: 500.ms, delay: 300.ms),

            const SizedBox(height: AppSpacing.sm),

            Text(
              'Your Money. Understood.',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.accent,
              ),
            )
                .animate()
                .slideY(begin: 0.3, duration: 500.ms, delay: 500.ms)
                .fadeIn(duration: 500.ms, delay: 500.ms),

            const SizedBox(height: AppSpacing.huge),

            // Thin teal loading ring
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                color: AppColors.accent,
                strokeWidth: 2,
              ),
            )
                .animate()
                .fadeIn(duration: 400.ms, delay: 800.ms),
          ],
        ),
      ),
    );
  }
}
