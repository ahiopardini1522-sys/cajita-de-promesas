import 'package:flutter/material.dart';

import '../datos/almacen_promesas.dart';
import '../datos/promesas.dart';
import '../utilidades/fecha.dart';
import '../utilidades/sonidos.dart';
import '../widgets/cajita.dart';
import 'pantalla_imagen.dart';

/// Historial de promesas que salieron y las favoritas.
class PantallaMisPromesas extends StatefulWidget {
  const PantallaMisPromesas({super.key, this.empezarEnFavoritas = false});

  final bool empezarEnFavoritas;

  @override
  State<PantallaMisPromesas> createState() => _PantallaMisPromesasState();
}

class _PantallaMisPromesasState extends State<PantallaMisPromesas> {
  static const _marron = Color(0xFF8A5A44);

  final _almacen = AlmacenPromesas();
  List<EntradaHistorial> _historial = [];
  List<int> _favoritas = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final h = await _almacen.historial();
    final f = await _almacen.favoritas();
    if (!mounted) return;
    setState(() {
      _historial = h;
      _favoritas = f;
      _cargando = false;
    });
  }

  /// Color del papelito para una favorita: el de la última vez que salió.
  PromesaDelDia _conColor(int indice) {
    for (final e in _historial) {
      if (e.promesa.indice == indice) return e.promesa;
    }
    return PromesaDelDia(
      indice: indice,
      indiceColor: indice % coloresPapelitos.length,
    );
  }

  Future<void> _alternar(int indice) async {
    final marcada = await _almacen.alternarFavorita(indice);
    if (marcada) Sonidos.tocar('favorita');
    final f = await _almacen.favoritas();
    if (mounted) setState(() => _favoritas = f);
  }

  void _abrir(PromesaDelDia p, DateTime? fecha) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFFBF5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (contexto) => StatefulBuilder(
        builder: (contexto, refrescar) {
          final promesa = p.promesa;
          final oscuro = Color.lerp(p.color, Colors.black, 0.5)!;
          final favorita = _favoritas.contains(p.indice);
          final medidas = MediaQuery.of(contexto);
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: medidas.size.height * 0.85),
            child: SingleChildScrollView(
              padding:
                  EdgeInsets.fromLTRB(24, 12, 24, 24 + medidas.padding.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (fecha != null)
                    Text(
                      fechaEnEspanol(fecha),
                      style: const TextStyle(color: _marron, fontSize: 14),
                    ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color.lerp(p.color, Colors.white, 0.65),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '“${promesa.texto}”',
                          style: const TextStyle(
                            fontFamily: 'serif',
                            fontSize: 17,
                            height: 1.4,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF3B2A20),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          promesa.cita,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: oscuro,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    promesa.explicacion,
                    style: const TextStyle(
                      fontSize: 16.5,
                      height: 1.55,
                      color: Color(0xFF3B2A20),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await _alternar(p.indice);
                            refrescar(() {});
                          },
                          icon: Icon(
                            favorita
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                          ),
                          label: Text(favorita ? 'Favorita' : 'Guardar'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Cajita.rojo,
                            side: const BorderSide(
                                color: Cajita.rojo, width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(contexto).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PantallaImagen(
                                  promesa: promesa,
                                  color: p.color,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.image_rounded),
                          label: const Text('Imagen'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Cajita.rojoOscuro,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.empezarEnFavoritas ? 1 : 0,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF6EA),
        appBar: AppBar(
          title: const Text(
            'Mis promesas',
            style: TextStyle(fontFamily: 'serif', fontWeight: FontWeight.w700),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: Cajita.rojoOscuro,
          elevation: 0,
          bottom: TabBar(
            labelColor: Cajita.rojoOscuro,
            unselectedLabelColor: _marron,
            indicatorColor: Cajita.rojoOscuro,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
            tabs: [
              Tab(text: 'Historial (${_historial.length})'),
              Tab(text: 'Favoritas (${_favoritas.length})'),
            ],
          ),
        ),
        body: _cargando
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _lista(
                    vacio: 'Todavía no sacaste ninguna promesa.\n'
                        'Tocá la cajita para sacar la primera.',
                    cantidad: _historial.length,
                    item: (i) => (_historial[i].promesa, _historial[i].fecha),
                  ),
                  _lista(
                    vacio: 'Todavía no tenés favoritas.\n'
                        'Tocá el corazón en una promesa para guardarla acá.',
                    cantidad: _favoritas.length,
                    item: (i) => (_conColor(_favoritas[i]), null),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _lista({
    required String vacio,
    required int cantidad,
    required (PromesaDelDia, DateTime?) Function(int) item,
  }) {
    if (cantidad == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            vacio,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: _marron, height: 1.5),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: cantidad,
      itemBuilder: (context, i) {
        final (p, fecha) = item(i);
        return _Fila(
          promesa: p,
          fecha: fecha,
          favorita: _favoritas.contains(p.indice),
          alTocar: () => _abrir(p, fecha),
          alTocarCorazon: () => _alternar(p.indice),
        );
      },
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.promesa,
    required this.fecha,
    required this.favorita,
    required this.alTocar,
    required this.alTocarCorazon,
  });

  final PromesaDelDia promesa;
  final DateTime? fecha;
  final bool favorita;
  final VoidCallback alTocar;
  final VoidCallback alTocarCorazon;

  @override
  Widget build(BuildContext context) {
    final oscuro = Color.lerp(promesa.color, Colors.black, 0.5)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Color.lerp(promesa.color, Colors.white, 0.72),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: alTocar,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 8, color: promesa.color),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          promesa.promesa.cita,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15.5,
                            color: oscuro,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          promesa.promesa.texto,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'serif',
                            fontStyle: FontStyle.italic,
                            fontSize: 14.5,
                            height: 1.35,
                            color: Color(0xFF3B2A20),
                          ),
                        ),
                        if (fecha != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            fechaEnEspanol(fecha!),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF8A5A44),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: alTocarCorazon,
                  icon: Icon(
                    favorita
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: Cajita.rojo,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
