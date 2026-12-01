import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../datos/promesas.dart';
import '../widgets/cajita.dart';
import '../widgets/disenos.dart';
import '../widgets/fondos.dart';
import '../widgets/tarjeta_promesa.dart';

/// Editor de imagen: diseño, color, letra, formato y significado.
class PantallaImagen extends StatefulWidget {
  const PantallaImagen({
    super.key,
    required this.promesa,
    required this.color,
  });

  final Promesa promesa;
  final Color color;

  @override
  State<PantallaImagen> createState() => _PantallaImagenState();
}

class _PantallaImagenState extends State<PantallaImagen> {
  static const _marron = Color(0xFF8A5A44);

  final _clave = GlobalKey();
  late final List<Plantilla> _plantillas = plantillasPara(widget.color);

  int _plantilla = 0;
  int _paleta = 0;
  int _fuente = 3;
  int _formato = 0;
  bool _significado = true;
  bool _fuenteElegida = false;
  bool _trabajando = false;

  @override
  void initState() {
    super.initState();
    _cargarPreferencias();
  }

  // ---------- Recordar lo último que eligió ----------

  Future<void> _cargarPreferencias() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _plantilla = (p.getInt('img_plantilla') ?? 0)
            .clamp(0, _plantillas.length - 1).toInt();
        _paleta = (p.getInt('img_paleta') ?? 0)
            .clamp(0, _plantillas[_plantilla].paletas.length - 1).toInt();
        _fuente = (p.getInt('img_fuente') ??
                _plantillas[_plantilla].fuenteSugerida)
            .clamp(0, fuentes.length - 1).toInt();
        _fuenteElegida = p.getBool('img_fuente_elegida') ?? false;
        _formato = (p.getInt('img_formato') ?? 0).clamp(0, formatos.length - 1).toInt();
        _significado = p.getBool('img_significado') ?? true;
      });
    } catch (_) {}
  }

  Future<void> _guardarPreferencias() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setInt('img_plantilla', _plantilla);
      await p.setInt('img_paleta', _paleta);
      await p.setInt('img_fuente', _fuente);
      await p.setBool('img_fuente_elegida', _fuenteElegida);
      await p.setInt('img_formato', _formato);
      await p.setBool('img_significado', _significado);
    } catch (_) {}
  }

  void _cambiar(VoidCallback cambio) {
    setState(cambio);
    _guardarPreferencias();
  }

  // ---------- Imagen ----------

  /// Convierte la tarjeta en una imagen PNG de 1080 px de ancho.
  Future<Uint8List> _crearPng() async {
    final boundary =
        _clave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final imagen = await boundary.toImage(
      pixelRatio: 1080 / TarjetaPromesa.ancho,
    );
    final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
    imagen.dispose();
    return datos!.buffer.asUint8List();
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _guardar() async {
    if (_trabajando) return;
    setState(() => _trabajando = true);
    try {
      if (!await Gal.hasAccess(toAlbum: true)) {
        final permitido = await Gal.requestAccess(toAlbum: true);
        if (!permitido) {
          _aviso('Hace falta permiso para guardar en la galería.');
          return;
        }
      }
      final bytes = await _crearPng();
      await Gal.putImageBytes(bytes, album: 'Cajita de Promesas');
      _aviso('¡Imagen guardada en la galería!');
    } catch (_) {
      _aviso('No se pudo guardar la imagen.');
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
  }

  Future<void> _compartir() async {
    if (_trabajando) return;
    setState(() => _trabajando = true);
    try {
      final bytes = await _crearPng();
      final carpeta = await getTemporaryDirectory();
      final archivo = File(
        '${carpeta.path}/promesa_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await archivo.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(archivo.path, mimeType: 'image/png')],
        text: widget.promesa.cita,
      );
    } catch (_) {
      _aviso('No se pudo compartir la imagen.');
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
  }

  // ---------- Pantalla ----------

  @override
  Widget build(BuildContext context) {
    final plantilla = _plantillas[_plantilla];
    final paleta = plantilla.paletas[_paleta];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF6EA),
      appBar: AppBar(
        title: const Text(
          'Crear imagen',
          style: TextStyle(fontFamily: 'serif', fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Cajita.rojoOscuro,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Vista previa
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Center(
                  child: FittedBox(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x40000000),
                            blurRadius: 18,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: RepaintBoundary(
                        key: _clave,
                        child: TarjetaPromesa(
                          promesa: widget.promesa,
                          plantilla: plantilla,
                          paleta: paleta,
                          fuente: fuentes[_fuente],
                          formato: formatos[_formato],
                          conSignificado: _significado,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Opciones
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                boxShadow: [
                  BoxShadow(color: Color(0x1A000000), blurRadius: 12),
                ],
              ),
              child: DefaultTabController(
                length: 4,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const TabBar(
                      labelColor: Cajita.rojoOscuro,
                      unselectedLabelColor: _marron,
                      indicatorColor: Cajita.rojoOscuro,
                      dividerColor: Colors.transparent,
                      labelStyle: TextStyle(fontWeight: FontWeight.w700),
                      tabs: [
                        Tab(text: 'Diseño'),
                        Tab(text: 'Color'),
                        Tab(text: 'Letra'),
                        Tab(text: 'Formato'),
                      ],
                    ),
                    SizedBox(
                      height: 108,
                      child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _pestanaDiseno(),
                          _pestanaColor(plantilla),
                          _pestanaLetra(),
                          _pestanaFormato(),
                        ],
                      ),
                    ),
                    _botones(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fila(List<Widget> hijos) => ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        children: hijos,
      );

  Widget _pestanaDiseno() => _fila([
        for (var i = 0; i < _plantillas.length; i++)
          _Opcion(
            elegida: i == _plantilla,
            etiqueta: _plantillas[i].nombreCorto,
            onTap: () => _cambiar(() {
              _plantilla = i;
              _paleta = 0;
              if (!_fuenteElegida) _fuente = _plantillas[i].fuenteSugerida;
            }),
            child: FondoTarjeta(
              tipo: _plantillas[i].tipo,
              paleta: _plantillas[i].paletas.first,
            ),
          ),
      ]);

  Widget _pestanaColor(Plantilla plantilla) => _fila([
        for (var i = 0; i < plantilla.paletas.length; i++)
          _Opcion(
            elegida: i == _paleta,
            etiqueta: plantilla.paletas[i].nombre,
            onTap: () => _cambiar(() => _paleta = i),
            child: Stack(
              fit: StackFit.expand,
              children: [
                FondoTarjeta(tipo: plantilla.tipo, paleta: plantilla.paletas[i]),
                Center(
                  child: Text(
                    'Aa',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: plantilla.paletas[i].texto,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ]);

  Widget _pestanaLetra() => _fila([
        for (var i = 0; i < fuentes.length; i++)
          _Opcion(
            elegida: i == _fuente,
            etiqueta: fuentes[i].nombre,
            onTap: () => _cambiar(() {
              _fuente = i;
              _fuenteElegida = true;
            }),
            child: ColoredBox(
              color: const Color(0xFFFFF8EC),
              child: Center(
                child: Text(
                  'Aa',
                  style: TextStyle(
                    fontFamily: fuentes[i].familia,
                    fontWeight: fuentes[i].peso,
                    fontStyle:
                        fuentes[i].cursiva ? FontStyle.italic : FontStyle.normal,
                    fontSize: 20 * fuentes[i].escala,
                    color: const Color(0xFF3B2A20),
                  ),
                ),
              ),
            ),
          ),
      ]);

  Widget _pestanaFormato() => _fila([
        for (var i = 0; i < formatos.length; i++)
          _Opcion(
            elegida: i == _formato,
            etiqueta: '${formatos[i].nombre}\n${formatos[i].uso}',
            onTap: () => _cambiar(() => _formato = i),
            child: ColoredBox(
              color: const Color(0xFFFFF8EC),
              child: Center(
                child: Container(
                  width: 30 * formatos[i].proporcion,
                  height: 30,
                  decoration: BoxDecoration(
                    border: Border.all(color: Cajita.rojoOscuro, width: 2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(width: 6),
        _Opcion(
          elegida: _significado,
          etiqueta: _significado ? 'Significado\nincluido' : 'Sin\nsignificado',
          onTap: () => _cambiar(() => _significado = !_significado),
          child: ColoredBox(
            color: _significado
                ? Cajita.rojoOscuro.withAlpha(30)
                : const Color(0xFFF2F2F2),
            child: Icon(
              _significado ? Icons.notes_rounded : Icons.notes_outlined,
              color: _significado ? Cajita.rojoOscuro : Colors.black38,
            ),
          ),
        ),
      ]);

  Widget _botones() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _trabajando ? null : _guardar,
                icon: const Icon(Icons.download_rounded),
                label: const Text('Guardar'),
                style: FilledButton.styleFrom(
                  backgroundColor: Cajita.rojoOscuro,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _trabajando ? null : _compartir,
                icon: const Icon(Icons.share_rounded),
                label: const Text('Compartir'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Cajita.rojoOscuro,
                  side: const BorderSide(color: Cajita.rojoOscuro, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      );
}

/// Un botoncito redondeado con su nombre abajo.
class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.elegida,
    required this.etiqueta,
    required this.onTap,
    required this.child,
  });

  final bool elegida;
  final String etiqueta;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 50,
              height: 50,
              padding: EdgeInsets.all(elegida ? 2.5 : 1),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: elegida ? Cajita.rojoOscuro : const Color(0x33000000),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: child,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              etiqueta,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.15,
                fontWeight: elegida ? FontWeight.w700 : FontWeight.w500,
                color: elegida ? Cajita.rojoOscuro : const Color(0xFF8A5A44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
