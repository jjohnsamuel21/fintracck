import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack_app/core/constants/app_colors.dart';

void main() {
  group('AppColors', () {
    test('primary is deep navy', () {
      expect(AppColors.primary.value, 0xFF1A3C5E);
    });

    test('accent is teal mint', () {
      expect(AppColors.accent.value, 0xFF00D4AA);
    });

    test('income is green', () {
      expect(AppColors.income.value, 0xFF2ECC71);
    });

    test('expense is red', () {
      expect(AppColors.expense.value, 0xFFE74C3C);
    });

    test('critical matches expense (same colour token)', () {
      expect(AppColors.critical, AppColors.expense);
    });

    test('dark background is darker than light background', () {
      final lightLuminance = AppColors.background.computeLuminance();
      final darkLuminance = AppColors.backgroundDark.computeLuminance();
      expect(darkLuminance, lessThan(lightLuminance));
    });
  });
}
