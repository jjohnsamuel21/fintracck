import 'package:flutter/material.dart';

/// FinTrack Design System — Colour Palette
/// Single source of truth for every colour used in the app.
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────
  static const Color primary = Color(0xFF1A3C5E); // Deep Navy
  static const Color primaryLight = Color(0xFF2D6A9F); // Medium Blue
  static const Color accent = Color(0xFF00D4AA); // Teal Mint
  static const Color accentDark = Color(0xFF00A882);

  // ── Semantic ───────────────────────────────────────────────
  static const Color income = Color(0xFF2ECC71); // Green
  static const Color expense = Color(0xFFE74C3C); // Red
  static const Color savings = Color(0xFF3498DB); // Blue
  static const Color loan = Color(0xFFF39C12); // Orange
  static const Color investment = Color(0xFF9B59B6); // Purple
  static const Color warning = Color(0xFFF1C40F); // Yellow
  static const Color critical = Color(0xFFE74C3C);

  // ── Neutrals (Light Mode) ──────────────────────────────────
  static const Color background = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // ── Neutrals (Dark Mode) ───────────────────────────────────
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color surfaceDarkCard = Color(0xFF334155);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
}
