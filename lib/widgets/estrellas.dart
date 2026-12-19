// ============================================================================
// ARCHIVO: lib/widgets/estrellas.dart
// TEMA: 2.3.4 Organización: widget extraído y reutilizable
// QUÉ ES: una fila de 5 estrellas. Se usa en DOS pantallas:
//   - DetalleView: solo muestra (sin alElegir).
//   - CalificarView: se pueden tocar (con alElegir).
// DE DÓNDE SACA LOS DATOS: los recibe por constructor (valor de 0 a 5).
// ============================================================================
import 'package:flutter/material.dart';

class Estrellas extends StatelessWidget {
  /// Cuántas estrellas se ven llenas (0 a 5).
  final int valor;
  final double tamano;

  /// Función opcional: si se envía, cada estrella se puede tocar
  /// y avisa qué número se eligió (1 a 5).
  final ValueChanged<int>? alElegir;

  const Estrellas({super.key, required this.valor, this.tamano = 24, this.alElegir});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 1; i <= 5; i++)
          GestureDetector(
            onTap: alElegir == null ? null : () => alElegir!(i),
            child: Icon(
              i <= valor ? Icons.star : Icons.star_border,
              color: Colors.amber,
              size: tamano,
            ),
          ),
      ],
    );
  }
}
