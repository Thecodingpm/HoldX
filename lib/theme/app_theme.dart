import 'package:flutter/material.dart';
import 'dart:ui';

class AppTheme {
  // ========== COLORS ==========
  
  // Core Background Colors — Calm light wellness
  static const primaryBackground = Color(0xFFF8FAF9);     // Warm off-white
  static const surface = Color(0xFFFFFFFF);                // Pure white cards
  static const surfaceElevated = Color(0xFFF0F4F2);        // Subtle green-gray
  static final surfaceGlass = const Color(0xFFFFFFFF).withValues(alpha: 0.85);

  // Brand Colors — Soft wellness green/blue
  static const primary = Color(0xFF6BBF8A);                // Soft sage green
  static const primaryDark = Color(0xFF52A872);
  static const primaryLight = Color(0xFF8ED4A5);
  
  static const accent = Color(0xFF7EB8D0);                 // Calm sky blue
  static const accentDark = Color(0xFF5FA3BF);
  static const accentLight = Color(0xFF9DCBE0);

  // Text Colors — Warm readable
  static const textPrimary = Color(0xFF2D3436);            // Soft black
  static const textSecondary = Color(0xFF8E9AAF);           // Muted gray-blue
  static const textTertiary = Color(0xFFB8C4D0);            // Light gray

  // Semantic Colors — Muted, calming
  static const success = Color(0xFF6BBF8A);
  static const warning = Color(0xFFE8C76A);
  static const error = Color(0xFFE07A7A);
  static const info = Color(0xFF7EB8D0);

  // Borders & Dividers — Very subtle
  static const borderLight = Color(0x0A000000);             // 4% black
  static const borderMedium = Color(0x14000000);            // 8% black
  static const divider = Color(0x0A000000);

  // ========== PREMIUM GRADIENTS ==========
  static const gradientPrimary = LinearGradient(
    colors: [Color(0xFF6BBF8A), Color(0xFF52A872)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientAccent = LinearGradient(
    colors: [Color(0xFF6BBF8A), Color(0xFF7EB8D0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientSuccess = LinearGradient(
    colors: [Color(0xFF6BBF8A), Color(0xFF8ED4A5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientGlow = LinearGradient(
    colors: [Color(0xFF6BBF8A), Color(0xFF7EB8D0), Color(0xFF8ED4A5)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const gradientDark = LinearGradient(
    colors: [Color(0xFFF0F4F2), Color(0xFFF8FAF9)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const gradientRing = SweepGradient(
    startAngle: 0.0,
    endAngle: 6.28,
    colors: [Color(0xFF6BBF8A), Color(0xFF7EB8D0), Color(0xFF8ED4A5), Color(0xFF6BBF8A)],
  );

  // ========== SPACING ==========
  static const double spacing1 = 4.0;
  static const double spacing2 = 8.0;
  static const double spacing3 = 12.0;
  static const double spacing4 = 16.0;
  static const double spacing5 = 20.0;
  static const double spacing6 = 24.0;
  static const double spacing7 = 28.0;
  static const double spacing8 = 32.0;
  static const double spacing10 = 40.0;
  static const double spacing12 = 48.0;
  static const double spacing16 = 64.0;
  
  // ========== BORDER RADIUS ==========
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 14.0;
  static const double radiusLarge = 18.0;
  static const double radiusXLarge = 24.0;
  static const double radiusFull = 9999.0;
  
  // ========== SHADOWS ==========
  static final shadowSmall = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  static final shadowMedium = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];
  
  static final shadowLarge = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 32,
      offset: const Offset(0, 8),
    ),
  ];

  // Glow shadows
  static List<BoxShadow> glowShadow(Color color, {double intensity = 0.2}) => [
    BoxShadow(
      color: color.withValues(alpha: intensity),
      blurRadius: 24,
      spreadRadius: 2,
    ),
    BoxShadow(
      color: color.withValues(alpha: intensity * 0.5),
      blurRadius: 48,
      spreadRadius: 4,
    ),
  ];
  
  // ========== ANIMATION ==========
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationVerySlow = Duration(milliseconds: 800);

  static const Curve curveSmooth = Curves.easeOutCubic;
  static const Curve curveSnappy = Curves.easeOutBack;
  static const Curve curveGentle = Curves.easeInOutCubic;
  
  // ========== THEME DATA ==========
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: primaryBackground,
      
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: accent,
        surface: surface,
        error: error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
        onError: Colors.white,
      ),
      
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Inter',
          fontSize: 72,
          fontWeight: FontWeight.w700,
          letterSpacing: -2.0,
          height: 1.0,
          color: textPrimary,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Inter',
          fontSize: 48,
          fontWeight: FontWeight.w600,
          letterSpacing: -1.0,
          height: 1.0,
          color: textPrimary,
        ),
        displaySmall: TextStyle(
          fontFamily: 'Inter',
          fontSize: 34,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          height: 1.0,
          color: textPrimary,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'Inter',
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          height: 1.2,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Inter',
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          height: 1.2,
          color: textPrimary,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          height: 1.3,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Inter',
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.4,
          height: 1.5,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.2,
          height: 1.5,
          color: textSecondary,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.1,
          height: 1.5,
          color: textTertiary,
        ),
        labelLarge: TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: textPrimary,
        ),
        labelMedium: TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: textSecondary,
        ),
        labelSmall: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w500,
          height: 1.3,
          color: textTertiary,
        ),
      ),
      
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
          side: const BorderSide(color: borderLight, width: 1),
        ),
      ),
      
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: textPrimary, size: 24),
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: borderMedium, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: const TextStyle(
          color: textTertiary,
          fontFamily: 'Inter',
        ),
      ),
      
      iconTheme: const IconThemeData(
        color: textPrimary,
        size: 24,
      ),
      
      dividerTheme: const DividerThemeData(
        color: divider,
        thickness: 1,
        space: spacing4,
      ),
    );
  }
  
  // ========== HELPER METHODS ==========
  
  static BoxDecoration get frostedGlassDecoration {
    return BoxDecoration(
      color: surfaceGlass,
      border: Border(
        top: BorderSide(
          color: Colors.black.withValues(alpha: 0.04),
          width: 0.5,
        ),
      ),
    );
  }
  
  static BoxDecoration glassCardDecoration({double radius = radiusLarge}) {
    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderLight, width: 1),
      boxShadow: shadowSmall,
    );
  }

  static BoxDecoration premiumCardDecoration({double radius = radiusLarge}) {
    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderLight, width: 1),
      boxShadow: shadowMedium,
    );
  }
  
  static ImageFilter get frostBlur => ImageFilter.blur(sigmaX: 24, sigmaY: 24);
}
