import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF0A0A14);
  static const surface = Color(0xFF12121E);

  static const neonPurple = Color(0xFFB44FFF);
  static const neonCyan = Color(0xFF00E5FF);
  static const neonPink = Color(0xFFFF2D78);
  static const neonOrange = Color(0xFFFF6B2B);
  static const neonGreen = Color(0xFF00FF9D);
  static const neonYellow = Color(0xFFFFE600);

  static const stateNormal = neonGreen;
  static const stateLimited = neonOrange;
  static const stateSoldOut = Color(0xFF666680);
  static const stateNew = neonCyan;

  static const regionJp = Color(0xFFFF4444);
  static const regionUs = Color(0xFF4488FF);
  static const regionDe = Color(0xFFFFCC00);
  static const regionFr = Color(0xFF4444FF);
  static const regionIt = Color(0xFF44CC44);
  static const regionGb = Color(0xFF8844FF);
  static const regionOther = Color(0xFF888888);

  static const glassWhite = Color(0x15FFFFFF);
  static const glassBorder = Color(0x30FFFFFF);
  static const glassShadow = Color(0x50000000);

  static Color regionColor(String region) {
    switch (region) {
      case 'jp':
        return regionJp;
      case 'us':
        return regionUs;
      case 'de':
        return regionDe;
      case 'fr':
        return regionFr;
      case 'it':
        return regionIt;
      case 'gb':
        return regionGb;
      default:
        return regionOther;
    }
  }

  static String regionFlag(String region) {
    switch (region) {
      case 'jp':
        return '🇯🇵';
      case 'us':
        return '🇺🇸';
      case 'de':
        return '🇩🇪';
      case 'fr':
        return '🇫🇷';
      case 'it':
        return '🇮🇹';
      case 'gb':
        return '🇬🇧';
      case 'pd':
        return '🏁';
      default:
        return '🌍';
    }
  }
}

class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.neonPurple,
          secondary: AppColors.neonCyan,
          tertiary: AppColors.neonPink,
          surface: AppColors.surface,
          onSurface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.transparent,
          selectedItemColor: AppColors.neonPurple,
          unselectedItemColor: Color(0xFF555575),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
          headlineMedium: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: TextStyle(
            color: Color(0xFFBBBBCC),
            fontSize: 13,
          ),
          labelSmall: TextStyle(
            color: Color(0xFF888899),
            fontSize: 11,
            letterSpacing: 0.5,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.glassWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      );
}
