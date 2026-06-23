import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary - Emerald
  static const Color primary = Color(0xFF00C853);
  static const Color onPrimary = Color(0xFF003D1A);
  static const Color primaryContainer = Color(0xFF005F2E);
  static const Color onPrimaryContainer = Color(0xFFA7FFB5);

  // Secondary - Teal
  static const Color secondary = Color(0xFF00BFA5);
  static const Color onSecondary = Color(0xFF003D33);
  static const Color secondaryContainer = Color(0xFF005F52);
  static const Color onSecondaryContainer = Color(0xFFA7FFF0);

  // Tertiary - Purple accent
  static const Color tertiary = Color(0xFFBB86FC);
  static const Color onTertiary = Color(0xFF3D0066);
  static const Color tertiaryContainer = Color(0xFF5C0099);
  static const Color onTertiaryContainer = Color(0xFFE8CCFF);

  // Error
  static const Color error = Color(0xFFCF6679);
  static const Color onError = Color(0xFF560E1E);
  static const Color errorContainer = Color(0xFF930017);
  static const Color onErrorContainer = Color(0xFFFFDAD6);

  // Surface & Background
  static const Color background = Color(0xFF0A0A1A);
  static const Color onBackground = Color(0xFFE6E1E5);
  static const Color surface = Color(0xFF16162A);
  static const Color onSurface = Color(0xFFE6E1E5);
  static const Color surfaceVariant = Color(0xFF2D2D44);
  static const Color onSurfaceVariant = Color(0xFFCAC4D0);

  // Outline
  static const Color outline = Color(0xFF49454F);
  static const Color outlineLight = Color(0xFF938F99);

  // Custom
  static const Color cardBackground = Color(0xFF1E1E3A);
  static const Color scaffoldBackground = Color(0xFF0A0A1A);
  static const Color bottomNavBackground = Color(0xFF1A1A2E);
  static const Color shimmerBase = Color(0xFF1E1E3A);
  static const Color shimmerHighlight = Color(0xFF2A2A4A);
  static const Color success = Color(0xFF00C853);
  static const Color warning = Color(0xFFFFB74D);
  static const Color info = Color(0xFF64B5F6);
  static const Color expenseRed = Color(0xFFEF5350);
  static const Color incomeGreen = Color(0xFF66BB6A);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00C853), Color(0xFF00BFA5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
