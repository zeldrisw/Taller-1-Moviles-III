// ============================================================================
// ARCHIVO: lib/controllers/catalogo_controller.dart
// TEMA: 2.4.2 Separación lógica / UI · 1.3.1 Colecciones · 3.1 Asincronía
// QUÉ ES: el CONTROLADOR (la "C" de MVC). Guarda el ESTADO del catálogo y
//   todas las REGLAS. No dibuja nada: la vista solo le pide acciones.
// DE DÓNDE SACA LOS DATOS:
//   - Las películas: del servicio (catalogoService.obtenerCatalogo()).
//   - Las reproducciones iniciales: de data/catalogo_inicial.dart.
// QUIÉN LO USA: CatalogoView lo crea en initState y lo escucha con
//   ListenableBuilder. Cada vez que algo cambia llama a notifyListeners()
//   y la pantalla se vuelve a dibujar.
// ============================================================================
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/catalogo_inicial.dart';
import '../models/contenido.dart';
import '../services/catalogo_service.dart';

/// Los tres estados posibles de una carga asíncrona (3.1).
enum EstadoCarga { cargando, listo, error }

class CatalogoController extends ChangeNotifier {
  /// El servicio llega por constructor; si no se envía, usa el compartido.
  CatalogoController({CatalogoService? servicio})
      : _servicio = servicio ?? catalogoService;

  final CatalogoService _servicio;

  // ---------------- ESTADO (privado) ----------------
  EstadoCarga _estado = EstadoCarga.cargando;
  String _mensajeError = '';
  List<Contenido> _catalogo = []; // LIST: llega del servicio
  final Map<String, int> _reproducciones = Map.of(reproduccionesIniciales); // MAP
  final Set<String> _favoritos = {}; // SET: títulos favoritos sin repetir
  final Map<String, String> _calidad = {}; // MAP: título → SD, HD o 4K
  String? _genero; // filtro elegido; null = todos
  bool _desechado = false;

  // ---------------- LECTURA para la vista ----------------
  EstadoCarga get estado => _estado;
  String get mensajeError => _mensajeError;
  String? get genero => _genero;
  int get totalFavoritos => _favoritos.length;
  bool get simulaError => _servicio.simularError;

  /// SET de géneros: map saca el género de cada contenido y toSet quita repetidos.
  Set<String> get generos => _catalogo.map((c) => c.genero).toSet();

  /// Lista que se muestra: toda, o filtrada por género con where.
  List<Contenido> get visibles => _genero == null
      ? List.unmodifiable(_catalogo)
      : _catalogo.where((c) => c.genero == _genero).toList();

  bool esFavorito(Contenido c) => _favoritos.contains(c.titulo);
  int reproduccionesDe(Contenido c) => _reproducciones[c.titulo] ?? 0;
  String calidadDe(Contenido c) => _calidad[c.titulo] ?? 'HD';

  // ---------------- 3.1 CARGA ASÍNCRONA ----------------

  /// Pide el catálogo al servicio y actualiza el estado:
  /// cargando → listo (si llegó) o error (si falló o tardó más de 5 s).
  Future<void> cargar() async {
    _estado = EstadoCarga.cargando;
    _notificar();
    try {
      _catalogo = await _servicio
          .obtenerCatalogo()
          .timeout(const Duration(seconds: 5));
      _estado = EstadoCarga.listo;
      debugPrint('Catálogo cargado: ${_catalogo.length} contenidos');
    } on TimeoutException {
      _mensajeError = 'El servidor tardó demasiado';
      _estado = EstadoCarga.error;
    } catch (e) {
      _mensajeError = '$e'.replaceFirst('Exception: ', '');
      _estado = EstadoCarga.error;
      debugPrint('Error al cargar: $_mensajeError');
    } finally {
      _notificar(); // pase lo que pase, la vista se actualiza
    }
  }

  /// Activa o desactiva el error simulado del servicio.
  void cambiarSimulacion(bool valor) {
    _servicio.simularError = valor;
    debugPrint('Simular error: $valor');
    _notificar();
  }

  // ---------------- ACCIONES (las pide la vista) ----------------

  /// Guarda el género elegido en los filtros.
  void filtrar(String? genero) {
    _genero = genero;
    debugPrint('Filtro: ${genero ?? 'Todos'}');
    _notificar();
  }

  /// Agrega o quita un favorito. `add` devuelve false si ya estaba.
  void alternarFavorito(Contenido c) {
    if (!_favoritos.add(c.titulo)) _favoritos.remove(c.titulo);
    debugPrint('Favoritos: $_favoritos');
    _notificar();
  }

  /// Suma una reproducción en el Map.
  void reproducir(Contenido c) {
    _reproducciones[c.titulo] = reproduccionesDe(c) + 1;
    debugPrint('Reproduciendo $c → ${reproduccionesDe(c)} vistas');
    _notificar();
  }

  /// Cambia la calificación usando el SETTER del modelo (1.3.3).
  /// La nota llega desde DetalleView (que la recibió de CalificarView).
  void calificar(Contenido c, double nota) {
    c.calificacion = nota;
    debugPrint('Nueva calificación: $c');
    _notificar();
  }

  /// Guarda la calidad elegida en el SimpleDialog (2.2.3).
  void cambiarCalidad(Contenido c, String calidad) {
    _calidad[c.titulo] = calidad;
    debugPrint('Calidad de ${c.titulo}: $calidad');
    _notificar();
  }

  /// Agrega lo que llega del formulario. Devuelve un mensaje de error
  /// si el título ya existe, o null si se agregó bien.
  String? agregar(Contenido nuevo) {
    final repetido = _catalogo
        .any((c) => c.titulo.toLowerCase() == nuevo.titulo.toLowerCase());
    if (repetido) return 'Ya existe «${nuevo.titulo}» en el catálogo';
    _catalogo.add(nuevo);
    _reproducciones[nuevo.titulo] = 0;
    debugPrint('Agregado: $nuevo');
    _notificar();
    return null;
  }

  /// Quita un contenido y devuelve su posición para poder DESHACER (2.2.2).
  int eliminar(Contenido c) {
    final posicion = _catalogo.indexOf(c);
    _catalogo.remove(c);
    _favoritos.remove(c.titulo);
    debugPrint('Eliminado: ${c.titulo}');
    _notificar();
    return posicion;
  }

  /// DESHACER: vuelve a poner el contenido en su posición.
  void restaurar(Contenido c, int posicion) {
    final i = posicion <= _catalogo.length ? posicion : _catalogo.length;
    _catalogo.insert(i, c);
    debugPrint('Restaurado: ${c.titulo}');
    _notificar();
  }

  // ---------------- CICLO DE VIDA ----------------

  /// Avisa a la vista solo si el controlador sigue vivo
  /// (una carga puede terminar después de cerrar la pantalla).
  void _notificar() {
    if (!_desechado) notifyListeners();
  }

  @override
  void dispose() {
    _desechado = true;
    super.dispose();
  }
}
