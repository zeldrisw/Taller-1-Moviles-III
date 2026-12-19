// ============================================================================
// ARCHIVO: lib/services/catalogo_service.dart
// TEMA: 3.1 Operaciones asíncronas (Future, async, await)
// QUÉ ES: el "SERVIDOR" de QuitoFlix. Simula una API de internet:
//   tarda en responder (Future.delayed) y puede fallar (simularError).
// DE DÓNDE SACA LOS DATOS: de data/catalogo_inicial.dart.
// QUIÉN LO USA:
//   - CatalogoController.cargar()  → pide el catálogo completo.
//   - DetalleView                  → pide la sinopsis de una película.
// EN LA UNIDAD 3.2: estas funciones harán peticiones http reales; quien
//   las usa no tendrá que cambiar porque seguirán devolviendo un Future.
// ============================================================================
import '../data/catalogo_inicial.dart';
import '../models/contenido.dart';

class CatalogoService {
  /// Interruptor didáctico: si es true, la próxima carga falla
  /// (se activa desde el menú ⋮ del catálogo → «Simular error de red»).
  bool simularError = false;

  /// Cuánto «tarda la red» en responder.
  static const Duration demora = Duration(seconds: 2);

  /// Devuelve el catálogo DENTRO DE UN TIEMPO: por eso el tipo es Future.
  /// `async` permite usar `await` adentro.
  /// Lanza una excepción si [simularError] está activo.
  Future<List<Contenido>> obtenerCatalogo() async {
    await Future.delayed(demora); // espera sin congelar la pantalla
    if (simularError) {
      throw Exception('No se pudo conectar con el servidor de QuitoFlix');
    }
    return crearCatalogo(); // ← los datos salen de data/catalogo_inicial.dart
  }

  /// Devuelve la sinopsis de un contenido después de 1,2 segundos.
  /// La usa DetalleView con un FutureBuilder.
  Future<String> obtenerSinopsis(Contenido c) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    return sinopsis[c.titulo] ?? 'Aún no tenemos la sinopsis de «${c.titulo}».';
  }
}

/// Instancia ÚNICA del servicio, compartida por toda la app.
/// Así el controlador y el detalle hablan con el mismo "servidor".
final catalogoService = CatalogoService();
