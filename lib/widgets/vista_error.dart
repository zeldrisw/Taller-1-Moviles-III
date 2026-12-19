// ============================================================================
// ARCHIVO: lib/widgets/vista_error.dart
// TEMA: 3.1 Estados de carga (estado de ERROR)
// QUÉ ES: lo que ve el usuario cuando la carga falla: ícono, mensaje y
//   botón Reintentar.
// DE DÓNDE SACA LOS DATOS: CatalogoView le envía el mensaje del controlador
//   y la función que debe ejecutar al reintentar (controller.cargar).
// ============================================================================
import 'package:flutter/material.dart';

class VistaError extends StatelessWidget {
  final String mensaje;
  final VoidCallback alReintentar;

  const VistaError({super.key, required this.mensaje, required this.alReintentar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.red),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: alReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
