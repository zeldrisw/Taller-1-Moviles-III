// ============================================================================
// ARCHIVO: lib/views/acerca_view.dart
// TEMA: 2.3.1 Navegación básica (push y pop)
// QUÉ ES: pantalla informativa (ruta '/acerca'). Se abre con pushNamed
//   desde el menú ⋮ del catálogo y se cierra con Navigator.pop.
// DATOS: fijos, no necesita recibir nada.
// ============================================================================
import 'package:flutter/material.dart';

class AcercaView extends StatelessWidget {
  const AcercaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.movie, size: 80),
            const SizedBox(height: 12),
            const Text('QuitoFlix 1.0',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Desarrollado por QuitoApps · ITSQMET'),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context), // quita esta pantalla
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}
