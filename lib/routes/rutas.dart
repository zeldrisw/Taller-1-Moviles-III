// ============================================================================
// ARCHIVO: lib/routes/rutas.dart
// TEMA: 2.3.2 Rutas nombradas · 2.3.4 Organización de código
// QUÉ ES: el "mapa" de la app: cada pantalla tiene un nombre (como una
//   dirección web) y aquí se dice qué pantalla construye cada nombre.
// QUIÉN LO USA: app.dart (routes, initialRoute, onUnknownRoute) y las vistas
//   que navegan con Navigator.pushNamed(context, Rutas.xxx).
// ============================================================================
import 'package:flutter/material.dart';
import '../views/acerca_view.dart';
import '../views/autenticacion_view.dart';
import '../views/bienvenida_view.dart';
import '../views/catalogo_view.dart';
import '../views/detalle_view.dart';
import '../views/no_encontrada_view.dart';

class Rutas {
  // Nombres en constantes: el editor avisa si se escriben mal.
  static const bienvenida = '/';
  static const catalogo = '/catalogo';
  static const login = '/login';
  static const registro = '/registro';
  static const detalle = '/detalle'; // recibe un Contenido en `arguments`
  static const acerca = '/acerca';

  /// MAP: nombre de la ruta → función que construye la pantalla.
  static final Map<String, WidgetBuilder> mapa = {
    bienvenida: (context) => const BienvenidaView(),
    catalogo: (context) => const CatalogoView(),
    login: (context) => const AutenticacionView(),
    registro: (context) => const AutenticacionView(registro: true),
    detalle: (context) => const DetalleView(),
    acerca: (context) => const AcercaView(),
  };

  /// Se ejecuta si se pide un nombre que NO está en el mapa:
  /// muestra la página 404 en lugar de un error.
  static Route<dynamic> desconocida(RouteSettings settings) {
    debugPrint('Ruta desconocida: ${settings.name}');
    return MaterialPageRoute(
      settings: settings,
      builder: (context) => NoEncontradaView(ruta: settings.name ?? ''),
    );
  }
}
