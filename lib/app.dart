// ============================================================================
// ARCHIVO: lib/app.dart
// TEMA: 2.2.5 Temas · 2.3.2 Rutas nombradas · 2.3.4 Organización
// QUÉ HACE: configura MaterialApp: tema claro/oscuro, la primera ruta,
//   el mapa de rutas y la página para rutas desconocidas.
// DE DÓNDE TOMA LOS DATOS:
//   - Los colores y estilos: theme/app_theme.dart (AppTheme y modoTema).
//   - Las pantallas y sus nombres: routes/rutas.dart (clase Rutas).
// ============================================================================
import 'package:flutter/material.dart';
import 'routes/rutas.dart';
import 'theme/app_theme.dart';

/// Widget raíz de la app. Es Stateless: no guarda datos que cambien.
class QuitoFlixApp extends StatelessWidget {
  const QuitoFlixApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder escucha a `modoTema` (definido en app_theme.dart).
    // Cuando el usuario toca el botón sol/luna, `modoTema.value` cambia
    // y este builder vuelve a construir MaterialApp con el modo nuevo.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: modoTema,
      builder: (context, modo, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'QuitoFlix',
        theme: AppTheme.claro, // tema claro
        darkTheme: AppTheme.oscuro, // tema oscuro
        themeMode: modo, // cuál de los dos se usa ahora
        initialRoute: Rutas.bienvenida, // primera pantalla
        routes: Rutas.mapa, // nombre de ruta → pantalla
        onUnknownRoute: Rutas.desconocida, // página 404
      ),
    );
  }
}
