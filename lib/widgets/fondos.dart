import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'disenos.dart';

/// Dibuja el fondo de una plantilla. Se adapta a cualquier tamaño,
/// así sirve tanto para la imagen como para los botones chiquitos.
class FondoTarjeta extends StatelessWidget {
  const FondoTarjeta({super.key, required this.tipo, required this.paleta});

  final TipoFondo tipo;
  final Paleta paleta;

  LinearGradient _degradado({
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) {
    final colores =
        paleta.fondo.length == 1 ? [paleta.fondo[0], paleta.fondo[0]] : paleta.fondo;
    return LinearGradient(begin: begin, end: end, colors: colores);
  }

  @override
  Widget build(BuildContext context) {
    switch (tipo) {
      case TipoFondo.papelito:
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(decoration: BoxDecoration(gradient: _degradado())),
            CustomPaint(painter: _Renglones(paleta.acento)),
          ],
        );
      case TipoFondo.degradado:
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: _degradado(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -1.1),
                  radius: 0.9,
                  colors: [Color(0x80FFFFFF), Color(0x00FFFFFF)],
                ),
              ),
            ),
          ],
        );
      case TipoFondo.acuarela:
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: paleta.fondo.first),
            CustomPaint(painter: _Acuarela(paleta.fondo.skip(1).toList())),
          ],
        );
      case TipoFondo.minimalista:
        return ColoredBox(color: paleta.fondo.first);
      case TipoFondo.noche:
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: _degradado(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            CustomPaint(painter: _Estrellas(paleta.acento)),
          ],
        );
      case TipoFondo.madera:
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(decoration: BoxDecoration(gradient: _degradado())),
            CustomPaint(painter: _Madera(paleta.fondo.last)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 1.0,
                  colors: [Color(0x00000000), Color(0x59000000)],
                ),
              ),
            ),
          ],
        );
    }
  }
}

/// Renglones de cuaderno y un pedacito de cinta arriba.
class _Renglones extends CustomPainter {
  _Renglones(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 360;
    final linea = Paint()
      ..color = color.withAlpha(30)
      ..strokeWidth = 1 * k;
    for (var y = 40 * k; y < size.height; y += 26 * k) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linea);
    }
    // Margen rojo de cuaderno
    canvas.drawLine(
      Offset(22 * k, 0),
      Offset(22 * k, size.height),
      Paint()
        ..color = const Color(0x40C62828)
        ..strokeWidth = 1.2 * k,
    );
    // Cinta
    canvas.save();
    canvas.translate(size.width / 2, 6 * k);
    canvas.rotate(-0.05);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 90 * k, height: 24 * k),
      Paint()..color = const Color(0x8CFFFFFF),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Renglones old) => old.color != color;
}

/// Manchas suaves de color, como pintura con agua.
class _Acuarela extends CustomPainter {
  _Acuarela(this.colores);

  final List<Color> colores;

  // Posición (x, y) y tamaño de cada mancha, en proporción a la tarjeta.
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

  @override
  bool shouldRepaint(_Acuarela old) => old.colores != colores;
}

/// Estrellitas doradas y blancas, siempre en el mismo lugar.
class _Estrellas extends CustomPainter {
  _Estrellas(this.dorado);

  final Color dorado;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 360;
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
        p,
        r,
        Paint()..color = color.withAlpha(90 + azar.nextInt(150)),
      );
    }
    // Algunas estrellas brillantes en forma de cruz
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
    // Resplandor de luna arriba a la derecha
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.08),
      28 * k,
      Paint()
        ..color = dorado.withAlpha(70)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 30 * k),
    );
  }

  @override
  bool shouldRepaint(_Estrellas old) => old.dorado != dorado;
}

/// Tablas de madera con vetas onduladas.
class _Madera extends CustomPainter {
  _Madera(this.oscuro);

  final Color oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 360;
    final azar = math.Random(3);
    final altoTabla = 72 * k;
    final oscura = Color.lerp(oscuro, Colors.black, 0.45)!;

    for (var y0 = 0.0; y0 < size.height; y0 += altoTabla) {
      // Vetas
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
      // Nudo de vez en cuando
      if (azar.nextDouble() < 0.5) {
        final c = Offset(
          azar.nextDouble() * size.width,
          y0 + altoTabla * (0.3 + azar.nextDouble() * 0.4),
        );
        for (var r = 1; r <= 3; r++) {
          canvas.drawOval(
            Rect.fromCenter(center: c, width: 18.0 * r * k, height: 7.0 * r * k),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1 * k
              ..color = oscura.withAlpha(60 - r * 12),
          );
        }
      }
      // Separación entre tablas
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

  @override
  bool shouldRepaint(_Madera old) => old.oscuro != oscuro;
}
