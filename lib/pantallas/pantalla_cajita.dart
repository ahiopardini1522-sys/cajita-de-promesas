import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../datos/almacen_promesas.dart';
import '../utilidades/fecha.dart';
import '../utilidades/recordatorio.dart';
import '../utilidades/sonidos.dart';
import '../utilidades/widget_inicio.dart';
import '../widgets/cajita.dart';
import '../widgets/papelito.dart';
import 'pantalla_imagen.dart';
import 'pantalla_mis_promesas.dart';

class PantallaCajita extends StatefulWidget {
  const PantallaCajita({super.key});

  @override
  State<PantallaCajita> createState() => _PantallaCajitaState();
}

class _PantallaCajitaState extends State<PantallaCajita>
    with TickerProviderStateMixin {
  late final AnimationController _anim;
  late final AnimationController _respirar;
  late final Animation<double> _tapa;
  late final Animation<double> _salida;
  late final Animation<double> _desenrollar;
  late final Animation<double> _botones;
  late final AnimationController _latido;

  final _almacen = AlmacenPromesas();
  PromesaDelDia? _hoy;
  PromesaDelDia _mostrada = const PromesaDelDia(indice: 0, indiceColor: 0);
  bool _ocupado = false;
  bool _favorita = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _respirar = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _tapa = CurvedAnimation(
      parent: _anim,
      curve: const Interval(0.0, 0.22, curve: Curves.easeOutBack),
    );
    _salida = CurvedAnimation(
      parent: _anim,
      curve: const Interval(0.18, 0.55, curve: Curves.easeInOutCubic),
    );
    _desenrollar = CurvedAnimation(
      parent: _anim,
      curve: const Interval(0.55, 0.95, curve: Curves.easeInOut),
    );
    _botones = CurvedAnimation(
      parent: _anim,
      curve: const Interval(0.9, 1.0),
    );
    _latido = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _cargarHoy();
    RecordatorioDiario.rearmar();
    Sonidos.cargar().then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _cargarHoy() async {
    final hoy = await _almacen.promesaDeHoy();
    if (hoy != null) {
      actualizarWidget(hoy);
    } else {
      refrescarWidget();
    }
    if (!mounted) return;
    setState(() => _hoy = hoy);
  }

  @override
  void dispose() {
    _anim.dispose();
    _latido.dispose();
    _respirar.dispose();
    super.dispose();
  }

  Future<void> _tocarCajita() async {
    if (!_anim.isDismissed || _ocupado) return;
    _ocupado = true;
    HapticFeedback.mediumImpact();
    try {
      // Si hoy ya salió una, se vuelve a mostrar la misma.
      final yaSalio = await _almacen.promesaDeHoy();
      final elegida = yaSalio ?? await _almacen.sacarPromesaNueva();
      final favorita = await _almacen.esFavorita(elegida.indice);
      actualizarWidget(elegida);
      if (!mounted) return;
      setState(() {
        _hoy = elegida;
        _mostrada = elegida;
        _favorita = favorita;
      });
      Sonidos.tocar('abrir');
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted && _anim.isAnimating) Sonidos.tocar('papel');
      });
      _anim.forward();
    } finally {
      _ocupado = false;
    }
  }

  Future<void> _alternarFavorita() async {
    HapticFeedback.lightImpact();
    final marcada = await _almacen.alternarFavorita(_mostrada.indice);
    if (!mounted) return;
    setState(() => _favorita = marcada);
    if (marcada) {
      Sonidos.tocar('favorita');
      _latido.forward(from: 0);
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(marcada
            ? 'Guardada en tus favoritas ♥'
            : 'Quitada de tus favoritas'),
        duration: const Duration(seconds: 2),
      ));
  }

  Future<void> _abrirRecordatorio() async {
    final e = await RecordatorioDiario.estado();
    if (!mounted) return;
    var activo = e.activo;
    var hora = TimeOfDay(hour: e.hora, minute: e.minuto);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFFFBF5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (contexto) => StatefulBuilder(
        builder: (contexto, refrescar) {
          final textoHora =
              '${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}';
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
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
                  const SizedBox(height: 18),
                  const Text(
                    'Recordatorio diario',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Cajita.rojoOscuro,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Te avisamos todos los días que tu promesa te espera. '
                    'Si ese día ya la sacaste, no te molestamos.',
                    style: TextStyle(fontSize: 15, color: Color(0xFF8A5A44)),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: Cajita.rojoOscuro,
                    title: const Text(
                      'Avisarme todos los días',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    value: activo,
                    onChanged: (v) async {
                      refrescar(() => activo = v);
                      if (v) {
                        await RecordatorioDiario.activar(hora.hour, hora.minute);
                      } else {
                        await RecordatorioDiario.desactivar();
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    enabled: activo,
                    leading: const Icon(Icons.schedule_rounded,
                        color: Cajita.rojoOscuro),
                    title: const Text('Hora'),
                    trailing: Text(
                      textoHora,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Cajita.rojoOscuro,
                      ),
                    ),
                    onTap: () async {
                      final elegida = await showTimePicker(
                        context: contexto,
                        initialTime: hora,
                        helpText: '¿A qué hora te aviso?',
                      );
                      if (elegida == null) return;
                      refrescar(() => hora = elegida);
                      await RecordatorioDiario.activar(
                          elegida.hour, elegida.minute);
                    },
                  ),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: RecordatorioDiario.probar,
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Probar ahora cómo se ve'),
                    style: TextButton.styleFrom(
                      foregroundColor: Cajita.rojoOscuro,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _abrirMisPromesas() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PantallaMisPromesas()),
    );
  }

  void _crearImagen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PantallaImagen(
          promesa: _mostrada.promesa,
          color: _mostrada.color,
        ),
      ),
    );
  }

  void _verReflexion() {
    final promesa = _mostrada.promesa;
    final color = _mostrada.color;
    final oscuro = Color.lerp(color, Colors.black, 0.5)!;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFFBF5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final medidas = MediaQuery.of(context);
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: medidas.size.height * 0.8),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              12,
              24,
              28 + medidas.padding.bottom,
            ),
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    Icon(Icons.menu_book_rounded, color: oscuro),
                    const SizedBox(width: 8),
                    Text(
                      'Reflexión',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: oscuro,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color.lerp(color, Colors.white, 0.65),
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
                const SizedBox(height: 20),
                Text(
                  promesa.explicacion,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.55,
                    color: Color(0xFF3B2A20),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _volverALaCajita() {
    HapticFeedback.lightImpact();
    _anim.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final relleno = MediaQuery.of(context).padding;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF6EA), Color(0xFFF3D3B8)],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, medidas) {
            final alto = medidas.maxHeight;
            const margenInferior = 70.0;
            final inicioPapel = alto - margenInferior - Cajita.altoCuerpo - 10;
            final destinoPapel = relleno.top + 110;

            return AnimatedBuilder(
              animation: Listenable.merge([_anim, _respirar]),
              builder: (context, _) {
                final tSalida = _salida.value;
                final papelVisible = _anim.value > 0.18;
                final respiro = _anim.isDismissed
                    ? 1.0 + 0.025 * Curves.easeInOut.transform(_respirar.value)
                    : 1.0;

                return Stack(
                  children: [
                    // Título
                    Positioned(
                      top: relleno.top + 24,
                      left: 24,
                      right: 24,
                      child: const _Titulo(),
                    ),

                    // Botón del recordatorio
                    Positioned(
                      top: relleno.top + 6,
                      left: 6,
                      child: IgnorePointer(
                        ignoring: !_anim.isDismissed,
                        child: Opacity(
                          opacity: (1 - _anim.value * 4).clamp(0.0, 1.0),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Recordatorio diario',
                                onPressed: _abrirRecordatorio,
                                icon: const Icon(
                                  Icons.notifications_rounded,
                                  color: Cajita.rojoOscuro,
                                  size: 28,
                                ),
                              ),
                              IconButton(
                                tooltip: Sonidos.activo
                                    ? 'Silenciar sonidos'
                                    : 'Activar sonidos',
                                onPressed: () async {
                                  await Sonidos.alternar();
                                  if (!mounted) return;
                                  setState(() {});
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(SnackBar(
                                      content: Text(Sonidos.activo
                                          ? 'Sonidos activados'
                                          : 'Sonidos silenciados'),
                                      duration: const Duration(seconds: 2),
                                    ));
                                },
                                icon: Icon(
                                  Sonidos.activo
                                      ? Icons.volume_up_rounded
                                      : Icons.volume_off_rounded,
                                  color: Cajita.rojoOscuro,
                                  size: 26,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Botón "Mis promesas"
                    Positioned(
                      top: relleno.top + 6,
                      right: 6,
                      child: IgnorePointer(
                        ignoring: !_anim.isDismissed,
                        child: Opacity(
                          opacity: (1 - _anim.value * 4).clamp(0.0, 1.0),
                          child: IconButton(
                            tooltip: 'Mis promesas',
                            onPressed: _abrirMisPromesas,
                            icon: const Icon(
                              Icons.collections_bookmark_rounded,
                              color: Cajita.rojoOscuro,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Cajita
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: margenInferior,
                      child: Center(
                        child: GestureDetector(
                          onTap: _tocarCajita,
                          child: Transform.scale(
                            scale: respiro,
                            alignment: Alignment.bottomCenter,
                            child: Cajita(apertura: _tapa.value),
                          ),
                        ),
                      ),
                    ),

                    // Indicación
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 26,
                      child: Opacity(
                        opacity: (1 - _anim.value * 4).clamp(0.0, 1.0),
                        child: Text(
                          _hoy == null
                              ? 'Tocá la cajita para sacar tu promesa de hoy'
                              : 'Ya sacaste tu promesa de hoy.\n'
                                  'Tocá la cajita para volver a leerla.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF8A5A44),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                    // Velo oscuro detrás del papelito
                    if (tSalida > 0)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ColoredBox(
                            color: Color.fromRGBO(0, 0, 0, 0.35 * tSalida),
                          ),
                        ),
                      ),

                    // Papelito que sale y se desenrolla
                    if (papelVisible)
                      Positioned(
                        top: lerpDouble(inicioPapel, destinoPapel, tSalida)!,
                        left: 0,
                        right: 0,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Transform.rotate(
                            angle: (1 - tSalida) * math.pi / 2,
                            alignment: Alignment.topCenter,
                            child: Transform.scale(
                              scale: lerpDouble(0.22, 1.0, tSalida)!,
                              alignment: Alignment.topCenter,
                              child: PapelitoDesenrollable(
                                promesa: _mostrada.promesa,
                                color: _mostrada.color,
                                progreso: _desenrollar.value,
                                fecha: fechaEnEspanol(DateTime.now()),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Destellos dorados al salir el papelito
                    if (papelVisible)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _Destellos(
                              estallido:
                                  ((_anim.value - 0.45) / 0.55).clamp(0.0, 1.0),
                              brillo: _anim.value >= 1 ? _respirar.value : -1,
                              centro: Offset(
                                medidas.maxWidth / 2,
                                destinoPapel + 130,
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Botón para volver
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 40,
                      child: IgnorePointer(
                        ignoring: _anim.value < 1,
                        child: Opacity(
                          opacity: _botones.value,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                onPressed: _alternarFavorita,
                                icon: AnimatedBuilder(
                                  animation: _latido,
                                  builder: (_, hijo) => Transform.scale(
                                    scale: 1 +
                                        0.5 *
                                            math.sin(math.pi * _latido.value),
                                    child: hijo,
                                  ),
                                  child: Icon(
                                    _favorita
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                  ),
                                ),
                                label: Text(_favorita ? 'Favorita' : 'Guardar'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Cajita.rojo,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: _verReflexion,
                                icon: const Icon(Icons.menu_book_rounded),
                                label: const Text('Reflexión'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Cajita.dorado,
                                  foregroundColor: const Color(0xFF3B2A20),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: _crearImagen,
                                icon: const Icon(Icons.image_rounded),
                                label: const Text('Imagen'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Cajita.rojoOscuro,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: _volverALaCajita,
                                icon: const Icon(Icons.inventory_2_outlined),
                                label: const Text('Volver'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Cajita.rojoOscuro,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'Cajita de Promesas',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: Cajita.rojoOscuro,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Una promesa de Dios para tu día',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: Color(0xFF8A5A44)),
        ),
      ],
    );
  }
}


/// Estallido de estrellitas cuando sale el papelito, y un brillo suave
/// mientras se lee.
class _Destellos extends CustomPainter {
  _Destellos({
    required this.estallido,
    required this.brillo,
    required this.centro,
  });

  final double estallido;
  final double brillo;
  final Offset centro;

  static const _dorado = Color(0xFFFFD76E);

  void _estrella(Canvas canvas, Offset p, double r, Color c) {
    final camino = Path()
      ..moveTo(p.dx, p.dy - r)
      ..quadraticBezierTo(p.dx, p.dy, p.dx + r, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + r)
      ..quadraticBezierTo(p.dx, p.dy, p.dx - r, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - r)
      ..close();
    canvas.drawPath(camino, Paint()..color = c);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final azar = math.Random(5);
    if (estallido > 0 && estallido < 1) {
      final t = Curves.easeOutCubic.transform(estallido);
      final alfa = ((1 - estallido) * 255).round().clamp(0, 255).toInt();
      for (var i = 0; i < 38; i++) {
        final angulo = azar.nextDouble() * math.pi * 2;
        final distancia = 60 + azar.nextDouble() * 170;
        final r = 3 + azar.nextDouble() * 6;
        final p = centro +
            Offset(math.cos(angulo), math.sin(angulo)) * distancia * t +
            Offset(0, 40 * t * t);
        final c = (i % 3 == 0 ? Colors.white : _dorado).withAlpha(alfa);
        _estrella(canvas, p, r * (1 - 0.4 * t), c);
      }
    }
    if (brillo >= 0) {
      for (var i = 0; i < 9; i++) {
        final p = Offset(
          size.width * (0.08 + azar.nextDouble() * 0.84),
          centro.dy - 150 + azar.nextDouble() * 330,
        );
        final fase = (brillo + i / 9) % 1.0;
        final intensidad = math.sin(math.pi * fase);
        _estrella(
          canvas,
          p,
          2 + 4 * intensidad,
          _dorado.withAlpha((intensidad * 200).round()),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Destellos old) =>
      old.estallido != estallido || old.brillo != brillo || old.centro != centro;
}
