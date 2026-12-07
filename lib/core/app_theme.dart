import 'package:flutter/material.dart';

class AppColors {
  static const background = Colors.white;
  static const primary = Color(0xFF15803D);
  static const primaryDark = Color(0xFF14532D);
  static const progress = Color(0xFF22C55E);
  static const progressTrack = Color(0xFFD9EFE0);
  static const botBubble = Color(0xFFE8F5EA);
  static const border = Color(0xFFBFE5C9);
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF5B6B62);

  // Diabetic (amber)
  static const warnCard = Color(0xFFFEF0C3);
  static const warnIconBg = Color(0xFFFDE68A);
  static const warnText = Color(0xFF7C2D12);
  static const warnBar = Color(0xFFF59E0B);
  static const warnTrack = Color(0xFFFDE68A);

  // Not diabetic (green)
  static const okCard = Color(0xFFDCFCE7);
  static const okIconBg = Color(0xFFBBF7D0);
  static const okText = Color(0xFF14532D);
  static const okBar = Color(0xFF16A34A);
  static const okTrack = Color(0xFFBBF7D0);
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.background,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
    );
  }
}
