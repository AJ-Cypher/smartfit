import 'package:material_ui/material_ui.dart';

/// Paleta roja: claro = rojo y blanco, oscuro = rojo y negro.
class AppTheme {
  static const _red = Color(0xFFD32F2F);

  static ThemeData light() {
    final cs = ColorScheme.fromSeed(seedColor: _red, brightness: Brightness.light)
        .copyWith(
      primary: _red,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFFFDAD6),
      onPrimaryContainer: const Color(0xFF410002),
      secondaryContainer: const Color(0xFFFFE4E1),
      onSecondaryContainer: const Color(0xFF5C1A17),
      tertiary: const Color(0xFF8E0000),
      onTertiary: Colors.white,
      surface: Colors.white,
      onSurface: const Color(0xFF1B1B1B),
      surfaceContainerLow: const Color(0xFFFFF8F7),
      surfaceContainerHigh: const Color(0xFFF7EDEC),
      surfaceContainerHighest: const Color(0xFFF0E2E0),
      outlineVariant: const Color(0xFFE6D5D3),
    );
    return _build(cs);
  }

  static ThemeData dark() {
    final cs = ColorScheme.fromSeed(seedColor: _red, brightness: Brightness.dark)
        .copyWith(
      primary: const Color(0xFFE53935),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFF4A0F0F),
      onPrimaryContainer: const Color(0xFFFFDAD6),
      secondaryContainer: const Color(0xFF3A1B1B),
      onSecondaryContainer: const Color(0xFFFFDAD6),
      tertiary: const Color(0xFF8E0000),
      onTertiary: Colors.white,
      surface: const Color(0xFF0B0B0B),
      onSurface: const Color(0xFFF2F2F2),
      surfaceContainerLow: const Color(0xFF141414),
      surfaceContainerHigh: const Color(0xFF1F1F1F),
      surfaceContainerHighest: const Color(0xFF2A2A2A),
      outlineVariant: const Color(0xFF3A3A3A),
    );
    return _build(cs);
  }

  static ThemeData _build(ColorScheme cs) => ThemeData(
        useMaterial3: true,
        colorScheme: cs,
        scaffoldBackgroundColor: cs.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: cs.surface,
          foregroundColor: cs.onSurface,
          surfaceTintColor: Colors.transparent,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: cs.surfaceContainerLow,
          indicatorColor: cs.primaryContainer,
        ),
      );
}
