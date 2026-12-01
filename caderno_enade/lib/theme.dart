import 'package:flutter/material.dart';

class AppColors {
  static const paper = Color(0xFFEFE8CF);
  static const paperDark = Color(0xFFE9E0C8);
  static const paperLined = Color(0xFFFBF8EE);
  static const sheet = Color(0xFFFEF9EF);
  static const ink = Color(0xFF2C271F);
  static const inkSoft = Color(0xFF5D5445);
  static const inkFaint = Color(0xFF8A8071);
  static const maroon = Color(0xFF7A1E1E);
  static const maroonDeep = Color(0xFF4A1212);
  static const ruby = Color(0xFFB03A2E);
  static const gold = Color(0xFFC9A227);
  static const sage = Color(0xFF3E6B4C);
  static const teal = Color(0xFF1E5C6E);
  static const divider = Color(0xFFD8CFb9);
}

class AppTextStyles {
  static const body = TextStyle(
    fontFamily: 'Lora',
    fontSize: 15,
    height: 1.55,
    color: AppColors.ink,
  );

  static const bodySmall = TextStyle(
    fontFamily: 'Lora',
    fontSize: 13,
    height: 1.5,
    color: AppColors.inkSoft,
  );

  static const serifLarge = TextStyle(
    fontFamily: 'Lora',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.ink,
  );

  static const smallCaps = TextStyle(
    fontFamily: 'Lora',
    fontSize: 11,
    letterSpacing: 1.6,
    fontWeight: FontWeight.w700,
    color: AppColors.maroon,
  );
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.maroon,
      brightness: Brightness.light,
    ),
    textTheme: const TextTheme(
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.bodySmall,
      displaySmall: AppTextStyles.serifLarge,
    ),
    splashColor: AppColors.maroon.withValues(alpha: 0.14),
    highlightColor: AppColors.maroon.withValues(alpha: 0.10),
    dividerColor: AppColors.divider,
    extensions: const <ThemeExtension<dynamic>>[],
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.maroon,
      foregroundColor: AppColors.sheet,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: AppColors.sheet),
      titleTextStyle: TextStyle(
        fontFamily: 'Lora',
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.sheet,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.maroon,
        foregroundColor: AppColors.sheet,
        elevation: 2,
        shadowColor: AppColors.maroonDeep,
        disabledBackgroundColor: AppColors.paperDark,
        disabledForegroundColor: AppColors.inkFaint,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Lora',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.maroon,
        side: const BorderSide(color: AppColors.maroon, width: 1.4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Lora',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
