import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bioevera brand theme — a natural, herbal-green identity shared with the
/// bioevera.com storefront (see frontend/app/globals.css for the source
/// palette). Inter carries body copy, Playfair Display carries the brand
/// voice in display/headline text, mirroring the web app.
class AppTheme {
  AppTheme._();

  // --- Brand palette -------------------------------------------------
  static const Color primaryColor = Color(0xFF5F7D45); // --primary
  static const Color primaryDark = Color(0xFF4A6435); // --primary-dark
  static const Color primaryLight = Color(0xFFA9C48C); // --primary-light
  static const Color primaryForeground = Color(0xFFFFFFFF);

  static const Color brand = Color(0xFF33482B); // --brand
  static const Color brandDark = Color(0xFF24331E); // --brand-dark
  static const Color brandInk = Color(0xFF263420); // --brand-ink

  static const Color secondaryColor = primaryColor;
  static const Color accentColor = Color(0xFFF59E0B);
  static const Color dangerColor = Color(0xFFEF4444);
  static const Color successColor = Color(0xFF5F7D45);
  static const Color warningColor = Color(0xFFF59E0B);

  // --- Natural / sage-tinted surfaces (matches web hero/nav/footer) --
  static const Color cream = Color(0xFFF5F7EE);
  static const Color creamSoft = Color(0xFFFBFCF7);
  static const Color creamDeep = Color(0xFFECF0E1);
  static const Color borderColor = Color(0xFFDBE3CD);

  static const Color lightBg = cream;
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = brandInk;
  static const Color lightSubtext = Color(0xFF5B6B54);

  static const Color darkBg = Color(0xFF161F10);
  static const Color darkCard = Color(0xFF1F2A19);
  static const Color darkText = Color(0xFFF3F5EC);
  static const Color darkSubtext = Color(0xFFC3CDB6);
  static const Color darkBorder = Color(0xFF344029);

  static TextTheme _buildTextTheme(Color titleColor, Color bodyColor) {
    final base = GoogleFonts.interTextTheme();
    return base
        .copyWith(
          displayLarge: GoogleFonts.playfairDisplay(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
          displayMedium: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
          displaySmall: GoogleFonts.playfairDisplay(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
          headlineLarge: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
          headlineMedium: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
          headlineSmall: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
          titleLarge: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
          titleMedium: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
          titleSmall: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
          bodyLarge: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.normal,
            color: bodyColor,
          ),
          bodyMedium: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: bodyColor,
          ),
          bodySmall: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.normal,
            color: bodyColor,
          ),
          labelLarge: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: titleColor,
          ),
          labelMedium: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: titleColor,
          ),
          labelSmall: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: titleColor,
          ),
        );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: lightBg,
      splashColor: primaryLight.withValues(alpha: 0.25),
      highlightColor: primaryLight.withValues(alpha: 0.12),
      appBarTheme: AppBarTheme(
        backgroundColor: creamSoft,
        surfaceTintColor: creamSoft,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: lightText),
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: lightText,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: _buildTextTheme(lightText, lightSubtext),
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        onPrimary: primaryForeground,
        secondary: primaryDark,
        onSecondary: primaryForeground,
        surface: lightCard,
        onSurface: lightText,
        error: dangerColor,
        tertiary: accentColor,
        outline: borderColor,
      ),
      dividerColor: borderColor,
      cardTheme: CardThemeData(
        color: lightCard,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: creamDeep,
        selectedColor: primaryLight,
        labelStyle: GoogleFonts.inter(color: brandInk, fontWeight: FontWeight.w600, fontSize: 12),
        side: BorderSide(color: borderColor),
        shape: const StadiumBorder(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: primaryForeground,
          disabledBackgroundColor: primaryLight,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: brand,
          side: const BorderSide(color: primaryColor, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryDark,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: primaryForeground,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: lightCard,
        selectedItemColor: primaryColor,
        unselectedItemColor: lightSubtext,
        selectedLabelStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryColor,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryColor : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryLight : borderColor,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: brandInk,
        contentTextStyle: GoogleFonts.inter(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: dangerColor),
        ),
        labelStyle: GoogleFonts.inter(color: lightSubtext),
        hintStyle: GoogleFonts.inter(color: lightSubtext),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  static ThemeData get darkTheme {
    const bg = darkBg;
    const card = darkCard;
    const text = darkText;
    const subtext = darkSubtext;
    const border = darkBorder;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryLight,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: card,
        surfaceTintColor: card,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: text),
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: _buildTextTheme(text, subtext),
      colorScheme: const ColorScheme.dark(
        primary: primaryLight,
        onPrimary: brandDark,
        secondary: primaryColor,
        onSecondary: Colors.white,
        surface: card,
        onSurface: text,
        error: dangerColor,
        tertiary: accentColor,
        outline: border,
      ),
      dividerColor: border,
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF283420),
        selectedColor: primaryColor,
        labelStyle: GoogleFonts.inter(color: text, fontWeight: FontWeight.w600, fontSize: 12),
        side: const BorderSide(color: border),
        shape: const StadiumBorder(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryLight,
          foregroundColor: brandDark,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryLight,
          side: const BorderSide(color: primaryLight, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryLight,
        foregroundColor: brandDark,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card,
        selectedItemColor: primaryLight,
        unselectedItemColor: subtext,
        selectedLabelStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryLight,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: primaryLight,
        contentTextStyle: GoogleFonts.inter(color: brandDark),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryLight, width: 1.6),
        ),
        hintStyle: GoogleFonts.inter(color: subtext),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
