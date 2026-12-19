// ============================================================================
// ARCHIVO: lib/models/contenido.dart
// TEMA: 1.3 POO · 1.3.2 Clases y constructores · 1.3.3 Getters y setters
//       · 1.3.4 Clases abstractas
// QUÉ ES: el MODELO (la "M" de MVC). Define qué es una película y una serie.
//   Es Dart puro: no importa Flutter y no sabe nada de pantallas.
// QUIÉN LO USA: data/ (crea los objetos), services/ (los entrega),
//   controllers/ (los guarda) y views/ y widgets/ (los muestran).
// ============================================================================

/// Clase ABSTRACTA: no se pueden crear objetos `Contenido(...)` sueltos.
/// Define lo que TODA película o serie del catálogo debe tener.
abstract class Contenido {
  final String titulo;
  final String genero;
  final int anio;

  /// Dirección de la portada en internet. Vacía = se muestra un ícono.
  final String imagenUrl;

  /// Calificación de 0 a 10. Es PRIVADA (guion bajo): desde otros archivos
  /// solo se lee con el getter y solo se cambia con el setter.
  double _calificacion;

  /// Constructor con parámetros NOMBRADOS. `required` = obligatorio.
  /// La lista de inicialización (después de `:`) limita la nota entre 0 y 10.
  Contenido({
    required this.titulo,
    required this.genero,
    required this.anio,
    this.imagenUrl = '',
    double calificacion = 0,
  }) : _calificacion = calificacion.clamp(0, 10).toDouble();

  /// GETTER: permite leer la calificación como si fuera una propiedad.
  double get calificacion => _calificacion;

  /// SETTER: se ejecuta con `contenido.calificacion = valor`.
  /// Solo acepta valores de 0 a 10; cualquier otro se ignora.
  /// Lo usa CatalogoController.calificar() cuando el usuario califica.
  set calificacion(double valor) {
    if (valor >= 0 && valor <= 10) {
      _calificacion = valor;
    }
  }

  /// Miembro ABSTRACTO: cada clase hija dice si es «Película» o «Serie».
  String get tipo;

  /// Método ABSTRACTO: cada hija arma su propia línea de detalle.
  String detalle();

  /// Cómo se imprime el objeto en la consola (debugPrint).
  @override
  String toString() =>
      '$tipo: $titulo ($anio) ★ ${_calificacion.toStringAsFixed(1)}';
}

/// HERENCIA: Pelicula recibe todo lo de Contenido (`extends`) y agrega minutos.
class Pelicula extends Contenido {
  final int minutos;

  /// `super.titulo` pasa el valor directamente al constructor del padre.
  Pelicula({
    required super.titulo,
    required super.genero,
    required super.anio,
    super.imagenUrl = '',
    super.calificacion = 0,
    this.minutos = 90,
  });

  /// CONSTRUCTOR CON NOMBRE: crea una película del año actual con 100 min.
  /// Se usa en data/catalogo_inicial.dart para «Volcanes del Ecuador».
  Pelicula.estreno({required String titulo, required String genero})
      : minutos = 100,
        super(titulo: titulo, genero: genero, anio: DateTime.now().year);

  @override
  String get tipo => 'Película';

  /// POLIMORFISMO: misma función que en Serie, resultado distinto.
  @override
  String detalle() => '$genero · $anio · $minutos min';
}

/// HERENCIA: Serie recibe todo lo de Contenido y agrega temporadas.
class Serie extends Contenido {
  final int temporadas;

  Serie({
    required super.titulo,
    required super.genero,
    required super.anio,
    super.imagenUrl = '',
    super.calificacion = 0,
    this.temporadas = 1,
  });

  @override
  String get tipo => 'Serie';

  @override
  String detalle() =>
      '$genero · $anio · $temporadas temporada${temporadas == 1 ? '' : 's'}';
}
