// ============================================================================
// ARCHIVO: lib/views/calificar_view.dart
// TEMA: 2.3.3 Paso de datos (constructor y resultado con pop)
// QUÉ ES: pantalla para elegir de 1 a 5 estrellas.
// DE DÓNDE SACA LOS DATOS: el Contenido llega POR CONSTRUCTOR desde
//   DetalleView (obligatorio con `required` y con su tipo).
// QUÉ DEVUELVE: la nota de 0 a 10 (estrellas × 2) con Navigator.pop.
// ============================================================================
import 'package:flutter/material.dart';
import '../models/contenido.dart';
import '../widgets/estrellas.dart';

class CalificarView extends StatefulWidget {
  /// Dato recibido por constructor.
  final Contenido contenido;
  const CalificarView({super.key, required this.contenido});

  @override
  State<CalificarView> createState() => _CalificarViewState();
}

class _CalificarViewState extends State<CalificarView> {
  /// Estrellas iniciales según la nota actual (10 → 5 estrellas).
  /// `widget.` accede a los datos del StatefulWidget desde su State.
  late int _estrellas = (widget.contenido.calificacion / 2).round();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Calificar «${widget.contenido.titulo}»')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Toca las estrellas'),
            const SizedBox(height: 12),
            Estrellas(
              valor: _estrellas,
              tamano: 48,
              alElegir: (v) => setState(() => _estrellas = v),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _estrellas == 0
                  ? null
                  : () => Navigator.pop(context, _estrellas * 2.0),
              child: Text(_estrellas == 0 ? 'Elige una nota' : 'Enviar $_estrellas ★'),
            ),
          ],
        ),
      ),
    );
  }
}
