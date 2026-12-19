// ============================================================================
// ARCHIVO: lib/main.dart
// TEMA: 1.4 (punto de entrada) · 2.3.4 Organización de código
// QUÉ HACE: es lo PRIMERO que ejecuta Flutter. Solo arranca la app.
// POR QUÉ ES TAN CORTO: toda la configuración (tema y rutas) vive en app.dart;
//   así main.dart no crece y cada archivo tiene una sola responsabilidad.
// ============================================================================
import 'package:flutter/material.dart';
import 'app.dart';

/// Función de inicio. Flutter la busca y la ejecuta al abrir la app.
/// `runApp` recibe el widget raíz (la primera pieza del árbol de widgets).
void main() {
  runApp(const QuitoFlixApp());
}
