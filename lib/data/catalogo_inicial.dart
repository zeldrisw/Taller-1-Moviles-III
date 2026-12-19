// ============================================================================
// ARCHIVO: lib/data/catalogo_inicial.dart
// TEMA: 1.3.1 Colecciones (List y Map)
// QUÉ ES: la FUENTE DE DATOS de QuitoFlix. Hace de "base de datos" del
//   servidor ficticio: aquí están las películas, sus reproducciones y sus
//   sinopsis.
// QUIÉN LA LEE: SOLO services/catalogo_service.dart (el "servidor").
//   Las pantallas nunca leen este archivo directamente: piden los datos al
//   controlador, y el controlador al servicio. En la Unidad 3 (3.2) este
//   archivo se reemplaza por una API real en internet y el resto no cambia.
// LAS IMÁGENES: vienen de picsum.photos (fotos libres de prueba).
// ============================================================================
import '../models/contenido.dart';

/// LIST: devuelve el catálogo en orden. Es una función (y no una variable)
/// para entregar una lista NUEVA cada vez que el servicio la pide.
List<Contenido> crearCatalogo() => [
      Pelicula(
          titulo: 'Coco', genero: 'Animación', anio: 2017, minutos: 105,
          calificacion: 8.4, imagenUrl: 'https://picsum.photos/seed/coco/300/450'),
      Pelicula(
          titulo: 'Interestelar', genero: 'Ciencia ficción', anio: 2014,
          minutos: 169, calificacion: 8.7,
          imagenUrl: 'https://picsum.photos/seed/espacio/300/450'),
      Serie(
          titulo: 'Dark', genero: 'Ciencia ficción', anio: 2017, temporadas: 3,
          calificacion: 8.7, imagenUrl: 'https://picsum.photos/seed/bosque/300/450'),
      Pelicula(
          titulo: 'Up', genero: 'Animación', anio: 2009, minutos: 96,
          calificacion: 8.3, imagenUrl: 'https://picsum.photos/seed/globos/300/450'),
      Serie(
          titulo: 'La casa de papel', genero: 'Acción', anio: 2017,
          temporadas: 5, calificacion: 8.2,
          imagenUrl: 'https://picsum.photos/seed/ciudad/300/450'),
      // Constructor con nombre: sin imagen → la tarjeta muestra un ícono
      Pelicula.estreno(titulo: 'Volcanes del Ecuador', genero: 'Documental'),
    ];

/// MAP: título → número de reproducciones (lo lee el controlador).
const Map<String, int> reproduccionesIniciales = {
  'Coco': 1200,
  'Interestelar': 950,
  'Dark': 780,
  'Up': 640,
  'La casa de papel': 1500,
};

/// MAP: título → sinopsis (la entrega el servicio a la pantalla de detalle).
const Map<String, String> sinopsis = {
  'Coco': 'Un niño que sueña con ser músico viaja al mundo de sus antepasados.',
  'Interestelar': 'Un grupo de astronautas busca un nuevo hogar para la humanidad.',
  'Dark': 'Una desaparición en un pueblo pequeño revela un misterio que cruza el tiempo.',
  'Up': 'Un anciano cumple su sueño de aventura atando globos a su casa.',
  'La casa de papel': 'Un plan perfecto para el mayor asalto de la historia.',
  'Volcanes del Ecuador': 'Un recorrido por los volcanes de la Avenida de los Volcanes.',
};
