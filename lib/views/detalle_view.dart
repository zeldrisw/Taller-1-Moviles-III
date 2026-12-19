// ============================================================================
// ARCHIVO: lib/views/detalle_view.dart
// TEMA: 2.3.3 Paso de datos · 2.4 setState y ciclo de vida · 3.1 FutureBuilder
// QUÉ ES: el detalle de una película o serie (ruta '/detalle').
// DE DÓNDE SACA LOS DATOS:
//   - El Contenido: llega desde CatalogoView en `arguments` y se lee con
//     ModalRoute.of(context)!.settings.arguments.
//   - La sinopsis: la pide al servicio (Future) y la muestra con FutureBuilder.
//   - La nota nueva: la devuelve CalificarView con Navigator.pop.
// QUÉ DEVUELVE: al «Guardar y volver», entrega la nota nueva (double) al
//   catálogo; con la flecha ← devuelve null.
// ============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import '../models/contenido.dart';
import '../services/catalogo_service.dart';
import '../widgets/estrellas.dart';
import 'calificar_view.dart';

class DetalleView extends StatefulWidget {
  const DetalleView({super.key});

  @override
  State<DetalleView> createState() => _DetalleViewState();
}

class _DetalleViewState extends State<DetalleView> {
  Contenido? _contenido;
  Future<String>? _sinopsis;
  double? _notaNueva;

  Timer? _timer;

  int _segundos = 0;
  final int _duracion = 7200; // 2 horas

  double _volumen = 0.7;
  double _volumenAnterior = 0.7;

  bool _silenciado = false;

  String _subtitulos = 'Español';
  String _calidad = 'HD';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_contenido == null) {
      _contenido =
          ModalRoute.of(context)!.settings.arguments as Contenido;

      _sinopsis = catalogoService.obtenerSinopsis(_contenido!);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Reproducir o pausar
  void _alternarReproduccion() {
    if (_timer != null) {
      _timer!.cancel();
      _timer = null;
    } else {
      if (_segundos >= _duracion) {
        _segundos = 0;
      }

      _timer = Timer.periodic(
        const Duration(seconds: 1),
        (timer) {
          if (_segundos < _duracion) {
            setState(() {
              _segundos++;
            });
          } else {
            timer.cancel();
            setState(() {
              _timer = null;
            });
          }
        },
      );
    }

    setState(() {});
  }

  // Adelantar o retroceder
  void _saltar(int segundos) {
    setState(() {
      _segundos = (_segundos + segundos)
          .clamp(0, _duracion)
          .toInt();
    });
  }

  // Cambiar posición de reproducción
  void _cambiarPosicion(double valor) {
    setState(() {
      _segundos = valor.toInt();
    });
  }

  // Silenciar o recuperar volumen
  void _alternarSilencio() {
    setState(() {
      if (_silenciado) {
        _volumen = _volumenAnterior;
        _silenciado = false;
      } else {
        _volumenAnterior = _volumen;
        _volumen = 0;
        _silenciado = true;
      }
    });
  }

  String _formatearTiempo(int segundos) {
    final horas = segundos ~/ 3600;
    final minutos = (segundos % 3600) ~/ 60;
    final seg = segundos % 60;

    return '${horas.toString().padLeft(2, '0')}:'
        '${minutos.toString().padLeft(2, '0')}:'
        '${seg.toString().padLeft(2, '0')}';
  }

  Future<void> _calificar() async {
    final nota = await Navigator.push<double>(
      context,
      MaterialPageRoute(
        builder: (_) => CalificarView(contenido: _contenido!),
      ),
    );

    if (nota == null) return;

    setState(() {
      _notaNueva = nota;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = _contenido!;
    final nota = _notaNueva ?? c.calificacion;
    final reproduciendo = _timer != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(c.titulo),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          // Información de la película
          Text(
            c.titulo,
            style: Theme.of(context).textTheme.headlineMedium,
          ),

          const SizedBox(height: 8),

          Text('${c.tipo} · ${c.detalle()}'),

          const SizedBox(height: 12),

          Row(
            children: [
              Estrellas(
                valor: (nota / 2).round(),
                tamano: 25,
              ),
              const SizedBox(width: 8),
              Text(nota.toStringAsFixed(1)),
            ],
          ),

          const SizedBox(height: 20),

          // Sinopsis
          const Text(
            'Sinopsis',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          FutureBuilder<String>(
            future: _sinopsis,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const LinearProgressIndicator();
              }

              if (snapshot.hasError) {
                return const Text('No se pudo cargar la sinopsis');
              }

              return Text(snapshot.data ?? '');
            },
          ),

          const SizedBox(height: 25),

          // REPRODUCTOR
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [

                const Icon(
                  Icons.movie,
                  size: 75,
                ),

                const SizedBox(height: 10),

                Text(
                  'Reproduciendo: ${c.titulo}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),

                const SizedBox(height: 20),

                // Barra de progreso
                Slider(
                  value: _segundos.toDouble(),
                  min: 0,
                  max: _duracion.toDouble(),
                  onChanged: _cambiarPosicion,
                ),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatearTiempo(_segundos)),
                    Text(_formatearTiempo(_duracion)),
                  ],
                ),

                const SizedBox(height: 15),

                // Botones de reproducción
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    IconButton(
                      onPressed: () => _saltar(-10),
                      icon: const Icon(Icons.replay_10),
                      iconSize: 35,
                      tooltip: 'Retroceder 10 segundos',
                    ),

                    const SizedBox(width: 15),

                    IconButton.filled(
                      onPressed: _alternarReproduccion,
                      iconSize: 38,
                      icon: Icon(
                        reproduciendo
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                      tooltip: reproduciendo
                          ? 'Pausar'
                          : 'Reproducir',
                    ),

                    const SizedBox(width: 15),

                    IconButton(
                      onPressed: () => _saltar(10),
                      icon: const Icon(Icons.forward_10),
                      iconSize: 35,
                      tooltip: 'Adelantar 10 segundos',
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // Control de volumen
                Row(
                  children: [
                    IconButton(
                      onPressed: _alternarSilencio,
                      icon: Icon(
                        _silenciado || _volumen == 0
                            ? Icons.volume_off
                            : Icons.volume_up,
                      ),
                      tooltip: 'Silenciar',
                    ),

                    Expanded(
                      child: Slider(
                        value: _volumen,
                        min: 0,
                        max: 1,
                        onChanged: (valor) {
                          setState(() {
                            _volumen = valor;
                            _silenciado = valor == 0;
                          });
                        },
                      ),
                    ),

                    Text(
                      '${(_volumen * 100).round()}%',
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // SUBTÍTULOS
          DropdownButtonFormField<String>(
            value: _subtitulos,
            decoration: const InputDecoration(
              labelText: 'Subtítulos',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.subtitles),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Español',
                child: Text('Español'),
              ),
              DropdownMenuItem(
                value: 'Inglés',
                child: Text('Inglés'),
              ),
              DropdownMenuItem(
                value: 'Desactivados',
                child: Text('Desactivados'),
              ),
            ],
            onChanged: (valor) {
              setState(() {
                _subtitulos = valor ?? 'Español';
              });
            },
          ),

          const SizedBox(height: 15),

          // CALIDAD
          DropdownButtonFormField<String>(
            value: _calidad,
            decoration: const InputDecoration(
              labelText: 'Calidad de reproducción',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.hd),
            ),
            items: const [
              DropdownMenuItem(
                value: 'SD',
                child: Text('SD - 480p'),
              ),
              DropdownMenuItem(
                value: 'HD',
                child: Text('HD - 720p'),
              ),
              DropdownMenuItem(
                value: '4K',
                child: Text('4K - Ultra HD'),
              ),
            ],
            onChanged: (valor) {
              setState(() {
                _calidad = valor ?? 'HD';
              });
            },
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: _calificar,
            icon: const Icon(Icons.star),
            label: const Text('Calificar película'),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context, _notaNueva);
            },
            icon: const Icon(Icons.arrow_back),
            label: const Text('Volver al catálogo'),
          ),
        ],
      ),
    );
  }
}
