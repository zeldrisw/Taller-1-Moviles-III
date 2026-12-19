// ============================================================================
// ARCHIVO: lib/theme/app_theme.dart
// TEMA: 2.2.5 Personalización de temas
// QUÉ ES: la identidad visual de QuitoFlix en UN solo lugar: colores,
//   textos y estilo de AppBar, SnackBar, bottom sheets y botones.
// DE DÓNDE SALEN LOS COLORES: del color de marca (azul #14213D) con
//   ColorScheme.fromSeed, que genera toda la paleta clara y oscura.
// QUIÉN LO USA: app.dart (theme, darkTheme, themeMode) y cualquier widget
//   que lea Theme.of(context). El botón sol/luna cambia `modoTema`.
// ============================================================================
import 'package:flutter/material.dart';

/// Modo del tema que el usuario elige con el botón de la AppBar.
final ValueNotifier<ThemeMode> modoTema = ValueNotifier(ThemeMode.light);

class AppTheme {
  static const Color marca = Color(0xFF14213D);
  static const Color dorado = Color(0xFFC9982B);

  static ThemeData get claro => _crear(Brightness.light);
  static ThemeData get oscuro => _crear(Brightness.dark);

  static ThemeData _crear(Brightness brillo) {
    final colores = ColorScheme.fromSeed(
      seedColor: marca,
      secondary: dorado,
      brightness: brillo,
    );
    return ThemeData(
      colorScheme: colores,
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.bold),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: colores.primaryContainer,
        foregroundColor: colores.onPrimaryContainer,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: const BottomSheetThemeData(showDragHandle: true),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
