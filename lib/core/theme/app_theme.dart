import 'package:flutter/material.dart';

/// Palet warna, gradasi, shadow, dan tema ActionVerse sesuai desain Figma & PRD.
class AppTheme {
  AppTheme._();

  // Colors from Figma
  static const Color scaffoldBg = Color(0xFFFFF5F8);
  static const Color bgTop = Color(0xFFFFFFFF);
  static const Color bgBottom = Color(0xFFF9DCE4);

  static const Color gradientStart = Color(0xFFE08291);
  static const Color gradientMid = Color(0xFFCA82A4);
  static const Color gradientEnd = Color(0xFFA881BC);

  static const Color pinkAccent = Color(0xFFE6808D);
  static const Color pinkText = Color(0xFFDD618B);
  static const Color pinkBorder = Color(0xFFD98298);
  static const Color pinkLink = Color(0xFFE9848F);
  static const Color navActive = Color(0xFFE5848B);
  static const Color bannerBg = Color(0xFFEFC9D2);
  static const Color categoryCircleBg = Color(0xFFF7E8EC);
  static const Color placeholderBg = Color(0xFFEBEBEB);
  static const Color inputBg = Color(0xFFFCFDFD);
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color mutedText = Color(0xFF757575);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [gradientStart, gradientMid, gradientEnd],
  );

  static const LinearGradient softBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bgBottom],
  );

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.16),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ];

  static BoxDecoration get stickyHeaderDecoration => BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: pinkBorder.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      );

  static BoxDecoration borderedCardDecoration({
    bool isSelected = true,
    double radius = 20,
  }) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: isSelected ? Border.all(color: pinkBorder, width: 2.2) : null,
      boxShadow: softShadow,
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: scaffoldBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: pinkAccent,
        primary: pinkAccent,
        secondary: gradientEnd,
        surface: Colors.white,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: darkText,
        centerTitle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: pinkBorder.withValues(alpha: 0.45)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: pinkBorder.withValues(alpha: 0.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: pinkAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFC62828), width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFC62828), width: 1.5),
        ),
      ),
    );
  }
}
