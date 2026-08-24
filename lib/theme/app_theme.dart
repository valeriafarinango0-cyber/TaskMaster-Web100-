import 'package:flutter/material.dart';

/// Radios de borde Material 3 usados en todo el rediseño visual.
class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 28;
  static const double pill = 999;
}

/// Colores fijos por prioridad de tarea (HU-04), independientes del tema.
class AppColors {
  static const Color prioridadAlta = Color(0xFFFFB4AB);
  static const Color prioridadMedia = Color(0xFFFFCB8E);
  static const Color prioridadBaja = Color(0xFFA8F5B8);
}

/// Tema oscuro Material 3 de TaskMaster (paleta Material You dark theme).
ThemeData construirTemaOscuro() {
  const colorScheme = ColorScheme.dark(
    surface: Color(0xFF1A1A23),
    surfaceContainer: Color(0xFF22222E),
    surfaceContainerHigh: Color(0xFF2A2A38),
    surfaceContainerHighest: Color(0xFF2A2A38),
    onSurface: Color(0xFFE4E2E9),
    outline: Color(0xFF44444F),
    outlineVariant: Color(0xFF2E2E3A),
    primary: Color(0xFFB8C7FF),
    onPrimary: Color(0xFF1B2C6B),
    primaryContainer: Color(0xFF2E4099),
    onPrimaryContainer: Color(0xFFDEE2FF),
    secondary: Color(0xFFC3C5DD),
    onSecondary: Color(0xFF2C2E42),
    tertiary: Color(0xFF80D4E8),
    onTertiary: Color(0xFF003542),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: const Color(0xFF0F0F13),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.primary,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: colorScheme.primary,
      ),
    ),
    cardTheme: CardThemeData(
      color: colorScheme.surfaceContainer,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorScheme.surfaceContainer,
      elevation: 0,
      indicatorColor: colorScheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final seleccionado = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 10,
          fontWeight: seleccionado ? FontWeight.w700 : FontWeight.w500,
          color: seleccionado ? colorScheme.primary : colorScheme.secondary,
        );
      }),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primaryContainer,
      foregroundColor: colorScheme.onPrimaryContainer,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      selectedColor: colorScheme.primaryContainer,
      labelStyle: TextStyle(color: colorScheme.secondary, fontSize: 13),
      secondaryLabelStyle: TextStyle(
        color: colorScheme.onPrimaryContainer,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: colorScheme.outline),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      showDragHandle: true,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colorScheme.surfaceContainerHigh,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      contentTextStyle: TextStyle(color: colorScheme.onSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
    ),
  );
}
