import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';

abstract final class AppTheme {
  // Calm, high-contrast teal seed optimized for readability in light & dark mode.
  static const seed = Color(0xFF0F766E);
  static const highContrastLightPrimary = Color(0xFF005A52);
  static const highContrastDarkPrimary = Color(0xFF5EEAD4);
  static const emergencyRed = Color(0xFFB42318);
  static const successGreen = Color(0xFF157347);
  static const warningAmber = Color(0xFFB45309);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      error: emergencyRed,
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBackground: const Color(0xFFF4F8F7),
      cardColor: Colors.white,
      highContrast: false,
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBackground: const Color(0xFF0E1515),
      cardColor: const Color(0xFF172222),
      highContrast: false,
    );
  }

  static ThemeData get lightHighContrast {
    final base = ColorScheme.fromSeed(
      seedColor: highContrastLightPrimary,
      brightness: Brightness.light,
      error: const Color(0xFF912018),
    );
    final scheme = base.copyWith(
      primary: highContrastLightPrimary,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: const Color(0xFF000000),
      onSurfaceVariant: const Color(0xFF1F2937),
      outline: const Color(0xFF111827),
      outlineVariant: const Color(0xFF374151),
      primaryContainer: const Color(0xFFCCFBF1),
      onPrimaryContainer: const Color(0xFF003832),
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBackground: const Color(0xFFFFFFFF),
      cardColor: const Color(0xFFFFFFFF),
      highContrast: true,
    );
  }

  static ThemeData get darkHighContrast {
    final base = ColorScheme.fromSeed(
      seedColor: highContrastDarkPrimary,
      brightness: Brightness.dark,
      error: const Color(0xFFFFB4AB),
    );
    final scheme = base.copyWith(
      primary: highContrastDarkPrimary,
      onPrimary: const Color(0xFF00201C),
      surface: const Color(0xFF000000),
      onSurface: const Color(0xFFFFFFFF),
      onSurfaceVariant: const Color(0xFFE5E7EB),
      outline: const Color(0xFFFFFFFF),
      outlineVariant: const Color(0xFF9CA3AF),
      primaryContainer: const Color(0xFF115E59),
      onPrimaryContainer: const Color(0xFFFFFFFF),
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBackground: const Color(0xFF000000),
      cardColor: const Color(0xFF0F1717),
      highContrast: true,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBackground,
    required Color cardColor,
    required bool highContrast,
  }) {
    final baseText = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
    ).textTheme;

    final readableText = baseText.copyWith(
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
        height: 1.25,
        color: scheme.onSurface,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.3,
        color: scheme.onSurface,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: scheme.onSurface,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(
        fontSize: 18,
        height: 1.48,
        color: scheme.onSurface,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(
        fontSize: 16,
        height: 1.45,
        color: scheme.onSurface,
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    );

    final borderWidth = highContrast ? 2.0 : 1.0;
    final focusBorderWidth = highContrast ? 3.0 : 2.2;
    final borderColor = highContrast ? scheme.outline : scheme.outlineVariant.withValues(alpha: 0.75);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: readableText,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: highContrast ? 0 : 0.5,
        centerTitle: false,
        toolbarHeight: 64,
        titleTextStyle: readableText.titleLarge?.copyWith(color: scheme.onSurface),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 28),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(AppConstants.minIconTarget, AppConstants.minIconTarget),
          iconSize: 26,
        ),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 64,
        iconColor: scheme.primary,
        titleTextStyle: readableText.titleMedium,
        subtitleTextStyle: readableText.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(AppConstants.cardRadius)),
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, AppConstants.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: readableText.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, AppConstants.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          side: BorderSide(
            color: highContrast ? scheme.primary : scheme.outline,
            width: highContrast ? 2.0 : 1.25,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: readableText.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(52, 52),
          textStyle: readableText.labelLarge,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, 52),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          side: BorderSide(color: borderColor, width: highContrast ? 1.8 : 1.0),
        ),
      ),
      chipTheme: ChipThemeData(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        labelStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: scheme.onSurface),
        side: BorderSide(color: borderColor, width: highContrast ? 1.6 : 1.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: highContrast ? scheme.surface : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        labelStyle: readableText.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        hintStyle: readableText.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: focusBorderWidth),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 82,
        backgroundColor: highContrast ? scaffoldBackground : null,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 28,
            color: isSelected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: readableText.bodyMedium?.copyWith(color: scheme.onInverseSurface),
      ),
    );
  }
}
