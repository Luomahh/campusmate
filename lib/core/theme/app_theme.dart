import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark => _build(Brightness.dark);
  static ThemeData get light => _build(Brightness.light);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final border = isDark ? AppColors.darkCardBorder : AppColors.lightBorder;
    final onBg = isDark ? Colors.white : const Color(0xFF0D1829);
    final sub = isDark ? AppColors.textSecondary : const Color(0xFF64748B);

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: ColorScheme(
        brightness: b,
        primary: AppColors.nyscGreen,
        onPrimary: Colors.white,
        primaryContainer: isDark ? AppColors.darkGreen : AppColors.nyscGreenLight.withOpacity(0.12),
        onPrimaryContainer: AppColors.nyscGreenLight,
        secondary: AppColors.nyscGold,
        onSecondary: Colors.black,
        secondaryContainer: isDark ? const Color(0xFF3D2E00) : const Color(0xFFFFF8DC),
        onSecondaryContainer: AppColors.nyscGoldDark,
        surface: surface,
        onSurface: onBg,
        error: AppColors.error,
        onError: Colors.white,
        outline: border,
        surfaceVariant: card,
        onSurfaceVariant: sub,
      ),
      scaffoldBackgroundColor: bg,
      textTheme: _text(onBg, sub),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: onBg),
        actionsIconTheme: IconThemeData(color: onBg),
        titleTextStyle: GoogleFonts.poppins(
          color: onBg, fontSize: 20, fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: AppColors.nyscGreen.withOpacity(0.18),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => GoogleFonts.inter(
          fontSize: 11,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
          color: s.contains(WidgetState.selected) ? AppColors.nyscGreenLight : sub,
        )),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? AppColors.nyscGreenLight : sub,
          size: 24,
        )),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: AppColors.nyscGreen.withOpacity(0.18),
        selectedIconTheme: const IconThemeData(color: AppColors.nyscGreenLight),
        unselectedIconTheme: IconThemeData(color: sub),
        selectedLabelTextStyle: GoogleFonts.inter(
          color: AppColors.nyscGreenLight, fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: GoogleFonts.inter(color: sub),
      ),
      drawerTheme: DrawerThemeData(backgroundColor: surface, elevation: 0),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: AppColors.nyscGreen.withOpacity(0.22),
        disabledColor: card,
        labelStyle: GoogleFonts.inter(fontSize: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.nyscGreen, width: 2),
        ),
        labelStyle: GoogleFonts.inter(color: sub),
        hintStyle: GoogleFonts.inter(color: AppColors.textTertiary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.nyscGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.nyscGreen,
          side: const BorderSide(color: AppColors.nyscGreen),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.nyscGreen,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1),
      listTileTheme: ListTileThemeData(iconColor: sub),
    );
  }

  static TextTheme _text(Color base, Color sub) => TextTheme(
        displayLarge: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: base, fontSize: 56),
        displayMedium: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: base, fontSize: 44),
        displaySmall: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: base, fontSize: 36),
        headlineLarge: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: base, fontSize: 32),
        headlineMedium: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: base, fontSize: 28),
        headlineSmall: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: base, fontSize: 24),
        titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: base, fontSize: 20),
        titleMedium: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: base, fontSize: 16),
        titleSmall: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: base, fontSize: 14),
        bodyLarge: GoogleFonts.inter(fontWeight: FontWeight.w400, color: base, fontSize: 16),
        bodyMedium: GoogleFonts.inter(fontWeight: FontWeight.w400, color: sub, fontSize: 14),
        bodySmall: GoogleFonts.inter(fontWeight: FontWeight.w400, color: sub, fontSize: 12),
        labelLarge: GoogleFonts.inter(fontWeight: FontWeight.w600, color: base, fontSize: 14),
        labelMedium: GoogleFonts.inter(fontWeight: FontWeight.w500, color: sub, fontSize: 12),
        labelSmall: GoogleFonts.inter(fontWeight: FontWeight.w500, color: sub, fontSize: 11),
      );
}
