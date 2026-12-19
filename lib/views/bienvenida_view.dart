// ============================================================================
// ARCHIVO: lib/views/bienvenida_view.dart
// TEMA: 1.4.2 StatefulWidget y setState · 1.4.3 Widgets básicos
//       · 1.4.4 Consola · 1.4.5 App de Bienvenida · 2.1.2 Stack · 2.1.4 Image.asset
//       · 2.3.2 Navegar por nombre
// QUÉ ES: la primera pantalla (ruta '/').
// DE DÓNDE SACA LOS DATOS: el logo de assets/images/logo.png (declarado en
//   pubspec.yaml). El contador «Me gusta» es estado LOCAL de esta pantalla.
// A DÓNDE VA: «Entrar al catálogo» → Rutas.catalogo.
// ============================================================================
import 'package:flutter/material.dart';
import '../routes/rutas.dart';

class BienvenidaView extends StatefulWidget {
  const BienvenidaView({super.key});

  @override
  State<BienvenidaView> createState() => _BienvenidaViewState();
}

class _BienvenidaViewState extends State<BienvenidaView> {
  int _meGusta = 0;

  void _darMeGusta() {
    setState(() => _meGusta++);
    debugPrint('Me gusta: $_meGusta');
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build() de BienvenidaView');
    return Scaffold(
      body: Stack(
        children: [
          // Capa 1: fondo con degradado
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF14213D), Color(0xFF3949AB)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Capa 2: círculo decorativo
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0x33C9982B),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          // Capa 3: contenido
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 140,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.movie, size: 100, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '¡Bienvenido a QuitoFlix!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Películas y series en tu bolsillo',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.movie, color: Colors.amber),
                      SizedBox(width: 16),
                      Icon(Icons.tv, color: Colors.amber),
                      SizedBox(width: 16),
                      Icon(Icons.star, color: Colors.amber),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextButton.icon(
                    onPressed: _darMeGusta,
                    icon: const Icon(Icons.thumb_up, color: Colors.white),
                    label: Text('Me gusta: $_meGusta',
                        style: const TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, child: FilledButton.icon(
                    onPressed: () => Navigator.pushNamed(context, Rutas.login),
                    icon: const Icon(Icons.login), label: const Text('Iniciar sesión'),
                  )),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70)),
                    onPressed: () => Navigator.pushNamed(context, Rutas.registro),
                    icon: const Icon(Icons.person_add), label: const Text('Registrarse'),
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
