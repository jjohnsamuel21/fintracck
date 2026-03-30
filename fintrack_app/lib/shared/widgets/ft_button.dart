import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';

enum FTButtonVariant { primary, secondary, ghost }

/// FinTrack primary action button.
class FTButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final FTButtonVariant variant;
  final Widget? prefixIcon;

  const FTButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.variant = FTButtonVariant.primary,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    return switch (variant) {
      FTButtonVariant.primary => _PrimaryButton(
          label: label,
          onPressed: isDisabled ? null : onPressed,
          isLoading: isLoading,
          prefixIcon: prefixIcon,
        ),
      FTButtonVariant.secondary => _SecondaryButton(
          label: label,
          onPressed: isDisabled ? null : onPressed,
          isLoading: isLoading,
        ),
      FTButtonVariant.ghost => _GhostButton(
          label: label,
          onPressed: isDisabled ? null : onPressed,
        ),
    };
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? prefixIcon;

  const _PrimaryButton({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: onPressed,
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (prefixIcon != null) ...[
                      prefixIcon!,
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Text(label),
                  ],
                ),
        ),
      );
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const _SecondaryButton({
    required this.label,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.borderLight, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(AppSpacing.radiusMd),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : Text(
                  label,
                  style: AppTypography.labelLarge
                      .copyWith(color: AppColors.textPrimary),
                ),
        ),
      );
}

class _GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _GhostButton({required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        child: Text(
          label,
          style:
              AppTypography.labelLarge.copyWith(color: AppColors.primary),
        ),
      );
}
