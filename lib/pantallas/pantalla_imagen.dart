import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../datos/promesas.dart';
import '../widgets/cajita.dart';
import '../widgets/disenos.dart';
import '../widgets/fondos.dart';
import '../widgets/tarjeta_promesa.dart';

/// Editor de imagen: diseño, color, letra, formato y más ajustes.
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
  static const _crema = Color(0xFFFFF8EC);

  final _clave = GlobalKey();
  late final List<Plantilla> _plantillas = plantillasPara(widget.color);

  int _plantilla = 0;
  int _paleta = 0;
  Paleta? _paletaMia;
  int _fuente = indiceDeFuente('Manuscrita');
  int _formato = 0;
  bool _significado = true;
  bool _fuenteElegida = false;
  Ajustes _ajustes = const Ajustes(marco: false);
  File? _foto;
  bool _trabajando = false;

  Plantilla get _plantillaActual => _plantillas[_plantilla];
  Paleta get _paletaActual =>
      _paletaMia ?? _plantillaActual.paletas[_paleta];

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
      final nombre = p.getString('img_plantilla_nombre');
      var plantilla = _plantillas.indexWhere((x) => x.nombre == nombre);
      if (plantilla < 0 || _plantillas[plantilla].tipo == TipoFondo.foto) {
        plantilla = 0;
      }
      setState(() {
        _plantilla = plantilla;
        _paleta = (p.getInt('img_paleta') ?? 0)
            .clamp(0, _plantillas[plantilla].paletas.length - 1)
            .toInt();
        _fuente = indiceDeFuente(p.getString('img_fuente_nombre') ??
            _plantillas[plantilla].fuenteSugerida);
        _fuenteElegida = p.getBool('img_fuente_elegida') ?? false;
        _formato =
            (p.getInt('img_formato') ?? 0).clamp(0, formatos.length - 1).toInt();
        _significado = p.getBool('img_significado') ?? true;
        _ajustes = Ajustes(
          tamano: p.getDouble('img_tamano') ?? 1.0,
          izquierda: p.getBool('img_izquierda') ?? false,
          marco: p.getBool('img_marco') ?? _plantillas[plantilla].marco,
          sombra: p.getBool('img_sombra') ?? _plantillas[plantilla].sombra,
          marca: p.getBool('img_marca') ?? true,
          adorno: p.getString('img_adorno'),
        );
      });
    } catch (_) {}
  }

  Future<void> _guardarPreferencias() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('img_plantilla_nombre', _plantillaActual.nombre);
      await p.setInt('img_paleta', _paleta);
      await p.setString('img_fuente_nombre', fuentes[_fuente].nombre);
      await p.setBool('img_fuente_elegida', _fuenteElegida);
      await p.setInt('img_formato', _formato);
      await p.setBool('img_significado', _significado);
      await p.setDouble('img_tamano', _ajustes.tamano);
      await p.setBool('img_izquierda', _ajustes.izquierda);
      await p.setBool('img_marco', _ajustes.marco);
      await p.setBool('img_sombra', _ajustes.sombra);
      await p.setBool('img_marca', _ajustes.marca);
      final adorno = _ajustes.adorno;
      if (adorno == null) {
        await p.remove('img_adorno');
      } else {
        await p.setString('img_adorno', adorno);
      }
    } catch (_) {}
  }

  void _cambiar(VoidCallback cambio) {
    setState(cambio);
    _guardarPreferencias();
  }

  void _elegirPlantilla(int i) {
    _cambiar(() {
      _plantilla = i;
      _paleta = 0;
      _paletaMia = null;
      if (!_fuenteElegida) {
        _fuente = indiceDeFuente(_plantillas[i].fuenteSugerida);
      }
      _ajustes = _ajustes.copiar(
        marco: _plantillas[i].marco,
        sombra: _plantillas[i].sombra,
      );
    });
    if (_plantillas[i].tipo == TipoFondo.foto && _foto == null) {
      _elegirFoto();
    }
  }

  Future<void> _elegirFoto() async {
    try {
      final elegida = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2160,
        imageQuality: 92,
      );
      if (elegida == null || !mounted) return;
      setState(() => _foto = File(elegida.path));
    } catch (_) {
      _aviso('No se pudo abrir la galería.');
    }
  }

  // ---------- Imagen ----------

  /// Convierte la tarjeta en una imagen PNG de 1080 px de ancho.
  Future<Uint8List> _crearPng() async {
    try {
      await GoogleFonts.pendingFonts();
    } catch (_) {}
    await WidgetsBinding.instance.endOfFrame;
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
    final plantilla = _plantillaActual;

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
                          paleta: _paletaActual,
                          fuente: fuentes[_fuente],
                          formato: formatos[_formato],
                          conSignificado: _significado,
                          ajustes: _ajustes,
                          foto: _foto,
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
                length: 5,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const TabBar(
                      labelColor: Cajita.rojoOscuro,
                      unselectedLabelColor: _marron,
                      indicatorColor: Cajita.rojoOscuro,
                      dividerColor: Colors.transparent,
                      labelPadding: EdgeInsets.zero,
                      labelStyle:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      unselectedLabelStyle: TextStyle(fontSize: 13),
                      tabs: [
                        Tab(text: 'Diseño'),
                        Tab(text: 'Color'),
                        Tab(text: 'Letra'),
                        Tab(text: 'Formato'),
                        Tab(text: 'Más'),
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
                          _pestanaMas(),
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

  Widget _icono(IconData icono, {bool activo = false, String? texto}) =>
      ColoredBox(
        color: activo ? Cajita.rojoOscuro.withAlpha(30) : _crema,
        child: Center(
          child: texto != null
              ? Text(texto, style: const TextStyle(fontSize: 22))
              : Icon(icono,
                  color: activo ? Cajita.rojoOscuro : const Color(0xFF6B4A3A)),
        ),
      );

  Widget _pestanaDiseno() => _fila([
        _Opcion(
          elegida: false,
          etiqueta: 'Ver\ntodos',
          onTap: _verTodosLosDisenos,
          child: _icono(Icons.grid_view_rounded),
        ),
        for (var i = 0; i < _plantillas.length; i++)
          _Opcion(
            elegida: i == _plantilla,
            etiqueta: _plantillas[i].nombreCorto,
            onTap: () => _elegirPlantilla(i),
            child: FondoTarjeta(
              tipo: _plantillas[i].tipo,
              paleta: _plantillas[i].paletas.first,
              foto: _foto,
            ),
          ),
      ]);

  Widget _pestanaColor(Plantilla plantilla) => _fila([
        if (plantilla.tipo == TipoFondo.foto)
          _Opcion(
            elegida: false,
            etiqueta: _foto == null ? 'Elegir\nfoto' : 'Cambiar\nfoto',
            onTap: _elegirFoto,
            child: _icono(Icons.add_photo_alternate_rounded),
          ),
        _Opcion(
          elegida: _paletaMia != null,
          etiqueta: 'Mis\ncolores',
          onTap: _abrirColoresLibres,
          child: _icono(Icons.palette_rounded, activo: _paletaMia != null),
        ),
        for (var i = 0; i < plantilla.paletas.length; i++)
          _Opcion(
            elegida: _paletaMia == null && i == _paleta,
            etiqueta: plantilla.paletas[i].nombre,
            onTap: () => _cambiar(() {
              _paleta = i;
              _paletaMia = null;
            }),
            child: Stack(
              fit: StackFit.expand,
              children: [
                FondoTarjeta(
                  tipo: plantilla.tipo,
                  paleta: plantilla.paletas[i],
                  foto: _foto,
                ),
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
              color: _crema,
              child: Center(
                child: Text(
                  'Aa',
                  style: fuentes[i].verso(
                    TextStyle(
                      fontSize: 20 * fuentes[i].escala,
                      color: const Color(0xFF3B2A20),
                    ),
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
              color: _crema,
              child: Center(
                child: Container(
                  width: formatos[i].proporcion >= 1
                      ? 30
                      : 30 * formatos[i].proporcion,
                  height: formatos[i].proporcion >= 1
                      ? 30 / formatos[i].proporcion
                      : 30,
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
          etiqueta: _significado ? 'Con\nsignificado' : 'Sin\nsignificado',
          onTap: () => _cambiar(() => _significado = !_significado),
          child: _icono(Icons.notes_rounded, activo: _significado),
        ),
      ]);

  Widget _pestanaMas() {
    final a = _ajustes;
    return _fila([
      _Opcion(
        elegida: false,
        etiqueta: 'Letra\nmás chica',
        onTap: a.tamano <= 0.7
            ? () {}
            : () => _cambiar(() => _ajustes = a.copiar(tamano: a.tamano - 0.1)),
        child: _icono(Icons.text_decrease_rounded),
      ),
      _Opcion(
        elegida: false,
        etiqueta: 'Letra\nmás grande',
        onTap: a.tamano >= 1.4
            ? () {}
            : () => _cambiar(() => _ajustes = a.copiar(tamano: a.tamano + 0.1)),
        child: _icono(Icons.text_increase_rounded),
      ),
      _Opcion(
        elegida: a.izquierda,
        etiqueta: a.izquierda ? 'A la\nizquierda' : 'Centrado',
        onTap: () =>
            _cambiar(() => _ajustes = a.copiar(izquierda: !a.izquierda)),
        child: _icono(
          a.izquierda
              ? Icons.format_align_left_rounded
              : Icons.format_align_center_rounded,
          activo: a.izquierda,
        ),
      ),
      _Opcion(
        elegida: a.marco,
        etiqueta: 'Marco',
        onTap: () => _cambiar(() => _ajustes = a.copiar(marco: !a.marco)),
        child: _icono(Icons.crop_square_rounded, activo: a.marco),
      ),
      _Opcion(
        elegida: a.sombra,
        etiqueta: 'Sombra\nen letras',
        onTap: () => _cambiar(() => _ajustes = a.copiar(sombra: !a.sombra)),
        child: _icono(Icons.format_color_text_rounded, activo: a.sombra),
      ),
      _Opcion(
        elegida: a.marca,
        etiqueta: 'Nombre\nde la app',
        onTap: () => _cambiar(() => _ajustes = a.copiar(marca: !a.marca)),
        child: _icono(Icons.label_rounded, activo: a.marca),
      ),
      const SizedBox(width: 6),
      _Opcion(
        elegida: a.adorno == null,
        etiqueta: 'Adorno\nautomático',
        onTap: () => _cambiar(() => _ajustes = a.copiar(adornoAuto: true)),
        child: _icono(Icons.auto_awesome_rounded, activo: a.adorno == null),
      ),
      _Opcion(
        elegida: a.adorno == '',
        etiqueta: 'Sin\nadorno',
        onTap: () => _cambiar(() => _ajustes = a.copiar(adorno: '')),
        child: _icono(Icons.block_rounded, activo: a.adorno == ''),
      ),
      for (final s in adornos)
        _Opcion(
          elegida: a.adorno == s,
          etiqueta: 'Adorno',
          onTap: () => _cambiar(() => _ajustes = a.copiar(adorno: s)),
          child: _icono(Icons.star, activo: a.adorno == s, texto: s),
        ),
    ]);
  }

  // ---------- Todos los diseños en grilla ----------

  Future<void> _verTodosLosDisenos() async {
    final elegido = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF6EA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (contexto) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (contexto, scroll) => Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'Elegí un diseño (${_plantillas.length})',
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Cajita.rojoOscuro,
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.82,
                ),
                itemCount: _plantillas.length,
                itemBuilder: (_, i) {
                  final pl = _plantillas[i];
                  final elegida = i == _plantilla;
                  return GestureDetector(
                    onTap: () => Navigator.of(contexto).pop(i),
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(elegida ? 3 : 1),
                            decoration: BoxDecoration(
                              color: elegida
                                  ? Cajita.rojoOscuro
                                  : const Color(0x26000000),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: RepaintBoundary(
                                child: FittedBox(
                                  fit: BoxFit.cover,
                                  child: TarjetaPromesa(
                                    promesa: widget.promesa,
                                    plantilla: pl,
                                    paleta: pl.paletas.first,
                                    fuente: fuentes[_fuenteElegida
                                        ? _fuente
                                        : indiceDeFuente(pl.fuenteSugerida)],
                                    formato: formatos[0],
                                    conSignificado: false,
                                    ajustes: Ajustes(
                                      marco: pl.marco,
                                      sombra: pl.sombra,
                                      marca: false,
                                    ),
                                    foto: _foto,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          pl.nombreCorto,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                elegida ? FontWeight.w700 : FontWeight.w500,
                            color: elegida ? Cajita.rojoOscuro : _marron,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (elegido != null && mounted) _elegirPlantilla(elegido);
  }

  // ---------- Colores propios ----------

  Future<void> _abrirColoresLibres() async {
    final base = _paletaActual;
    final tipo = _plantillaActual.tipo;
    var fondo1 = base.fondo.first.withAlpha(255);
    var fondo2 = base.fondo.last.withAlpha(255);
    var letras = base.texto;
    var detalles = base.acento;

    void aplicar() => _cambiar(
          () => _paletaMia = paletaLibre(tipo, fondo1, fondo2, letras, detalles),
        );

    aplicar();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      barrierColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (contexto) => StatefulBuilder(
        builder: (contexto, refrescar) {
          Widget grupo(String titulo, Color actual, ValueChanged<Color> elegir) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Cajita.rojoOscuro,
                    ),
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (final c in coloresLibres)
                        GestureDetector(
                          onTap: () {
                            refrescar(() => elegir(c));
                            aplicar();
                          },
                          child: Container(
                            width: 34,
                            height: 34,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: c == actual
                                    ? Cajita.rojoOscuro
                                    : const Color(0x33000000),
                                width: c == actual ? 3 : 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  grupo(
                    tipo == TipoFondo.foto ? 'Filtro sobre la foto' : 'Fondo',
                    fondo1,
                    (c) => fondo1 = c,
                  ),
                  if (tipo != TipoFondo.foto &&
                      tipo != TipoFondo.minimalista &&
                      tipo != TipoFondo.lunares)
                    grupo('Segundo color del fondo', fondo2, (c) => fondo2 = c),
                  grupo('Letras', letras, (c) => letras = c),
                  grupo('Cita y detalles', detalles, (c) => detalles = c),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => Navigator.of(contexto).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: Cajita.rojoOscuro,
                    ),
                    child: const Text('Listo'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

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
              overflow: TextOverflow.ellipsis,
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
