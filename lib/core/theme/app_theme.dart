import 'package:flutter/material.dart';

import 'app_button_theme.dart';
import 'app_colors.dart';
import 'app_input_theme.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF00897B),
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFFB2DFDB),
          onPrimaryContainer: Color(0xFF00251E),
          secondary: Color(0xFF00695C),
          onSecondary: Color(0xFFFFFFFF),
          secondaryContainer: Color(0xFFB2DFDB),
          onSecondaryContainer: Color(0xFF00251E),
          tertiary: Color(0xFF7B1FA2),
          onTertiary: Color(0xFFFFFFFF),
          tertiaryContainer: Color(0xFFE1BEE7),
          onTertiaryContainer: Color(0xFF2E003E),
          error: Color(0xFFB00020),
          onError: Color(0xFFFFFFFF),
          errorContainer: Color(0xFFFCD8DF),
          onErrorContainer: Color(0xFF370009),
          surface: Color(0xFFF5F5F5),
          onSurface: Color(0xFF1C1B1F),
          surfaceContainerHighest: Color(0xFFE0E0E0),
          onSurfaceVariant: Color(0xFF49454F),
          outline: Color(0xFF79747E),
          outlineVariant: Color(0xFFCAC4D0),
          inverseSurface: Color(0xFF1C1B1F),
          onInverseSurface: Color(0xFFF5F5F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        textTheme: AppTypography.textTheme,
        filledButtonTheme: AppButtonTheme.filledButtonTheme,
        outlinedButtonTheme: AppButtonTheme.outlinedButtonTheme,
        textButtonTheme: AppButtonTheme.textButtonTheme,
        inputDecorationTheme: AppInputTheme.inputDecorationTheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF1C1B1F),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: IconThemeData(
            color: Color(0xFF1C1B1F),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFFFFFFFF),
          selectedItemColor: Color(0xFF00897B),
          unselectedItemColor: Color(0xFF49454F),
          type: BottomNavigationBarType.fixed,
          elevation: 8,
          selectedLabelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFFFFFFF),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
        ),
        dividerTheme: DividerThemeData(
          color: const Color(0xFF79747E).withValues(alpha: 0.3),
          thickness: 1,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: const Color(0xFFE0E0E0),
          contentTextStyle: const TextStyle(
            color: Color(0xFF1C1B1F),
            fontSize: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          primaryContainer: AppColors.primaryContainer,
          onPrimaryContainer: AppColors.onPrimaryContainer,
          secondary: AppColors.secondary,
          onSecondary: AppColors.onSecondary,
          secondaryContainer: AppColors.secondaryContainer,
          onSecondaryContainer: AppColors.onSecondaryContainer,
          tertiary: AppColors.tertiary,
          onTertiary: AppColors.onTertiary,
          tertiaryContainer: AppColors.tertiaryContainer,
          onTertiaryContainer: AppColors.onTertiaryContainer,
          error: AppColors.error,
          onError: AppColors.onError,
          errorContainer: AppColors.errorContainer,
          onErrorContainer: AppColors.onErrorContainer,
          surface: AppColors.surface,
          onSurface: AppColors.onSurface,
          surfaceContainerHighest: AppColors.surfaceVariant,
          onSurfaceVariant: AppColors.onSurfaceVariant,
          outline: AppColors.outline,
          outlineVariant: AppColors.outlineLight,
          inverseSurface: AppColors.onSurface,
          onInverseSurface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.scaffoldBackground,
        textTheme: AppTypography.textTheme,
        filledButtonTheme: AppButtonTheme.filledButtonTheme,
        outlinedButtonTheme: AppButtonTheme.outlinedButtonTheme,
        textButtonTheme: AppButtonTheme.textButtonTheme,
        inputDecorationTheme: AppInputTheme.inputDecorationTheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: AppColors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: IconThemeData(
            color: AppColors.onSurface,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.bottomNavBackground,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.onSurfaceVariant,
          type: BottomNavigationBarType.fixed,
          elevation: 8,
          selectedLabelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardBackground,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
        ),
        dividerTheme: DividerThemeData(
          color: AppColors.outline.withValues(alpha: 0.3),
          thickness: 1,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surfaceVariant,
          contentTextStyle: const TextStyle(
            color: AppColors.onSurface,
            fontSize: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
}
