// ============================================================================
// ARCHIVO: lib/views/formulario_view.dart
// TEMA: 2.1.5 Formularios · 2.3.3 Devolver datos con pop · Botón Atrás (PopScope)
// QUÉ ES: pantalla para registrar una película o serie nueva.
// DE DÓNDE SACA LOS DATOS: de lo que escribe el usuario (TextEditingController,
//   Dropdown, Switch y Slider). La lista de géneros está en esta pantalla.
// QUÉ DEVUELVE: si todo es válido, crea un objeto Pelicula o Serie y lo
//   entrega al catálogo con Navigator.pop(context, nuevo).
// PROTECCIÓN: si el usuario escribió algo y toca ←, PopScope pregunta antes
//   de salir para no perder los datos.
// ============================================================================
import 'package:flutter/material.dart';
import '../models/contenido.dart';

class FormularioView extends StatefulWidget {
  const FormularioView({super.key});

  @override
  State<FormularioView> createState() => _FormularioViewState();
}

class _FormularioViewState extends State<FormularioView> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _anioCtrl = TextEditingController();
  final _extraCtrl = TextEditingController(text: '90');
  final _urlCtrl = TextEditingController();
  String? _genero;
  bool _esSerie = false;
  double _calificacion = 7;
  bool _hayCambios = false; // se vuelve true al escribir algo

  static const _generos = [
    'Acción', 'Animación', 'Ciencia ficción', 'Comedia', 'Documental', 'Drama'
  ];

  /// Valida todos los campos; si están bien, crea el objeto y lo devuelve.
  void _guardar() {
    if (!_formKey.currentState!.validate()) {
      debugPrint('El formulario tiene errores');
      return;
    }
    final titulo = _tituloCtrl.text.trim();
    final anio = int.parse(_anioCtrl.text);
    final extra = int.parse(_extraCtrl.text);
    final url = _urlCtrl.text.trim();

    final Contenido nuevo = _esSerie
        ? Serie(
            titulo: titulo, genero: _genero!, anio: anio, temporadas: extra,
            calificacion: _calificacion, imagenUrl: url)
        : Pelicula(
            titulo: titulo, genero: _genero!, anio: anio, minutos: extra,
            calificacion: _calificacion, imagenUrl: url);

    debugPrint('Formulario válido: $nuevo');
    Navigator.pop(context, nuevo); // devuelve el objeto al catálogo
  }

  /// Pregunta antes de salir con cambios sin guardar (lo llama PopScope).
  Future<void> _confirmarSalida() async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Salir sin guardar?'),
        content: const Text('Se perderá lo que escribiste.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Quedarme'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (salir == true && mounted) Navigator.pop(context);
  }

  /// Libera los controladores de texto al cerrar la pantalla (ciclo de vida).
  @override
  void dispose() {
    _tituloCtrl.dispose();
    _anioCtrl.dispose();
    _extraCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final anioMax = DateTime.now().year + 1;
    // PopScope: con cambios, bloquea Atrás y pregunta antes de salir
    return PopScope(
      canPop: !_hayCambios,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmarSalida();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Agregar contenido')),
        body: Form(
          key: _formKey,
          // Se ejecuta cada vez que cambia cualquier campo del formulario
          onChanged: () {
            if (!_hayCambios) setState(() => _hayCambios = true);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _tituloCtrl,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Escriba el título';
                  if (v.trim().length < 2) return 'Mínimo 2 caracteres';
                  return null; // null = válido
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _genero,
                decoration: const InputDecoration(
                  labelText: 'Género',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final g in _generos)
                    DropdownMenuItem(value: g, child: Text(g)),
                ],
                onChanged: (v) => setState(() => _genero = v),
                validator: (v) => v == null ? 'Elija un género' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _anioCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Año de estreno',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final anio = int.tryParse(v ?? '');
                  if (anio == null) return 'Escriba un año válido';
                  if (anio < 1900 || anio > anioMax) {
                    return 'El año debe estar entre 1900 y $anioMax';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Es una serie'),
                value: _esSerie,
                onChanged: (v) => setState(() {
                  _esSerie = v;
                  _extraCtrl.text = v ? '1' : '90';
                }),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _extraCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _esSerie ? 'Temporadas' : 'Duración (minutos)',
                  prefixIcon: Icon(_esSerie ? Icons.tv : Icons.timer),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n <= 0) return 'Escriba un número mayor que 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Calificación: ${_calificacion.toStringAsFixed(1)}'),
              Slider(
                value: _calificacion,
                min: 0,
                max: 10,
                divisions: 20,
                label: _calificacion.toStringAsFixed(1),
                onChanged: (v) => setState(() => _calificacion = v),
              ),
              TextFormField(
                controller: _urlCtrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL de la imagen (opcional)',
                  prefixIcon: Icon(Icons.image),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return null;
                  return t.startsWith('http') ? null : 'Debe empezar con http';
                },
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _guardar,
                icon: const Icon(Icons.save),
                label: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
