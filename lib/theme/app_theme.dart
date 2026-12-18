import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  static const Color acikAnaRenk = Color(0xFFB5482C);
  static const Color acikIkincilRenk = Color(0xFFC98A2B);
  static const Color acikBasariRenk = Color(0xFF4B6B53);
  static const Color acikArkaPlan = Color(0xFFFAF6F0);
  static const Color acikKartYuzeyi = Color(0xFFFFFDF9);
  static const Color acikMetin = Color(0xFF2B1E17);
  static const Color acikIkincilMetin = Color(0xFF6E5A4F);

  static const Color koyuAnaRenk = Color(0xFFE07356);
  static const Color koyuIkincilRenk = Color(0xFFE2AC4F);
  static const Color koyuBasariRenk = Color(0xFF7EA888);
  static const Color koyuArkaPlan = Color(0xFF1A130F);
  static const Color koyuKartYuzeyi = Color(0xFF261D17);
  static const Color koyuMetin = Color(0xFFF4ECE2);
  static const Color koyuIkincilMetin = Color(0xFFBBA99B);

  static TextTheme _yaziTipiOlustur(
    TextTheme temel,
    Color anaMetin,
    Color ikincilMetin,
  ) {
    GoogleFonts.config.allowRuntimeFetching = false;

    final govdeFont = GoogleFonts.nunito().fontFamily;
    final govdeKalinFont = GoogleFonts.nunito(fontWeight: FontWeight.w700)
        .fontFamily;
    final baslikFont = GoogleFonts.merriweather(fontWeight: FontWeight.w700)
        .fontFamily;

    final govde = temel.apply(
      fontFamily: govdeFont,
      bodyColor: anaMetin,
      displayColor: anaMetin,
    );

    return govde.copyWith(
      headlineLarge: govde.headlineLarge?.copyWith(
        fontFamily: baslikFont,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: govde.headlineMedium?.copyWith(
        fontFamily: baslikFont,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: govde.headlineSmall?.copyWith(
        fontFamily: baslikFont,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: govde.titleLarge?.copyWith(
        fontFamily: baslikFont,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: govde.titleMedium?.copyWith(
        fontFamily: govdeKalinFont,
        fontWeight: FontWeight.w700,
      ),
      bodySmall: govde.bodySmall?.copyWith(color: ikincilMetin),
      labelMedium: govde.labelMedium?.copyWith(color: ikincilMetin),
    );
  }

  static ThemeData acikTema() {
    GoogleFonts.config.allowRuntimeFetching = false;

    final renkSemasi = ColorScheme.fromSeed(
      seedColor: acikAnaRenk,
      brightness: Brightness.light,
      primary: acikAnaRenk,
      secondary: acikIkincilRenk,
      tertiary: acikBasariRenk,
      surface: acikKartYuzeyi,
      onSurface: acikMetin,
    );

    final baslikFont = GoogleFonts.merriweather(fontWeight: FontWeight.w700)
        .fontFamily;
    final butonFont = GoogleFonts.nunito(fontWeight: FontWeight.w700)
        .fontFamily;

    return ThemeData(
      useMaterial3: true,
      colorScheme: renkSemasi,
      scaffoldBackgroundColor: acikArkaPlan,
      textTheme: _yaziTipiOlustur(
        ThemeData.light().textTheme,
        acikMetin,
        acikIkincilMetin,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: acikArkaPlan,
        foregroundColor: acikMetin,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: baslikFont,
          color: acikMetin,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: acikKartYuzeyi,
        elevation: 1.5,
        shadowColor: acikMetin.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: acikMetin.withValues(alpha: 0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: acikKartYuzeyi,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: acikMetin.withValues(alpha: 0.16)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: acikMetin.withValues(alpha: 0.16)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: acikAnaRenk, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: renkSemasi.error, width: 1.4),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: acikAnaRenk,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: butonFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: acikKartYuzeyi,
        selectedItemColor: acikAnaRenk,
        unselectedItemColor: acikIkincilMetin,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData koyuTema() {
    GoogleFonts.config.allowRuntimeFetching = false;

    final renkSemasi = ColorScheme.fromSeed(
      seedColor: koyuAnaRenk,
      brightness: Brightness.dark,
      primary: koyuAnaRenk,
      secondary: koyuIkincilRenk,
      tertiary: koyuBasariRenk,
      surface: koyuKartYuzeyi,
      onSurface: koyuMetin,
    );

    final baslikFont = GoogleFonts.merriweather(fontWeight: FontWeight.w700)
        .fontFamily;
    final butonFont = GoogleFonts.nunito(fontWeight: FontWeight.w700)
        .fontFamily;

    return ThemeData(
      useMaterial3: true,
      colorScheme: renkSemasi,
      scaffoldBackgroundColor: koyuArkaPlan,
      textTheme: _yaziTipiOlustur(
        ThemeData.dark().textTheme,
        koyuMetin,
        koyuIkincilMetin,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: koyuArkaPlan,
        foregroundColor: koyuMetin,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: baslikFont,
          color: koyuMetin,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: koyuKartYuzeyi,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: koyuMetin.withValues(alpha: 0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: koyuKartYuzeyi,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: koyuMetin.withValues(alpha: 0.16)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: koyuMetin.withValues(alpha: 0.16)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: koyuAnaRenk, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: koyuAnaRenk,
          foregroundColor: koyuArkaPlan,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: butonFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: koyuKartYuzeyi,
        selectedItemColor: koyuAnaRenk,
        unselectedItemColor: koyuIkincilMetin,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
