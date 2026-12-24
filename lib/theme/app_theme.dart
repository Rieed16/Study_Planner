import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Pilihan preset tema aplikasi.
enum AppThemePreset {
  cozy('cozy', 'Cozy Study', 'Hangat & tenang'),
  forest('forest', 'Forest Calm', 'Sejuk hijau daun'),
  ocean('ocean', 'Ocean Mist', 'Fokus & jernih'),
  pastel('pastel', 'Pastel Soft', 'Ceria & lembut');

  const AppThemePreset(this.storageKey, this.label, this.tagline);

  final String storageKey;
  final String label;
  final String tagline;

  static AppThemePreset fromKey(String? key) {
    return AppThemePreset.values.firstWhere(
      (preset) => preset.storageKey == key,
      orElse: () => AppThemePreset.cozy,
    );
  }
}

/// Konfigurasi ThemeData untuk seluruh preset tema.
class AppTheme {
  AppTheme._();

  static ThemeData getLightTheme(AppThemePreset preset) {
    return switch (preset) {
      AppThemePreset.cozy => _cozyLightTheme,
      AppThemePreset.forest => _forestLightTheme,
      AppThemePreset.ocean => _oceanLightTheme,
      AppThemePreset.pastel => lightTheme,
    };
  }

  static ThemeData getDarkTheme(AppThemePreset preset) {
    return switch (preset) {
      AppThemePreset.cozy => _cozyDarkTheme,
      AppThemePreset.forest => _forestDarkTheme,
      AppThemePreset.ocean => _oceanDarkTheme,
      AppThemePreset.pastel => darkTheme,
    };
  }

  static ThemeData get _forestLightTheme => _buildPaletteTheme(
        brightness: Brightness.light,
        background: const Color(0xFFEDF3EE),
        surface: const Color(0xFFF7FAF7),
        border: const Color(0xFFC9DACD),
        primary: const Color(0xFF23533A),
        onPrimary: const Color(0xFFF7FAF7),
        primaryContainer: const Color(0xFFD1E2D6),
        textPrimary: const Color(0xFF172B20),
        textSecondary: const Color(0xFF4B6355),
        error: const Color(0xFFA34232),
        palette: StudyPalette.forestLight,
      );

  static ThemeData get _forestDarkTheme => _buildPaletteTheme(
        brightness: Brightness.dark,
        background: const Color(0xFF101914),
        surface: const Color(0xFF17241D),
        border: const Color(0xFF2A4234),
        primary: const Color(0xFF66B88A),
        onPrimary: const Color(0xFF101914),
        primaryContainer: const Color(0xFF1F382A),
        textPrimary: const Color(0xFFE3EFE7),
        textSecondary: const Color(0xFF99B3A3),
        error: const Color(0xFFE07A66),
        palette: StudyPalette.forestDark,
      );

  static ThemeData get _oceanLightTheme => _buildPaletteTheme(
        brightness: Brightness.light,
        background: const Color(0xFFEDF2F4),
        surface: const Color(0xFFF7FAFB),
        border: const Color(0xFFCBDBE1),
        primary: const Color(0xFF2C5F6E),
        onPrimary: const Color(0xFFF7FAFB),
        primaryContainer: const Color(0xFFD4E5EB),
        textPrimary: const Color(0xFF1A2B33),
        textSecondary: const Color(0xFF4F6670),
        error: const Color(0xFFA84C42),
        palette: StudyPalette.oceanLight,
      );

  static ThemeData get _oceanDarkTheme => _buildPaletteTheme(
        brightness: Brightness.dark,
        background: const Color(0xFF0F171B),
        surface: const Color(0xFF162228),
        border: const Color(0xFF28404C),
        primary: const Color(0xFF6EB4C7),
        onPrimary: const Color(0xFF0F171B),
        primaryContainer: const Color(0xFF1D3540),
        textPrimary: const Color(0xFFE3EEF2),
        textSecondary: const Color(0xFF96B0BC),
        error: const Color(0xFFE08075),
        palette: StudyPalette.oceanDark,
      );

  static ThemeData _buildPaletteTheme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color border,
    required Color primary,
    required Color onPrimary,
    required Color primaryContainer,
    required Color textPrimary,
    required Color textSecondary,
    required Color error,
    required StudyPalette palette,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: textPrimary,
      secondary: primaryContainer,
      onSecondary: textPrimary,
      error: error,
      onError: brightness == Brightness.light ? Colors.white : background,
      surface: surface,
      onSurface: textPrimary,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [palette],
      scaffoldBackgroundColor: background,
      dividerColor: border,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: textPrimary),
        shape: Border(bottom: BorderSide(color: border, width: 1)),
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: border, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        selectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
        unselectedLabelStyle: const TextStyle(fontSize: 11.5),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: brightness == Brightness.light ? textPrimary : surface,
        contentTextStyle: TextStyle(
          color: brightness == Brightness.light ? surface : textPrimary,
          fontSize: 14,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: brightness == Brightness.dark
              ? BorderSide(color: border)
              : BorderSide.none,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: TextStyle(color: textSecondary),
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
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: primaryContainer,
        labelStyle: TextStyle(color: textPrimary, fontSize: 13),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      textTheme: TextTheme(
        headlineSmall:
            TextStyle(color: textPrimary, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
        bodySmall: TextStyle(color: textSecondary),
      ),
    );
  }

  // ==================== COZY STUDY THEMES ====================

  static ThemeData get _cozyLightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.cozyLightPrimary,
      onPrimary: AppColors.cozyLightSurface,
      primaryContainer: AppColors.cozyLightPrimarySoft,
      onPrimaryContainer: AppColors.cozyLightText,
      secondary: AppColors.cozyLightSecondary,
      onSecondary: AppColors.cozyLightText,
      error: AppColors.error,
      onError: Colors.white,
      surface: AppColors.cozyLightSurface,
      onSurface: AppColors.cozyLightText,
      outline: AppColors.cozyLightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      extensions: const [StudyPalette.cozyLight],
      scaffoldBackgroundColor: AppColors.cozyLightBackground,
      dividerColor: AppColors.cozyLightBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cozyLightBackground,
        foregroundColor: AppColors.cozyLightText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.cozyLightText,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: AppColors.cozyLightText),
        shape: Border(
          bottom: BorderSide(color: AppColors.cozyLightBorder, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cozyLightSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cozyLightBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.cozyLightPrimary,
          foregroundColor: AppColors.cozyLightSurface,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.cozyLightPrimary,
          foregroundColor: AppColors.cozyLightSurface,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.cozyLightPrimary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: AppColors.cozyLightBorder, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.cozyLightPrimary,
        foregroundColor: AppColors.cozyLightSurface,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.cozyLightSurface,
        selectedItemColor: AppColors.cozyLightPrimary,
        unselectedItemColor: AppColors.cozyLightTextMuted,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontSize: 12),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.cozyLightText,
        contentTextStyle:
            const TextStyle(color: AppColors.cozyLightSurface, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cozyLightSurface,
        labelStyle: const TextStyle(color: AppColors.cozyLightTextMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cozyLightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cozyLightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.cozyLightPrimary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cozyLightSurface,
        selectedColor: AppColors.cozyLightPrimarySoft,
        labelStyle:
            const TextStyle(color: AppColors.cozyLightText, fontSize: 13),
        side: const BorderSide(color: AppColors.cozyLightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: AppColors.cozyLightText,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: AppColors.cozyLightText,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: AppColors.cozyLightText,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: AppColors.cozyLightText),
        bodyMedium: TextStyle(color: AppColors.cozyLightTextMuted),
      ),
    );
  }

  static ThemeData get _cozyDarkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.cozyDarkPrimary,
      onPrimary: AppColors.cozyDarkBackground,
      primaryContainer: AppColors.cozyDarkPrimarySoft,
      onPrimaryContainer: AppColors.cozyDarkText,
      secondary: AppColors.cozyDarkPrimarySoft,
      onSecondary: AppColors.cozyDarkText,
      error: Color(0xFFFB923C),
      onError: AppColors.cozyDarkBackground,
      surface: AppColors.cozyDarkSurface,
      onSurface: AppColors.cozyDarkText,
      outline: AppColors.cozyDarkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      extensions: const [StudyPalette.cozyDark],
      scaffoldBackgroundColor: AppColors.cozyDarkBackground,
      dividerColor: AppColors.cozyDarkBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cozyDarkSurface,
        foregroundColor: AppColors.cozyDarkText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.cozyDarkText,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: AppColors.cozyDarkText),
        shape: Border(
          bottom: BorderSide(color: AppColors.cozyDarkBorder, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cozyDarkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cozyDarkBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.cozyDarkPrimary,
          foregroundColor: AppColors.cozyDarkBackground,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.cozyDarkPrimary,
          foregroundColor: AppColors.cozyDarkBackground,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.cozyDarkPrimary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: AppColors.cozyDarkBorder, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.cozyDarkPrimary,
        foregroundColor: AppColors.cozyDarkBackground,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.cozyDarkSurface,
        selectedItemColor: AppColors.cozyDarkPrimary,
        unselectedItemColor: AppColors.cozyDarkTextMuted,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontSize: 12),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.cozyDarkSurfaceElevated,
        contentTextStyle:
            const TextStyle(color: AppColors.cozyDarkText, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.cozyDarkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cozyDarkSurfaceElevated,
        labelStyle: const TextStyle(color: AppColors.cozyDarkTextMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cozyDarkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cozyDarkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.cozyDarkPrimary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cozyDarkSurfaceElevated,
        selectedColor: AppColors.cozyDarkPrimarySoft,
        labelStyle: const TextStyle(color: AppColors.cozyDarkText, fontSize: 13),
        secondaryLabelStyle:
            const TextStyle(color: AppColors.cozyDarkPrimary, fontSize: 13),
        side: const BorderSide(color: AppColors.cozyDarkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: AppColors.cozyDarkText,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: AppColors.cozyDarkText,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: AppColors.cozyDarkText,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: AppColors.cozyDarkText),
        bodyMedium: TextStyle(color: AppColors.cozyDarkTextMuted),
      ),
    );
  }

  // ==================== PASTEL MODERN THEMES (TERSIMPAN) ====================

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.pastelBlue,
      brightness: Brightness.light,
      primary: AppColors.pastelBlue,
      onPrimary: AppColors.textDark,
      secondary: AppColors.pastelPink,
      onSecondary: AppColors.textDark,
      tertiary: AppColors.pastelCyan,
      onTertiary: AppColors.textDark,
      error: AppColors.pastelCoral,
      onError: AppColors.textDark,
      surface: AppColors.lightSurface,
      onSurface: AppColors.textDark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      extensions: const [StudyPalette.pastelLight],
      scaffoldBackgroundColor: AppColors.lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.pastelBlue,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.textDark,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: AppColors.textDark),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.pastelBlue,
          foregroundColor: AppColors.textDark,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.pastelBlue,
          foregroundColor: AppColors.textDark,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.pastelBlue,
        foregroundColor: AppColors.textDark,
        elevation: 2,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedItemColor: AppColors.textDark,
        unselectedItemColor: AppColors.textMuted,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontSize: 12),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        labelStyle: const TextStyle(color: AppColors.textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.textDark, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedColor: AppColors.pastelPink,
        labelStyle: const TextStyle(color: AppColors.textDark, fontSize: 13),
        side: const BorderSide(color: AppColors.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: AppColors.textDark),
        bodyMedium: TextStyle(color: AppColors.textMuted),
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.pastelBlue,
      brightness: Brightness.dark,
      primary: AppColors.pastelBlue,
      onPrimary: AppColors.textDark,
      secondary: AppColors.pastelPink,
      onSecondary: AppColors.textDark,
      tertiary: AppColors.pastelCyan,
      onTertiary: AppColors.textDark,
      error: AppColors.pastelCoral,
      onError: AppColors.textDark,
      surface: AppColors.darkSurface,
      onSurface: AppColors.textLight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      extensions: const [StudyPalette.pastelDark],
      scaffoldBackgroundColor: AppColors.darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.textLight,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.textLight,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: AppColors.textLight),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.pastelBlue,
          foregroundColor: AppColors.textDark,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.pastelBlue,
          foregroundColor: AppColors.textDark,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.pastelBlue,
        foregroundColor: AppColors.textDark,
        elevation: 2,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.pastelBlue,
        unselectedItemColor: AppColors.textLightMuted,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontSize: 12),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceElevated,
        labelStyle: const TextStyle(color: AppColors.textLightMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.pastelBlue, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurfaceElevated,
        selectedColor: AppColors.pastelPink,
        labelStyle: const TextStyle(color: AppColors.textLight, fontSize: 13),
        secondaryLabelStyle:
            const TextStyle(color: AppColors.textDark, fontSize: 13),
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: AppColors.textLight,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: AppColors.textLight,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: AppColors.textLight,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: AppColors.textLight),
        bodyMedium: TextStyle(color: AppColors.textLightMuted),
      ),
    );
  }
}
