// ============================================================================
// ARCHIVO: lib/views/no_encontrada_view.dart
// TEMA: 2.3.2 Rutas nombradas (onUnknownRoute)
// QUÉ ES: página 404. La crea Rutas.desconocida cuando se pide un nombre
//   de ruta que no existe (menú ⋮ → «Ruta inexistente»).
// DE DÓNDE SACA LOS DATOS: recibe por constructor el nombre pedido.
// ============================================================================
import 'package:flutter/material.dart';

class NoEncontradaView extends StatelessWidget {
  final String ruta;
  const NoEncontradaView({super.key, required this.ruta});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Página no encontrada')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('404', style: TextStyle(fontSize: 64, fontWeight: FontWeight.bold)),
            Text('No existe la ruta «$ruta»'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.maybePop(context),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}
