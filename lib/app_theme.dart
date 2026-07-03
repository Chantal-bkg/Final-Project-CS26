import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ==================== DESIGN TOKENS ====================

class AppColors {
  // Identité de marque
  static const brandPrimary = Color(0xFFED7F10);
  static const brandPrimaryDark = Color(0xFFC6690D);
  static const brandPrimarySoft = Color(0xFFFFF3E6);
  static const brandGold = Color(0xFFD99A2B);
  
  // Sémantique
  static const brandLeaf = Color(0xFF2F7D4A);
  static const brandLeafSoft = Color(0xFFEAF6EF);
  static const brandDanger = Color(0xFFC93A2B);
  static const brandDangerSoft = Color(0xFFFDECEA);
  static const brandInfo = Color(0xFF2F5D7C);
  static const brandInfoSoft = Color(0xFFEFF4F8);
  
  // Base
  static const brandInk = Color(0xFF1C1714);
  static const brandMuted = Color(0xFF71675F);
  static const brandLine = Color(0xFFE8DDD3);
  static const brandCanvas = Color(0xFFFFF9F3);
  static const brandSurface = Color(0xFFFFFCF8);
  
  // Utilitaires
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const disabled = Color(0xFFC9BEB3);
}

class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
  
  // Anciens tokens (compatibilité)
  static const space2 = 2.0;
  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space20 = 20.0;
  static const space24 = 24.0;
  static const space32 = 32.0;
}

class AppRadius {
  static const xs = 6.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const pill = 999.0;
  
  // Anciens tokens (compatibilité)
  static const radius8 = 8.0;
  static const radius12 = 12.0;
  static const radius16 = 16.0;
  static const radius24 = 24.0;
}

class AppShadows {
  // Ombres subtiles et professionnelles
  static final card = [
    BoxShadow(
      color: AppColors.brandInk.withValues(alpha: 0.06),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: AppColors.brandInk.withValues(alpha: 0.03),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static final floating = [
    BoxShadow(
      color: AppColors.brandInk.withValues(alpha: 0.12),
      blurRadius: 28,
      offset: const Offset(0, 12),
    ),
    BoxShadow(
      color: AppColors.brandInk.withValues(alpha: 0.05),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static final pressed = [
    BoxShadow(
      color: AppColors.brandInk.withValues(alpha: 0.08),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static final hover = [
    BoxShadow(
      color: AppColors.brandInk.withValues(alpha: 0.1),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static final input = [
    BoxShadow(
      color: AppColors.brandInk.withValues(alpha: 0.04),
      blurRadius: 12,
      offset: const Offset(0, 2),
    ),
  ];
}

// ==================== TYPOGRAPHY ====================

class AppTextStyles {
  // Hero title (intro, splash)
  static const heroTitle = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w900,
    height: 1.08,
    color: AppColors.brandInk,
    letterSpacing: -0.5,
  );

  // Page title (header principal)
  static const pageTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: AppColors.brandInk,
  );

  // Section title (sous-titres importants)
  static const sectionTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    height: 1.25,
    color: AppColors.brandInk,
  );

  // Card title (titres de cartes)
  static const cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.brandInk,
  );

  // Subtitle (sous-titres de cartes)
  static const subtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.brandInk,
  );

  // Body text (contenu principal)
  static const body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.45,
    color: AppColors.brandInk,
  );

  // Body small (contenu compact)
  static const bodySmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.brandInk,
  );

  // Meta (informations secondaires)
  static const meta = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.brandMuted,
  );

  // Meta small
  static const metaSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.brandMuted,
  );

  // Price/emphasis
  static const price = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: AppColors.brandGold,
  );

  static const priceSmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: AppColors.brandGold,
  );

  // Label (étiquettes)
  static const label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.brandInk,
  );

  // Caption (très petit texte)
  static const caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.2,
    color: AppColors.brandMuted,
  );

  // Button text (boutons)
  static const buttonLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: AppColors.white,
  );

  static const buttonMedium = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: AppColors.white,
  );

  static const buttonSmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.white,
  );
}

// ==================== GRADIENTS ====================

class AppGradients {
  // CTA principal
  static const ctaPrimary = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.brandPrimary, AppColors.brandGold],
  );
  static const cta = ctaPrimary;

  // Surface subtile
  static const surface = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.brandSurface, Color(0xFFFFF4EA)],
  );

  // Hero image overlay
  static const heroOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x00000000),
      Color(0x33000000),
    ],
  );

  // Background subtil
  static const backgroundSubtle = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.brandCanvas,
      Color(0xFFFFF5ED),
    ],
  );

  // Accent leaf
  static const leafAccent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.brandLeaf, Color(0xFF3FA053)],
  );

  // Accent danger
  static const dangerAccent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.brandDanger, Color(0xFFD74432)],
  );
}

// ==================== ANIMATIONS ====================

class AppDurations {
  static const Duration instant = Duration(milliseconds: 0);
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);
}

class AppCurves {
  static const easeInOutSmooth = Curves.easeInOutCubic;
  static const easeOutSmooth = Curves.easeOutCubic;
  static const easeInSmooth = Curves.easeInCubic;
  static const bounce = Curves.elasticOut;
  static const snappy = Curves.easeOutBack;
}

// ==================== THEME ====================

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brandPrimary,
      brightness: Brightness.light,
      primary: AppColors.brandPrimary,
      secondary: AppColors.brandGold,
      surface: AppColors.brandSurface,
      error: AppColors.brandDanger,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: AppColors.brandCanvas,
      colorScheme: scheme,
      
      // AppBar - Premium & épuré
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.brandSurface,
        foregroundColor: AppColors.brandInk,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 1,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          color: AppColors.brandInk,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
        iconTheme: IconThemeData(
          color: AppColors.brandInk,
          size: 24,
        ),
      ),

      // Bottom Navigation - Moderne
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.brandSurface,
        selectedItemColor: AppColors.brandPrimary,
        unselectedItemColor: AppColors.brandMuted,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),

      // Input Fields - Premium
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.brandSurface,
        hintStyle: const TextStyle(
          color: AppColors.brandMuted,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: const TextStyle(
          color: AppColors.brandInk,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: AppColors.brandPrimary,
        suffixIconColor: AppColors.brandMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(
            color: AppColors.brandLine,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(
            color: AppColors.brandLine,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(
            color: AppColors.brandPrimary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(
            color: AppColors.brandDanger,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(
            color: AppColors.brandDanger,
            width: 1.5,
          ),
        ),
        errorStyle: const TextStyle(
          color: AppColors.brandDanger,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        errorMaxLines: 2,
      ),

      // Snack Bar - Moderne
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.brandInk,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        elevation: 8,
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.brandSurface,
        selectedColor: AppColors.brandPrimarySoft,
        disabledColor: Color(0xFFEEEEEE),
        side: const BorderSide(color: AppColors.brandLine),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        labelStyle: const TextStyle(
          color: AppColors.brandInk,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        showCheckmark: true,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.brandSurface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        contentTextStyle: const TextStyle(
          color: AppColors.brandInk,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        titleTextStyle: const TextStyle(
          color: AppColors.brandInk,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),

      // FloatingActionButton
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Colors.white,
        elevation: 8,
        highlightElevation: 12,
      ),
    );
  }
}
