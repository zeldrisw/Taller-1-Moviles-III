// ============================================================================
// ARCHIVO: lib/widgets/contenido_card.dart
// TEMA: 1.4.2 StatelessWidget · 2.1.1 Container · 2.1.2 Layouts
//       · 2.1.4 Imágenes · 2.2.1 Gestos · 2.3.4 Widget extraído
// QUÉ ES: la tarjeta de UNA película o serie del catálogo.
// DE DÓNDE SACA LOS DATOS: NO los busca. CatalogoView se los envía por
//   constructor (contenido, reproducciones, favorito, calidad) junto con
//   las funciones que debe ejecutar en cada gesto. Por eso es Stateless.
// ============================================================================
import 'package:flutter/material.dart';
import '../models/contenido.dart';

class ContenidoCard extends StatelessWidget {
  final Contenido contenido;
  final int reproducciones;
  final bool favorito;
  final String calidad;
  final VoidCallback alReproducir;
  final VoidCallback alTocarFavorito;
  final VoidCallback alTocar; // un toque: abrir el detalle
  final VoidCallback alTocarDoble; // doble toque: favorito
  final VoidCallback alMantener; // mantener presionado: menú de opciones

  const ContenidoCard({
    super.key,
    required this.contenido,
    required this.reproducciones,
    required this.favorito,
    required this.calidad,
    required this.alReproducir,
    required this.alTocarFavorito,
    required this.alTocar,
    required this.alTocarDoble,
    required this.alMantener,
  });

  // 2.1.4 Imagen de internet con respaldo
  Widget _portada(ColorScheme colores) {
    final respaldo = Container(
      width: 90,
      height: 130,
      color: colores.primaryContainer,
      child: Icon(Icons.movie, size: 40, color: colores.primary),
    );
    if (contenido.imagenUrl.isEmpty) return respaldo;
    return Image.network(
      contenido.imagenUrl,
      width: 90,
      height: 130,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => respaldo,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 2.2.5 Los colores salen del tema: cambian solos en modo oscuro
    final colores = Theme.of(context).colorScheme;

    // 2.2.1 GestureDetector: un gesto para cada acción
    return GestureDetector(
      onTap: alTocar,
      onDoubleTap: alTocarDoble,
      onLongPress: alMantener,
      // 2.1.1 Container: margin, padding, decoration, borderRadius
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colores.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colores.outlineVariant),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 2.1.2 Stack: etiqueta encima de la portada
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _portada(colores),
                ),
                Positioned(
                  left: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: contenido is Serie ? Colors.deepOrange : colores.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      contenido.tipo.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            // 2.1.2 Expanded: los textos ocupan el ancho libre
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // 2.1.2 Flexible: un título largo se corta con «…»
                      Flexible(
                        child: Text(
                          contenido.titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.star, size: 18, color: Colors.amber),
                      Text(contenido.calificacion.toStringAsFixed(1)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(contenido.detalle(),
                      style: TextStyle(color: colores.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text('$reproducciones reproducciones · $calidad',
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: alReproducir,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Ver'),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Favorito', // 2.2.2 mensaje emergente
                        onPressed: alTocarFavorito,
                        icon: Icon(
                          favorito ? Icons.favorite : Icons.favorite_border,
                          color: favorito ? Colors.red : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
