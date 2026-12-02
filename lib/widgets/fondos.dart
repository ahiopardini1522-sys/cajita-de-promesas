import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'disenos.dart';

part 'fondos_mas.dart';

/// Dibuja el fondo de una plantilla. Se adapta a cualquier tamaño,
/// así sirve tanto para la imagen como para los botones chiquitos.
class FondoTarjeta extends StatelessWidget {
  const FondoTarjeta({
    super.key,
    required this.tipo,
    required this.paleta,
    this.foto,
  });

  final TipoFondo tipo;
  final Paleta paleta;
  final File? foto;

  List<Color> get _colores => paleta.fondo.length == 1
      ? [paleta.fondo[0], paleta.fondo[0]]
      : paleta.fondo;

  Widget _degradado({
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) =>
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: begin, end: end, colors: _colores),
        ),
      );

  Widget _vertical() =>
      _degradado(begin: Alignment.topCenter, end: Alignment.bottomCenter);

  Widget _con(Widget base, CustomPainter dibujo, [List<Widget> extra = const []]) =>
      Stack(
        fit: StackFit.expand,
        children: [base, CustomPaint(painter: dibujo), ...extra],
      );

  static const _resplandor = DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -1.1),
        radius: 0.9,
        colors: [Color(0x80FFFFFF), Color(0x00FFFFFF)],
      ),
    ),
  );

  static const _vineta = DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        radius: 1.0,
        colors: [Color(0x00000000), Color(0x59000000)],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final a = paleta.acento;
    switch (tipo) {
      case TipoFondo.papelito:
        return _con(_degradado(), _Renglones(a));
      case TipoFondo.degradado:
        return Stack(
          fit: StackFit.expand,
          children: [_vertical(), _resplandor],
        );
      case TipoFondo.acuarela:
        return _con(
          ColoredBox(color: paleta.fondo.first),
          _Acuarela(paleta.fondo.skip(1).toList()),
        );
      case TipoFondo.minimalista:
        return ColoredBox(color: paleta.fondo.first);
      case TipoFondo.noche:
        return _con(_vertical(), _Estrellas(a));
      case TipoFondo.madera:
        return _con(_degradado(), _Madera(paleta.fondo.last), [_vineta]);
      case TipoFondo.flores:
        return _con(_degradado(), _Flores(a));
      case TipoFondo.corazones:
        return _con(_degradado(), _Corazones(a));
      case TipoFondo.olas:
        return _con(_vertical(), _Olas(a), [_resplandor]);
      case TipoFondo.montanas:
        return _con(_vertical(), _Montanas(a));
      case TipoFondo.rayos:
        return _con(_vertical(), _Rayos(), [_resplandor]);
      case TipoFondo.bokeh:
        return _con(_degradado(), _Bokeh(a));
      case TipoFondo.geometrico:
        return _con(_degradado(), _Geometrico());
      case TipoFondo.confeti:
        return _con(_vertical(), _Confeti(a));
      case TipoFondo.pizarra:
        return _con(_degradado(), _Pizarra());
      case TipoFondo.kraft:
        return _con(_degradado(), _Kraft());
      case TipoFondo.marmol:
        return _con(
          _degradado(),
          _Marmol(a, paleta.fondo.first.computeLuminance() < 0.3),
        );
      case TipoFondo.hojas:
        return _con(_degradado(), _Hojas(a));
      case TipoFondo.nubes:
        return _con(_vertical(), _Nubes());
      case TipoFondo.cruz:
        return _con(_vertical(), _Cruz(a));
      case TipoFondo.lunares:
        return _con(ColoredBox(color: paleta.fondo.first), _Lunares(a));
      case TipoFondo.rayas:
        return _con(
          ColoredBox(color: paleta.fondo.first),
          _Rayas(paleta.fondo.last),
        );
      case TipoFondo.arcoiris:
        return _con(_vertical(), _Arcoiris());
      case TipoFondo.paloma:
        return _con(_vertical(), _Palomas(a), [_resplandor]);
      case TipoFondo.biblia:
        return _con(_vertical(), _Biblia(a));
      case TipoFondo.velas:
        return _con(_vertical(), _Velas(a));
      case TipoFondo.trigo:
        return _con(_vertical(), _Trigo(a));
      case TipoFondo.sol:
        return _con(_vertical(), _Sol(a));
      case TipoFondo.dunas:
        return _con(_vertical(), _Dunas(a));
      case TipoFondo.lluvia:
        return _con(_vertical(), _Lluvia(paleta.texto));
      case TipoFondo.nieve:
        return _con(_vertical(), _Nieve());
      case TipoFondo.mariposas:
        return _con(_degradado(), _Mariposas(a));
      case TipoFondo.globos:
        return _con(_vertical(), _Globos(), [_resplandor]);
      case TipoFondo.galaxia:
        return _con(_degradado(), _Galaxia(a));
      case TipoFondo.cuadrille:
        return _con(ColoredBox(color: paleta.fondo.first), _Cuadrille(a));
      case TipoFondo.ondas:
        return _con(_degradado(), _Ondas(paleta.texto));
      case TipoFondo.guirnalda:
        return _con(_vertical(), _Guirnalda());
      case TipoFondo.carta:
        return _con(
          ColoredBox(color: paleta.fondo.first),
          _Carta(a, paleta.fondo.first),
        );
      case TipoFondo.pergamino:
        return _con(
          ColoredBox(color: paleta.fondo.first),
          _Pergamino(paleta.fondo.last),
        );
      case TipoFondo.polaroid:
        return _con(_degradado(), _Polaroid());
      case TipoFondo.corona:
        return _con(
          _degradado(),
          _Corona(Color.lerp(const Color(0xFF4C8C4A), a, 0.15)!, a),
        );
      case TipoFondo.laurel:
        return _con(_vertical(), _Laurel(a));
      case TipoFondo.abstracto:
        return _con(ColoredBox(color: paleta.fondo.first), _Abstracto(a));
      case TipoFondo.ladrillos:
        return _con(
          ColoredBox(color: paleta.fondo.last),
          _Ladrillos(paleta.fondo.first),
        );
      case TipoFondo.tulipanes:
        return _con(_vertical(), _Tulipanes(a));
      case TipoFondo.faro:
        return _con(_vertical(), _Faro(a));
      case TipoFondo.foto:
        final f = foto;
        if (f == null) {
          return DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF9E9E9E), Color(0xFF5F5F5F)],
              ),
            ),
            child: LayoutBuilder(
              builder: (_, c) => Icon(
                Icons.add_photo_alternate_rounded,
                color: Colors.white70,
                size: c.maxWidth * 0.4,
              ),
            ),
          );
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.file(f, fit: BoxFit.cover, gaplessPlayback: true),
            ColoredBox(color: paleta.fondo.first),
          ],
        );
    }
  }
}

double _k(Size s) => s.width / 360;

/// Para dibujos que no deben tapar el centro (donde va el texto).
bool _enElCentro(Offset p, Size s) =>
    (p.dx - s.width / 2).abs() < s.width * 0.32 &&
    p.dy > s.height * 0.14 &&
    p.dy < s.height * 0.86;

abstract class _Dibujo extends CustomPainter {
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Renglones de cuaderno y un pedacito de cinta arriba.
class _Renglones extends _Dibujo {
  _Renglones(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final linea = Paint()
      ..color = color.withAlpha(30)
      ..strokeWidth = 1 * k;
    for (var y = 40 * k; y < size.height; y += 26 * k) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linea);
    }
    canvas.drawLine(
      Offset(22 * k, 0),
      Offset(22 * k, size.height),
      Paint()
        ..color = const Color(0x40C62828)
        ..strokeWidth = 1.2 * k,
    );
    canvas.save();
    canvas.translate(size.width / 2, 6 * k);
    canvas.rotate(-0.05);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 90 * k, height: 24 * k),
      Paint()..color = const Color(0x8CFFFFFF),
    );
    canvas.restore();
  }
}

/// Manchas suaves de color, como pintura con agua.
class _Acuarela extends _Dibujo {
  _Acuarela(this.colores);
  final List<Color> colores;

  static const _manchas = [
    [0.05, 0.05, 0.42],
    [0.95, 0.12, 0.36],
    [0.10, 0.95, 0.40],
    [0.92, 0.90, 0.44],
    [0.55, -0.02, 0.26],
    [0.48, 1.02, 0.28],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (colores.isEmpty) return;
    final lado = math.min(size.width, size.height);
    for (var i = 0; i < _manchas.length; i++) {
      final m = _manchas[i];
      final color = colores[i % colores.length];
      final centro = Offset(m[0] * size.width, m[1] * size.height);
      final radio = m[2] * size.width;
      canvas.drawCircle(
        centro,
        radio,
        Paint()
          ..color = color.withAlpha(170)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, lado * 0.09),
      );
      canvas.drawCircle(
        centro + Offset(radio * 0.3, radio * 0.2),
        radio * 0.55,
        Paint()
          ..color = color.withAlpha(120)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, lado * 0.05),
      );
    }
  }
}

/// Estrellitas doradas y blancas, siempre en el mismo lugar.
class _Estrellas extends _Dibujo {
  _Estrellas(this.dorado);
  final Color dorado;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(7);
    final cantidad = (110 * size.height / size.width).round();
    for (var i = 0; i < cantidad; i++) {
      final p = Offset(
        azar.nextDouble() * size.width,
        azar.nextDouble() * size.height,
      );
      final r = (0.4 + azar.nextDouble() * 1.3) * k;
      final color = azar.nextDouble() < 0.35 ? dorado : Colors.white;
      canvas.drawCircle(
          p, r, Paint()..color = color.withAlpha(90 + azar.nextInt(150)));
    }
    final brillo = Paint()
      ..color = dorado.withAlpha(220)
      ..strokeWidth = 1.2 * k
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 7; i++) {
      final p = Offset(
        azar.nextDouble() * size.width,
        azar.nextDouble() * size.height,
      );
      final l = (4 + azar.nextDouble() * 5) * k;
      canvas.drawLine(p - Offset(l, 0), p + Offset(l, 0), brillo);
      canvas.drawLine(p - Offset(0, l), p + Offset(0, l), brillo);
      canvas.drawCircle(
        p,
        l * 0.8,
        Paint()
          ..color = dorado.withAlpha(60)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, l * 0.6),
      );
    }
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.08),
      28 * k,
      Paint()
        ..color = dorado.withAlpha(70)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 30 * k),
    );
  }
}

/// Tablas de madera con vetas onduladas.
class _Madera extends _Dibujo {
  _Madera(this.oscuro);
  final Color oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(3);
    final altoTabla = 72 * k;
    final oscura = Color.lerp(oscuro, Colors.black, 0.45)!;

    for (var y0 = 0.0; y0 < size.height; y0 += altoTabla) {
      const vetas = 9;
      for (var v = 0; v < vetas; v++) {
        final base = y0 + (v + 0.5) * altoTabla / vetas;
        final amp = (1.5 + azar.nextDouble() * 3) * k;
        final frec = 0.01 + azar.nextDouble() * 0.02;
        final fase = azar.nextDouble() * math.pi * 2;
        final camino = Path()..moveTo(0, base);
        for (var x = 0.0; x <= size.width; x += 6 * k) {
          camino.lineTo(x, base + math.sin(x / k * frec + fase) * amp);
        }
        canvas.drawPath(
          camino,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = (0.6 + azar.nextDouble() * 1.4) * k
            ..color = oscura.withAlpha(25 + azar.nextInt(40)),
        );
      }
      if (azar.nextDouble() < 0.5) {
        final c = Offset(
          azar.nextDouble() * size.width,
          y0 + altoTabla * (0.3 + azar.nextDouble() * 0.4),
        );
        for (var r = 1; r <= 3; r++) {
          canvas.drawOval(
            Rect.fromCenter(
                center: c, width: 18.0 * r * k, height: 7.0 * r * k),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1 * k
              ..color = oscura.withAlpha(60 - r * 12),
          );
        }
      }
      canvas.drawLine(
        Offset(0, y0),
        Offset(size.width, y0),
        Paint()
          ..color = oscura.withAlpha(130)
          ..strokeWidth = 2 * k,
      );
      canvas.drawLine(
        Offset(0, y0 + 2 * k),
        Offset(size.width, y0 + 2 * k),
        Paint()
          ..color = Colors.white.withAlpha(25)
          ..strokeWidth = 1 * k,
      );
    }
  }
}

/// Flores en las esquinas.
class _Flores extends _Dibujo {
  _Flores(this.color);
  final Color color;

  static const _lugares = [
    [0.06, 0.05, 0.15],
    [0.25, 0.02, 0.08],
    [0.02, 0.19, 0.08],
    [0.93, 0.04, 0.07],
    [0.95, 0.96, 0.16],
    [0.74, 0.99, 0.09],
    [0.99, 0.80, 0.08],
    [0.05, 0.97, 0.07],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final claro = Color.lerp(color, Colors.white, 0.45)!;
    final hoja = Color.lerp(const Color(0xFF4C8C4A), color, 0.15)!;
    for (var i = 0; i < _lugares.length; i++) {
      final l = _lugares[i];
      final c = Offset(l[0] * size.width, l[1] * size.height);
      final r = l[2] * size.width;
      // Hojitas
      for (var j = 0; j < 2; j++) {
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(i * 0.9 + j * 2.6);
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(0, -r * 1.25), width: r * 0.55, height: r * 1.1),
          Paint()..color = hoja.withAlpha(170),
        );
        canvas.restore();
      }
      // Pétalos
      const petalos = 6;
      final pintura = Paint()
        ..color = (i.isEven ? color : claro).withAlpha(215);
      for (var j = 0; j < petalos; j++) {
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(j * 2 * math.pi / petalos + i);
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(0, -r * 0.5), width: r * 0.6, height: r),
          pintura,
        );
        canvas.restore();
      }
      canvas.drawCircle(c, r * 0.24, Paint()..color = const Color(0xFFFFD36E));
    }
  }
}

Path _corazon(double s) => Path()
  ..moveTo(0, s * 0.45)
  ..cubicTo(-s * 0.9, -s * 0.1, -s * 0.35, -s * 0.75, 0, -s * 0.3)
  ..cubicTo(s * 0.35, -s * 0.75, s * 0.9, -s * 0.1, 0, s * 0.45)
  ..close();

/// Corazones de distintos tamaños.
class _Corazones extends _Dibujo {
  _Corazones(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(11);
    final cantidad = (40 * size.height / size.width).round();
    for (var i = 0; i < cantidad; i++) {
      final p = Offset(
        azar.nextDouble() * size.width,
        azar.nextDouble() * size.height,
      );
      final s = (10 + azar.nextDouble() * 28) * k;
      final alfa = 50 + azar.nextInt(110);
      final giro = (azar.nextDouble() - 0.5) * 0.8;
      if (_enElCentro(p, size) && azar.nextDouble() < 0.85) continue;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(giro);
      canvas.drawPath(
        _corazon(s),
        Paint()
          ..color = (i % 3 == 0 ? Colors.white : color).withAlpha(alfa),
      );
      canvas.restore();
    }
  }
}

/// Olas abajo.
class _Olas extends _Dibujo {
  _Olas(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    for (var i = 0; i < 3; i++) {
      final base = size.height * (0.82 + i * 0.06);
      final amp = (8 - i * 1.5) * k;
      final fase = i * 1.7;
      final camino = Path()..moveTo(0, base);
      for (var x = 0.0; x <= size.width + 4; x += 4 * k) {
        camino.lineTo(x, base + math.sin(x / (38 * k) + fase) * amp);
      }
      camino
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        camino,
        Paint()
          ..color = Color.lerp(color, Colors.white, 0.6 - i * 0.25)!
              .withAlpha(130 + i * 45),
      );
    }
    // Gaviotas
    final ave = Paint()
      ..color = color.withAlpha(140)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 * k
      ..strokeCap = StrokeCap.round;
    for (final p in [
      Offset(size.width * 0.78, size.height * 0.1),
      Offset(size.width * 0.86, size.height * 0.07),
      Offset(size.width * 0.15, size.height * 0.12),
    ]) {
      final w = 8 * k;
      canvas.drawPath(
        Path()
          ..moveTo(p.dx - w, p.dy)
          ..quadraticBezierTo(p.dx - w / 2, p.dy - w * 0.6, p.dx, p.dy)
          ..quadraticBezierTo(p.dx + w / 2, p.dy - w * 0.6, p.dx + w, p.dy),
        ave,
      );
    }
  }
}

/// Sol y montañas abajo.
class _Montanas extends _Dibujo {
  _Montanas(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(21);
    final sol = Offset(size.width * 0.5, size.height * 0.8);
    canvas.drawCircle(
      sol,
      60 * k,
      Paint()
        ..color = Colors.white.withAlpha(120)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 30 * k),
    );
    canvas.drawCircle(
        sol, 34 * k, Paint()..color = const Color(0xFFFFF3C4).withAlpha(200));
    for (var i = 0; i < 3; i++) {
      final base = size.height * (0.76 + i * 0.07);
      final camino = Path()..moveTo(0, size.height);
      camino.lineTo(0, base - azar.nextDouble() * 30 * k);
      const picos = 6;
      for (var j = 1; j <= picos; j++) {
        final x = size.width * j / picos;
        final alto = (15 + azar.nextDouble() * 45) * k;
        camino.lineTo(x - size.width / picos / 2, base - alto);
        camino.lineTo(x, base - azar.nextDouble() * 12 * k);
      }
      camino
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        camino,
        Paint()
          ..color =
              Color.lerp(color, Colors.white, 0.55 - i * 0.25)!.withAlpha(235),
      );
    }
  }
}

/// Rayos de luz que bajan desde arriba.
class _Rayos extends _Dibujo {
  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, -size.height * 0.05);
    final largo = size.height * 2;
    const rayos = 28;
    final pintura = Paint()..color = Colors.white.withAlpha(38);
    for (var i = 0; i < rayos; i += 2) {
      final a1 = math.pi * i / rayos;
      final a2 = math.pi * (i + 1) / rayos;
      canvas.drawPath(
        Path()
          ..moveTo(centro.dx, centro.dy)
          ..lineTo(centro.dx + math.cos(a1) * largo,
              centro.dy + math.sin(a1) * largo)
          ..lineTo(centro.dx + math.cos(a2) * largo,
              centro.dy + math.sin(a2) * largo)
          ..close(),
        pintura,
      );
    }
  }
}

/// Círculos de luz desenfocados.
class _Bokeh extends _Dibujo {
  _Bokeh(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(5);
    final cantidad = (38 * size.height / size.width).round();
    final medio = Color.lerp(color, Colors.white, 0.5)!;
    for (var i = 0; i < cantidad; i++) {
      final p = Offset(
        azar.nextDouble() * size.width,
        azar.nextDouble() * size.height,
      );
      final r = (8 + azar.nextDouble() * 34) * k;
      final c = [color, Colors.white, medio][i % 3];
      canvas.drawCircle(
        p,
        r,
        Paint()
          ..color = c.withAlpha(25 + azar.nextInt(70))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.25),
      );
      if (i % 4 == 0) {
        canvas.drawCircle(
          p,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1 * k
            ..color = c.withAlpha(60),
        );
      }
    }
  }
}

/// Triángulos de luz y sombra.
class _Geometrico extends _Dibujo {
  @override
  void paint(Canvas canvas, Size size) {
    final azar = math.Random(9);
    const cols = 5;
    final paso = size.width / cols;
    final filas = (size.height / paso).ceil() + 1;
    final puntos = List.generate(
      filas + 1,
      (f) => List.generate(cols + 1, (c) {
        final borde = c == 0 || c == cols;
        return Offset(
          c * paso + (borde ? 0 : (azar.nextDouble() - 0.5) * paso * 0.6),
          f * paso + (azar.nextDouble() - 0.5) * paso * 0.6,
        );
      }),
    );
    void tri(Offset a, Offset b, Offset c) {
      final blanco = azar.nextBool();
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(c.dx, c.dy)
          ..close(),
        Paint()
          ..color = (blanco ? Colors.white : Colors.black)
              .withAlpha(azar.nextInt(blanco ? 40 : 30)),
      );
    }

    for (var f = 0; f < filas; f++) {
      for (var c = 0; c < cols; c++) {
        tri(puntos[f][c], puntos[f][c + 1], puntos[f + 1][c]);
        tri(puntos[f][c + 1], puntos[f + 1][c + 1], puntos[f + 1][c]);
      }
    }
  }
}

/// Papelitos de fiesta.
class _Confeti extends _Dibujo {
  _Confeti(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(4);
    final colores = [
      color,
      const Color(0xFFFFC93C),
      const Color(0xFF5BC0EB),
      const Color(0xFF9BC53D),
      const Color(0xFFFA7921),
      const Color(0xFFC3A6FF),
      const Color(0xFFFF6B9A),
    ];
    final cantidad = (110 * size.height / size.width).round();
    for (var i = 0; i < cantidad; i++) {
      final p = Offset(
        azar.nextDouble() * size.width,
        azar.nextDouble() * size.height,
      );
      final c = colores[azar.nextInt(colores.length)];
      final giro = azar.nextDouble() * math.pi;
      final forma = azar.nextInt(3);
      if (_enElCentro(p, size) && azar.nextDouble() < 0.9) continue;
      final pintura = Paint()..color = c.withAlpha(210);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(giro);
      if (forma == 0) {
        canvas.drawCircle(Offset.zero, 3 * k, pintura);
      } else if (forma == 1) {
        canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: 4 * k, height: 10 * k),
            pintura);
      } else {
        canvas.drawPath(
          Path()
            ..moveTo(-6 * k, 0)
            ..quadraticBezierTo(-3 * k, -5 * k, 0, 0)
            ..quadraticBezierTo(3 * k, 5 * k, 6 * k, 0),
          Paint()
            ..color = c.withAlpha(210)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2 * k,
        );
      }
      canvas.restore();
    }
  }
}

/// Manchas de tiza y marco de madera.
class _Pizarra extends _Dibujo {
  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(2);
    for (var i = 0; i < 16; i++) {
      final c = Offset(
        azar.nextDouble() * size.width,
        azar.nextDouble() * size.height,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: c,
          width: (60 + azar.nextDouble() * 120) * k,
          height: (20 + azar.nextDouble() * 40) * k,
        ),
        Paint()
          ..color = Colors.white.withAlpha(8 + azar.nextInt(14))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * k),
      );
    }
    final marco = Rect.fromLTWH(0, 0, size.width, size.height).deflate(7 * k);
    canvas.drawRect(
      marco,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14 * k
        ..color = const Color(0xFF8B5A2B),
    );
    canvas.drawRect(
      marco.deflate(7 * k),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * k
        ..color = const Color(0xFF4A2C17),
    );
    canvas.drawRect(
      marco.inflate(7 * k),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * k
        ..color = const Color(0xFFB98A55),
    );
  }
}

/// Puntitos y fibras del papel madera, con cinta en las esquinas.
class _Kraft extends _Dibujo {
  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(8);
    final cantidad = (900 * size.height / size.width).round();
    for (var i = 0; i < cantidad; i++) {
      final p = Offset(
        azar.nextDouble() * size.width,
        azar.nextDouble() * size.height,
      );
      final oscuro = azar.nextDouble() < 0.7;
      canvas.drawCircle(
        p,
        (0.3 + azar.nextDouble() * 0.9) * k,
        Paint()
          ..color = (oscuro ? const Color(0xFF4A2C17) : Colors.white)
              .withAlpha(oscuro ? 20 + azar.nextInt(40) : 30),
      );
    }
    final fibra = Paint()
      ..strokeWidth = 0.6 * k
      ..color = const Color(0x264A2C17);
    for (var i = 0; i < 60; i++) {
      final p = Offset(
        azar.nextDouble() * size.width,
        azar.nextDouble() * size.height,
      );
      final a = azar.nextDouble() * math.pi;
      final l = (4 + azar.nextDouble() * 10) * k;
      canvas.drawLine(p, p + Offset(math.cos(a) * l, math.sin(a) * l), fibra);
    }
    for (final esquina in [
      Offset(18 * k, 14 * k),
      Offset(size.width - 18 * k, 14 * k),
    ]) {
      canvas.save();
      canvas.translate(esquina.dx, esquina.dy);
      canvas.rotate(esquina.dx < size.width / 2 ? -0.7 : 0.7);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 60 * k, height: 18 * k),
        Paint()..color = const Color(0x8CFFFFFF),
      );
      canvas.restore();
    }
  }
}

/// Vetas de mármol, algunas doradas.
class _Marmol extends _Dibujo {
  _Marmol(this.dorado, this.oscuro);
  final Color dorado;
  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(6);
    final gris = oscuro ? Colors.white : const Color(0xFF8A8A8A);
    for (var i = 0; i < 10; i++) {
      final oro = i % 3 == 0;
      var p = Offset(
        -10 * k,
        azar.nextDouble() * size.height,
      );
      final camino = Path()..moveTo(p.dx, p.dy);
      while (p.dx < size.width + 10 * k) {
        final siguiente = p +
            Offset(
              (25 + azar.nextDouble() * 40) * k,
              (azar.nextDouble() - 0.35) * 50 * k,
            );
        final control = Offset.lerp(p, siguiente, 0.5)! +
            Offset(0, (azar.nextDouble() - 0.5) * 30 * k);
        camino.quadraticBezierTo(
            control.dx, control.dy, siguiente.dx, siguiente.dy);
        p = siguiente;
      }
      canvas.drawPath(
        camino,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (oro ? 1.2 : 0.6 + azar.nextDouble() * 1.8) * k
          ..color = (oro ? dorado : gris).withAlpha(oro ? 150 : 35 + azar.nextInt(40))
          ..maskFilter = oro ? null : MaskFilter.blur(BlurStyle.normal, 0.8 * k),
      );
    }
  }
}

/// Ramitas con hojas en dos esquinas.
class _Hojas extends _Dibujo {
  _Hojas(this.color);
  final Color color;

  void _rama(Canvas canvas, Offset p0, Offset p1, Offset p2, double k) {
    canvas.drawPath(
      Path()
        ..moveTo(p0.dx, p0.dy)
        ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8 * k
        ..color = color.withAlpha(200),
    );
    const n = 8;
    final claro = Color.lerp(color, Colors.white, 0.3)!;
    for (var i = 1; i <= n; i++) {
      final t = i / (n + 1);
      final u = 1 - t;
      final punto = p0 * (u * u) + p1 * (2 * u * t) + p2 * (t * t);
      final tangente = (p1 - p0) * (2 * u) + (p2 - p1) * (2 * t);
      final angulo = math.atan2(tangente.dy, tangente.dx);
      final lado = i.isEven ? 1 : -1;
      final largo = (30 - i * 1.8) * k;
      canvas.save();
      canvas.translate(punto.dx, punto.dy);
      canvas.rotate(angulo + lado * 0.9);
      final hoja = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(largo * 0.5, -largo * 0.35, largo, 0)
        ..quadraticBezierTo(largo * 0.5, largo * 0.35, 0, 0)
        ..close();
      canvas.drawPath(
          hoja, Paint()..color = (i.isEven ? color : claro).withAlpha(210));
      canvas.drawLine(
        Offset.zero,
        Offset(largo * 0.9, 0),
        Paint()
          ..strokeWidth = 0.6 * k
          ..color = Colors.white.withAlpha(90),
      );
      canvas.restore();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final w = size.width;
    final h = size.height;
    _rama(canvas, Offset(-0.02 * w, 0.10 * h), Offset(0.22 * w, -0.01 * h),
        Offset(0.48 * w, 0.05 * h), k);
    _rama(canvas, Offset(1.02 * w, 0.90 * h), Offset(0.78 * w, 1.01 * h),
        Offset(0.52 * w, 0.95 * h), k);
  }
}

/// Nubes blancas esponjosas.
class _Nubes extends _Dibujo {
  static const _nubes = [
    [0.14, 0.10, 1.0],
    [0.86, 0.18, 0.8],
    [0.55, 0.04, 0.6],
    [0.18, 0.90, 1.1],
    [0.84, 0.94, 0.9],
  ];
  static const _bolas = [
    [-30.0, 0.0, 22.0],
    [-10.0, -12.0, 28.0],
    [15.0, -8.0, 24.0],
    [33.0, 3.0, 18.0],
    [0.0, 7.0, 26.0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    for (final n in _nubes) {
      final c = Offset(n[0] * size.width, n[1] * size.height);
      final s = n[2] * k * 1.3;
      canvas.drawCircle(
        c,
        55 * s,
        Paint()
          ..color = Colors.white.withAlpha(70)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 25 * s),
      );
      for (final b in _bolas) {
        canvas.drawCircle(
          c + Offset(b[0] * s, b[1] * s),
          b[2] * s,
          Paint()
            ..color = Colors.white.withAlpha(235)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.5 * s),
        );
      }
    }
  }
}

/// Una cruz grande y suave con resplandor.
class _Cruz extends _Dibujo {
  _Cruz(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final centro = Offset(size.width / 2, size.height * 0.36);
    canvas.drawCircle(
      centro,
      size.width * 0.45,
      Paint()
        ..color = color.withAlpha(60)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 60 * k),
    );
    final rayo = Paint()
      ..color = color.withAlpha(22)
      ..strokeWidth = 2 * k;
    for (var i = 0; i < 36; i++) {
      final a = i * math.pi * 2 / 36;
      canvas.drawLine(
        centro,
        centro + Offset(math.cos(a), math.sin(a)) * size.height,
        rayo,
      );
    }
    final cruz = Paint()..color = color.withAlpha(34);
    final ancho = 26 * k;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centro.dx, size.height * 0.5),
          width: ancho,
          height: size.height * 0.8,
        ),
        Radius.circular(4 * k),
      ),
      cruz,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: centro,
          width: size.width * 0.55,
          height: ancho,
        ),
        Radius.circular(4 * k),
      ),
      cruz,
    );
  }
}

/// Lunares en filas alternadas.
class _Lunares extends _Dibujo {
  _Lunares(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final paso = 30 * k;
    final pintura = Paint()..color = color.withAlpha(50);
    var fila = 0;
    for (var y = paso / 2; y < size.height + paso; y += paso * 0.87) {
      final corrimiento = fila.isOdd ? paso / 2 : 0.0;
      for (var x = corrimiento; x < size.width + paso; x += paso) {
        canvas.drawCircle(Offset(x, y), 6 * k, pintura);
      }
      fila++;
    }
  }
}

/// Rayas verticales.
class _Rayas extends _Dibujo {
  _Rayas(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final ancho = 22 * k;
    final pintura = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += ancho * 2) {
      canvas.drawRect(Rect.fromLTWH(x, 0, ancho, size.height), pintura);
    }
  }
}
