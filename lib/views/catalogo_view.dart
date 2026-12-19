// ============================================================================
// ARCHIVO: lib/views/catalogo_view.dart
// TEMA: 2.1.3 ListView · 2.2 Interacción (SnackBar, diálogos, bottom sheet)
//       · 2.3 Navegación y paso de datos · 2.4.1 Ciclo de vida · 3.1 Estados de carga
// QUÉ ES: la pantalla principal (ruta '/catalogo'). Es la VISTA de MVC:
//   dibuja y le pide acciones al controlador; no cambia datos por su cuenta.
// DE DÓNDE SACA LOS DATOS: de CatalogoController (que los pide al servicio).
//   La escucha con ListenableBuilder: cada notifyListeners() redibuja.
// A DÓNDE NAVEGA:
//   - Toque en una tarjeta → Rutas.detalle con el Contenido en `arguments`;
//     al volver recibe la NOTA nueva (double) o null.
//   - Botón Agregar → FormularioView; al volver recibe un Contenido o null.
//   - Menú ⋮ → Acerca de, simular error, ruta inexistente (404).
// ============================================================================
import 'package:flutter/material.dart';
import '../controllers/catalogo_controller.dart';
import '../models/contenido.dart';
import '../routes/rutas.dart';
import '../theme/app_theme.dart';
import '../widgets/contenido_card.dart';
import '../widgets/vista_error.dart';
import 'formulario_view.dart';

class CatalogoView extends StatefulWidget {
  const CatalogoView({super.key});

  @override
  State<CatalogoView> createState() => _CatalogoViewState();
}

class _CatalogoViewState extends State<CatalogoView> {
  /// El controlador vive mientras viva esta pantalla.
  final _controller = CatalogoController();

  // ---------------- 2.4.1 CICLO DE VIDA ----------------

  /// Se ejecuta UNA sola vez al crear la pantalla: aquí se pide la carga
  /// (nunca en build, que se repite muchas veces).
  @override
  void initState() {
    super.initState();
    debugPrint('CatalogoView · initState');
    _controller.cargar();
  }

  /// Se ejecuta al cerrar la pantalla: libera el controlador.
  @override
  void dispose() {
    debugPrint('CatalogoView · dispose');
    _controller.dispose();
    super.dispose();
  }

  // ---------------- 2.2.2 SNACKBAR ----------------

Future<void> _cerrarSesion() async {
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.logout, size: 35),
      title: const Text('Cerrar sesión'),
      content: const Text(
        '¿Estás seguro de que deseas cerrar sesión?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Cerrar sesión'),
        ),
      ],
    ),
  );

  if (confirmar == true && mounted) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      Rutas.bienvenida,
      (route) => false,
    );
  }
}

  /// Muestra un mensaje abajo. Si se envía [deshacer], agrega el botón DESHACER.
  void _avisar(String texto, {VoidCallback? deshacer, Color? color}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          backgroundColor: color,
          duration: const Duration(seconds: 3),
          action: deshacer == null
              ? null
              : SnackBarAction(label: 'DESHACER', onPressed: deshacer),
        ),
      );
  }

  // ---------------- 2.2.1 DOBLE TOQUE ----------------

  /// Marca o desmarca favorito y lo confirma con un SnackBar que se puede deshacer.
  void _favoritoConAviso(Contenido c) {
    _controller.alternarFavorito(c);
    final ahora = _controller.esFavorito(c);
    _avisar(
      ahora ? '«${c.titulo}» se agregó a favoritos' : '«${c.titulo}» se quitó de favoritos',
      deshacer: () => _controller.alternarFavorito(c),
    );
  }

  // ---------------- 2.3.3 PASO DE DATOS ----------------

  /// Abre el detalle ENVIANDO el objeto en `arguments` y ESPERA la respuesta.
  /// DetalleView devuelve la nota nueva (double) o null si no calificó.
  Future<void> _abrirDetalle(Contenido c) async {
    debugPrint('Catálogo → Detalle: $c');
    final nota = await Navigator.pushNamed(
      context,
      Rutas.detalle,
      arguments: c,
    ) as double?;
    debugPrint('Detalle → Catálogo: $nota');
    if (nota == null || !mounted) return;
    _controller.calificar(c, nota);
    _avisar('Calificaste «${c.titulo}» con ${nota.toStringAsFixed(1)} ★');
  }

  /// Abre el formulario y recibe el Contenido nuevo (o null).
  Future<void> _abrirFormulario() async {
    final nuevo = await Navigator.push<Contenido>(
      context,
      MaterialPageRoute(builder: (_) => const FormularioView()),
    );
    if (nuevo == null) return;
    final error = _controller.agregar(nuevo);
    if (!mounted) return;
    _avisar(error ?? '«${nuevo.titulo}» se agregó al catálogo',
        color: error == null ? Colors.green : Colors.red);
  }

  // ---------------- 2.2.3 DIÁLOGOS ----------------

  /// AlertDialog: pide confirmación; si acepta, elimina y permite DESHACER.
  Future<void> _confirmarEliminar(Contenido c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_forever),
        title: Text('¿Eliminar «${c.titulo}»?'),
        content: const Text('Saldrá del catálogo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return; // canceló o tocó fuera (null)
    final posicion = _controller.eliminar(c);
    _avisar('«${c.titulo}» eliminado',
        deshacer: () => _controller.restaurar(c, posicion));
  }

  /// SimpleDialog: el usuario elige una calidad y el diálogo la devuelve.
  Future<void> _elegirCalidad(Contenido c) async {
    final actual = _controller.calidadDe(c);
    final calidad = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Calidad de video'),
        children: [
          for (final opcion in ['SD', 'HD', '4K'])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, opcion),
              child: Row(
                children: [
                  Icon(opcion == actual
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked),
                  const SizedBox(width: 12),
                  Text(opcion),
                ],
              ),
            ),
        ],
      ),
    );
    if (calidad == null || !mounted) return;
    _controller.cambiarCalidad(c, calidad);
    _avisar('Calidad de «${c.titulo}»: $calidad');
  }

  // ---------------- 2.2.4 BOTTOM SHEET ----------------

  /// Menú de acciones que sube desde abajo (se abre manteniendo presionada
  /// una tarjeta). Devuelve la opción elegida y la ejecuta.
  Future<void> _mostrarOpciones(Contenido c) async {
    final opcion = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(c.titulo, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Ver detalle'),
              onTap: () => Navigator.pop(context, 'detalle'),
            ),
            ListTile(
              leading: const Icon(Icons.play_arrow),
              title: const Text('Reproducir'),
              onTap: () => Navigator.pop(context, 'ver'),
            ),
            ListTile(
              leading: const Icon(Icons.hd),
              title: const Text('Cambiar calidad'),
              onTap: () => Navigator.pop(context, 'calidad'),
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Eliminar'),
              onTap: () => Navigator.pop(context, 'eliminar'),
            ),
          ],
        ),
      ),
    );
    debugPrint('Opción elegida: $opcion');
    if (!mounted) return;
    switch (opcion) {
      case 'detalle':
        await _abrirDetalle(c);
      case 'ver':
        _controller.reproducir(c);
        _avisar('Reproduciendo «${c.titulo}» en ${_controller.calidadDe(c)}…');
      case 'calidad':
        await _elegirCalidad(c);
      case 'eliminar':
        await _confirmarEliminar(c);
    }
  }

  // ---------------- 3.1 ESTADOS DE CARGA ----------------

  /// Elige qué mostrar según el estado del controlador.
  Widget _cuerpo(ColorScheme colores) {
    final c = _controller;
    switch (c.estado) {
      case EstadoCarga.cargando:
        return const Center(child: CircularProgressIndicator());
      case EstadoCarga.error:
        return VistaError(mensaje: c.mensajeError, alReintentar: c.cargar);
      case EstadoCarga.listo:
        final lista = c.visibles;
        return Column(
          children: [
            // Ayuda de gestos
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colores.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Toca: detalle · Doble toque: favorito · Mantén: opciones',
                style: TextStyle(color: colores.onSecondaryContainer),
              ),
            ),
            // 2.1.3 ListView horizontal de filtros (géneros del Set)
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(8),
                children: [
                  ChoiceChip(
                    label: const Text('Todos'),
                    selected: c.genero == null,
                    onSelected: (_) => c.filtrar(null),
                  ),
                  for (final g in c.generos)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(g),
                        selected: c.genero == g,
                        onSelected: (_) => c.filtrar(g),
                      ),
                    ),
                ],
              ),
            ),
            // 2.1.3 ListView.builder del catálogo; deslizar hacia abajo recarga
            Expanded(
              child: RefreshIndicator(
                onRefresh: c.cargar,
                child: lista.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 120),
                        Center(child: Text('No hay contenidos')),
                      ])
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: lista.length,
                        itemBuilder: (context, index) {
                          final item = lista[index];
                          return ContenidoCard(
                            contenido: item,
                            reproducciones: c.reproduccionesDe(item),
                            favorito: c.esFavorito(item),
                            calidad: c.calidadDe(item),
                            alReproducir: () => c.reproducir(item),
                            alTocarFavorito: () => c.alternarFavorito(item),
                            alTocar: () => _abrirDetalle(item),
                            alTocarDoble: () => _favoritoConAviso(item),
                            alMantener: () => _mostrarOpciones(item),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    // ListenableBuilder: se redibuja con cada notifyListeners() del controlador
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        debugPrint('CatalogoView · build (${_controller.estado.name})');
        return Scaffold(
          appBar: AppBar(
            title: const Text('Catálogo QuitoFlix'),
            actions: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.favorite, color: Colors.red),
                  const SizedBox(width: 4),
                  Text('${_controller.totalFavoritos}'),
                ],
              ),
              // 2.2.5 Cambiar el tema
              IconButton(
                tooltip: oscuro ? 'Modo claro' : 'Modo oscuro',
                onPressed: () =>
                    modoTema.value = oscuro ? ThemeMode.light : ThemeMode.dark,
                icon: Icon(oscuro ? Icons.light_mode : Icons.dark_mode),
              ),
              // Menú ⋮ con opciones de navegación y de prueba
              PopupMenuButton<String>(
                onSelected: (opcion) {
                  switch (opcion) {
                    case 'salir':
                    _cerrarSesion();
                    case 'acerca':
                      Navigator.pushNamed(context, Rutas.acerca);
                    case 'error':
                      _controller.cambiarSimulacion(!_controller.simulaError);
                    case 'recargar':
                      _controller.cargar();
                    case '404':
                      Navigator.pushNamed(context, '/estrenos');
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'salir',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red),
                        SizedBox(width: 10),
                        Text('Cerrar sesión'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(value: 'acerca', child: Text('Acerca de')),
                  CheckedPopupMenuItem(
                    value: 'error',
                    checked: _controller.simulaError,
                    child: const Text('Simular error de red'),
                  ),
                  const PopupMenuItem(value: 'recargar', child: Text('Recargar')),
                  const PopupMenuItem(value: '404', child: Text('Ruta inexistente (404)')),
                ],
              ),
            ],
          ),
          
          floatingActionButton: _controller.estado == EstadoCarga.listo
              ? FloatingActionButton.extended(
                  onPressed: _abrirFormulario,
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar'),
                )
              : null,
          body: _cuerpo(colores),
        );
      },
    );
  }
}
