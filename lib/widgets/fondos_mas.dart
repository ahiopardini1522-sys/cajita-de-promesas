part of 'fondos.dart';

// ---------- Ayudas de dibujo ----------

void _nube(Canvas canvas, Offset c, double s, [int alfa = 235]) {
  for (final b in _Nubes._bolas) {
    canvas.drawCircle(
      c + Offset(b[0] * s, b[1] * s),
      b[2] * s,
      Paint()
        ..color = Colors.white.withAlpha(alfa)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.5 * s),
    );
  }
}

Path _hojaPath(double largo) => Path()
  ..moveTo(0, 0)
  ..quadraticBezierTo(largo * 0.5, -largo * 0.35, largo, 0)
  ..quadraticBezierTo(largo * 0.5, largo * 0.35, 0, 0)
  ..close();

void _flor(Canvas canvas, Offset c, double r, Color color, double giro) {
  const petalos = 5;
  final p = Paint()..color = color.withAlpha(230);
  for (var j = 0; j < petalos; j++) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(j * 2 * math.pi / petalos + giro);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, -r * 0.5), width: r * 0.62, height: r),
      p,
    );
    canvas.restore();
  }
  canvas.drawCircle(c, r * 0.25, Paint()..color = const Color(0xFFFFD36E));
}

Offset _bezier(Offset p0, Offset p1, Offset p2, double t) {
  final u = 1 - t;
  return p0 * (u * u) + p1 * (2 * u * t) + p2 * (t * t);
}

Offset _tangente(Offset p0, Offset p1, Offset p2, double t) =>
    (p1 - p0) * (2 * (1 - t)) + (p2 - p1) * (2 * t);

/// Una rama con hojitas a los dos lados siguiendo una curva.
void _ramaConHojas(Canvas canvas, Offset p0, Offset p1, Offset p2, Color color,
    double k,
    {int hojas = 12, double largo = 18, bool tallo = true}) {
  if (tallo) {
    canvas.drawPath(
      Path()
        ..moveTo(p0.dx, p0.dy)
        ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * k
        ..color = color.withAlpha(200),
    );
  }
  final claro = Color.lerp(color, Colors.white, 0.3)!;
  for (var i = 1; i <= hojas; i++) {
    final t = i / (hojas + 1);
    final punto = _bezier(p0, p1, p2, t);
    final tg = _tangente(p0, p1, p2, t);
    final angulo = math.atan2(tg.dy, tg.dx);
    for (final lado in const [-1, 1]) {
      canvas.save();
      canvas.translate(punto.dx, punto.dy);
      canvas.rotate(angulo + lado * 0.7);
      canvas.drawPath(
        _hojaPath(largo * k * (1 - t * 0.3)),
        Paint()..color = (lado > 0 ? color : claro).withAlpha(220),
      );
      canvas.restore();
    }
  }
}

// ---------- Dibujos ----------

/// El arcoíris de la promesa de Génesis 9, con nubes.
class _Arcoiris extends _Dibujo {
  static const _colores = [
    Color(0xFFE53935),
    Color(0xFFFB8C00),
    Color(0xFFFDD835),
    Color(0xFF43A047),
    Color(0xFF1E88E5),
    Color(0xFF3949AB),
    Color(0xFF8E24AA),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final centro = Offset(size.width / 2, size.height + size.width * 0.12);
    final grosor = 11 * k;
    for (var i = 0; i < _colores.length; i++) {
      final r = size.width * 0.78 - i * grosor;
      canvas.drawArc(
        Rect.fromCircle(center: centro, radius: r),
        math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor + 0.5
          ..color = _colores[i].withAlpha(105),
      );
    }
    _nube(canvas, Offset(size.width * 0.1, size.height * 0.97), 1.4 * k);
    _nube(canvas, Offset(size.width * 0.9, size.height * 0.97), 1.4 * k);
    _nube(canvas, Offset(size.width * 0.82, size.height * 0.1), 0.9 * k, 200);
    _nube(canvas, Offset(size.width * 0.16, size.height * 0.07), 0.7 * k, 180);
  }
}

void _paloma(Canvas canvas, Offset c, double s, Color color,
    {bool espejo = false}) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(espejo ? -s : s, s);
  final p = Paint()..color = color;
  final sombra = Paint()..color = Color.lerp(color, Colors.black, 0.12)!;
  canvas.drawPath(
    Path()
      ..moveTo(-2, -6)
      ..cubicTo(-10, -55, 20, -72, 40, -62)
      ..quadraticBezierTo(22, -30, 14, -4)
      ..close(),
    sombra,
  );
  canvas.save();
  canvas.rotate(-0.18);
  canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 64, height: 26), p);
  canvas.restore();
  canvas.drawPath(
    Path()
      ..moveTo(-26, 2)
      ..lineTo(-58, -8)
      ..lineTo(-54, 6)
      ..lineTo(-60, 14)
      ..lineTo(-24, 10)
      ..close(),
    p,
  );
  canvas.drawCircle(const Offset(30, -14), 10, p);
  canvas.drawPath(
    Path()
      ..moveTo(38, -17)
      ..lineTo(48, -13)
      ..lineTo(38, -10)
      ..close(),
    Paint()..color = const Color(0xFFF2A65A),
  );
  canvas.drawCircle(
      const Offset(32, -16), 1.6, Paint()..color = const Color(0xFF333333));
  canvas.drawPath(
    Path()
      ..moveTo(-12, -4)
      ..cubicTo(-30, -50, -6, -78, 18, -74)
      ..quadraticBezierTo(8, -40, 6, -2)
      ..close(),
    p,
  );
  final verde = Paint()..color = const Color(0xFF6B8E23);
  canvas.drawLine(
    const Offset(44, -12),
    const Offset(60, -1),
    Paint()
      ..color = const Color(0xFF6B8E23)
      ..strokeWidth = 1.6,
  );
  for (final h in const [Offset(50, -10), Offset(56, -5), Offset(53, -2)]) {
    canvas.drawOval(Rect.fromCenter(center: h, width: 8, height: 4), verde);
  }
  canvas.restore();
}

/// Una paloma blanca con una ramita de olivo.
class _Palomas extends _Dibujo {
  _Palomas(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final c = Offset(size.width * 0.76, size.height * 0.12 + 14 * k);
    canvas.drawCircle(
      c,
      70 * k,
      Paint()
        ..color = color.withAlpha(70)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 40 * k),
    );
    _paloma(canvas, c, 0.95 * k, Colors.white);
    _paloma(
      canvas,
      Offset(size.width * 0.18, size.height * 0.9),
      0.55 * k,
      Colors.white.withAlpha(190),
      espejo: true,
    );
  }
}

/// Una Biblia abierta, grande y suave, con luz que sale de ella.
class _Biblia extends _Dibujo {
  _Biblia(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final cx = size.width / 2;
    final cy = size.height * 0.55;
    final ancho = size.width * 0.84;
    final alto = ancho * 0.5;
    final origen = Offset(cx, cy - alto * 0.35);
    final rayo = Paint()
      ..color = color.withAlpha(22)
      ..strokeWidth = 3 * k;
    for (var i = 0; i <= 16; i++) {
      final a = math.pi + math.pi * i / 16;
      canvas.drawLine(
        origen,
        origen + Offset(math.cos(a), math.sin(a)) * size.height,
        rayo,
      );
    }
    for (final lado in const [-1.0, 1.0]) {
      final pagina = Path()
        ..moveTo(cx, cy - alto * 0.35)
        ..quadraticBezierTo(cx + lado * ancho * 0.25, cy - alto * 0.55,
            cx + lado * ancho / 2, cy - alto * 0.4)
        ..lineTo(cx + lado * ancho / 2, cy + alto * 0.5)
        ..quadraticBezierTo(cx + lado * ancho * 0.25, cy + alto * 0.35, cx,
            cy + alto * 0.55)
        ..close();
      canvas.drawPath(pagina, Paint()..color = color.withAlpha(30));
      canvas.drawPath(
        pagina,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 * k
          ..color = color.withAlpha(70),
      );
      final linea = Paint()
        ..color = color.withAlpha(35)
        ..strokeWidth = 1.2 * k;
      for (var i = 0; i < 8; i++) {
        final y = cy - alto * 0.22 + i * alto * 0.085;
        canvas.drawLine(
          Offset(cx + lado * ancho * 0.07, y),
          Offset(cx + lado * ancho * 0.44, y),
          linea,
        );
      }
    }
  }
}

/// Velas encendidas en las esquinas de abajo.
class _Velas extends _Dibujo {
  _Velas(this.color);
  final Color color;

  static const _velas = [
    [0.09, 95.0, 26.0],
    [0.21, 62.0, 22.0],
    [0.80, 72.0, 22.0],
    [0.92, 105.0, 28.0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(12);
    for (var i = 0; i < 22; i++) {
      final p = Offset(
          azar.nextDouble() * size.width, azar.nextDouble() * size.height);
      final r = (6 + azar.nextDouble() * 20) * k;
      canvas.drawCircle(
        p,
        r,
        Paint()
          ..color = color.withAlpha(20 + azar.nextInt(35))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.4),
      );
    }
    for (final v in _velas) {
      final x = v[0] * size.width;
      final ancho = v[2] * k;
      final abajo = size.height + 2;
      final arriba = abajo - v[1] * k;
      final llama = Offset(x, arriba - 16 * k);
      canvas.drawCircle(
        llama,
        48 * k,
        Paint()
          ..color = const Color(0xFFFFB74D).withAlpha(80)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 28 * k),
      );
      final cuerpo = RRect.fromRectAndRadius(
        Rect.fromLTRB(x - ancho / 2, arriba, x + ancho / 2, abajo),
        Radius.circular(4 * k),
      );
      canvas.drawRRect(cuerpo, Paint()..color = const Color(0xFFF7EBD3));
      canvas.drawRect(
        Rect.fromLTRB(x + ancho * 0.15, arriba + 3 * k, x + ancho / 2, abajo),
        Paint()..color = const Color(0x14000000),
      );
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(x - ancho * 0.2, arriba + 6 * k),
            width: 5 * k,
            height: 12 * k),
        Paint()..color = const Color(0xFFFFF8EC),
      );
      canvas.drawLine(
        Offset(x, arriba),
        Offset(x, arriba - 6 * k),
        Paint()
          ..color = const Color(0xFF3B2A20)
          ..strokeWidth = 1.5 * k,
      );
      Path gota(double alto, double ancho) => Path()
        ..moveTo(x, llama.dy - alto)
        ..quadraticBezierTo(x + ancho, llama.dy, x, llama.dy + alto * 0.55)
        ..quadraticBezierTo(x - ancho, llama.dy, x, llama.dy - alto)
        ..close();
      canvas.drawPath(gota(14 * k, 9 * k), Paint()..color = const Color(0xFFFFA000));
      canvas.drawPath(gota(8 * k, 5 * k), Paint()..color = const Color(0xFFFFF3C4));
    }
  }
}

void _espiga(Canvas canvas, Offset base, double angulo, double largo,
    Color color, double k) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  canvas.drawLine(
    Offset.zero,
    Offset(0, -largo),
    Paint()
      ..color = color.withAlpha(200)
      ..strokeWidth = 1.6 * k,
  );
  final grano = Paint()..color = color.withAlpha(230);
  final barba = Paint()
    ..color = color.withAlpha(120)
    ..strokeWidth = 0.7 * k;
  const granos = 8;
  final tramo = largo * 0.38;
  for (var i = 0; i < granos; i++) {
    final y = -largo + 6 * k + i * tramo / granos;
    for (final lado in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(lado * 4 * k, y);
      canvas.rotate(lado * 0.45);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 6 * k, height: 12 * k),
        grano,
      );
      canvas.drawLine(Offset(0, -6 * k), Offset(0, -18 * k), barba);
      canvas.restore();
    }
  }
  canvas.drawOval(
    Rect.fromCenter(
        center: Offset(0, -largo + 1 * k), width: 5 * k, height: 11 * k),
    grano,
  );
  canvas.restore();
}

/// Espigas de trigo en las esquinas de abajo.
class _Trigo extends _Dibujo {
  _Trigo(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final largo = math.min(size.height * 0.42, 190 * k);
    for (final (x, lado) in [(0.06, 1.0), (0.94, -1.0)]) {
      final base = Offset(size.width * x, size.height + 6 * k);
      var i = 0;
      for (final a in const [0.05, 0.2, 0.36, 0.52]) {
        _espiga(canvas, base, lado * a, largo * (1 - i * 0.12), color, k);
        i++;
      }
    }
  }
}

/// Un sol grande arriba con rayos.
class _Sol extends _Dibujo {
  _Sol(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final c = Offset(size.width / 2, -size.width * 0.03);
    final r = size.width * 0.2;
    canvas.drawCircle(
      c,
      r * 1.7,
      Paint()
        ..color = color.withAlpha(70)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 40 * k),
    );
    const rayos = 18;
    for (var i = 0; i < rayos; i++) {
      final a = math.pi * 2 * i / rayos;
      final largo = (i.isEven ? 0.45 : 0.3) * size.width;
      final p1 = c + Offset(math.cos(a - 0.06), math.sin(a - 0.06)) * r * 1.15;
      final p2 = c + Offset(math.cos(a + 0.06), math.sin(a + 0.06)) * r * 1.15;
      final punta = c + Offset(math.cos(a), math.sin(a)) * (r * 1.15 + largo);
      canvas.drawPath(
        Path()
          ..moveTo(p1.dx, p1.dy)
          ..lineTo(punta.dx, punta.dy)
          ..lineTo(p2.dx, p2.dy)
          ..close(),
        Paint()..color = color.withAlpha(55),
      );
    }
    canvas.drawCircle(c, r, Paint()..color = color.withAlpha(150));
    canvas.drawCircle(c, r * 0.8, Paint()..color = Colors.white.withAlpha(60));
  }
}

/// Dunas del desierto al atardecer.
class _Dunas extends _Dibujo {
  _Dunas(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.66),
      40 * k,
      Paint()
        ..color = Colors.white.withAlpha(110)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 25 * k),
    );
    canvas.drawCircle(Offset(w * 0.74, h * 0.66), 24 * k,
        Paint()..color = const Color(0xFFFFF3C4).withAlpha(230));
    const formas = [
      [0.74, 0.3, -40.0, 0.6, 30.0, -20.0],
      [0.82, 0.25, 30.0, 0.7, -35.0, 10.0],
      [0.90, 0.4, -25.0, 0.75, 20.0, -10.0],
    ];
    for (var i = 0; i < formas.length; i++) {
      final f = formas[i];
      final y0 = h * f[0];
      canvas.drawPath(
        Path()
          ..moveTo(0, y0)
          ..cubicTo(w * f[1], y0 + f[2] * k, w * f[3], y0 + f[4] * k, w,
              y0 + f[5] * k)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()
          ..color = Color.lerp(color, Colors.white, 0.5 - i * 0.22)!
              .withAlpha(240),
      );
    }
  }
}

/// Lluvia suave.
class _Lluvia extends _Dibujo {
  _Lluvia(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(13);
    final cantidad = (170 * size.height / size.width).round();
    for (var i = 0; i < cantidad; i++) {
      final p = Offset(
          azar.nextDouble() * size.width, azar.nextDouble() * size.height);
      final l = (8 + azar.nextDouble() * 10) * k;
      canvas.drawLine(
        p,
        p + Offset(-l * 0.25, l),
        Paint()
          ..color = color.withAlpha(50 + azar.nextInt(90))
          ..strokeWidth = 1.2 * k
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var i = 0; i < 9; i++) {
      final c = Offset(azar.nextDouble() * size.width,
          size.height * (0.9 + azar.nextDouble() * 0.08));
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 18 * k, height: 5 * k),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1 * k
          ..color = color.withAlpha(70),
      );
    }
  }
}

void _copo(Canvas canvas, Offset c, double r, Paint p) {
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    final d = Offset(math.cos(a), math.sin(a));
    canvas.drawLine(c, c + d * r, p);
    for (final f in const [0.5, 0.75]) {
      final base = c + d * r * f;
      for (final s in const [-0.6, 0.6]) {
        final dd = Offset(math.cos(a + s), math.sin(a + s));
        canvas.drawLine(base, base + dd * r * 0.28, p);
      }
    }
  }
}

/// Copos de nieve.
class _Nieve extends _Dibujo {
  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(17);
    final puntos = (130 * size.height / size.width).round();
    for (var i = 0; i < puntos; i++) {
      canvas.drawCircle(
        Offset(azar.nextDouble() * size.width, azar.nextDouble() * size.height),
        (0.8 + azar.nextDouble() * 1.6) * k,
        Paint()..color = Colors.white.withAlpha(90 + azar.nextInt(120)),
      );
    }
    final copos = (22 * size.height / size.width).round();
    for (var i = 0; i < copos; i++) {
      final p = Offset(
          azar.nextDouble() * size.width, azar.nextDouble() * size.height);
      if (_enElCentro(p, size) && azar.nextDouble() < 0.8) continue;
      _copo(
        canvas,
        p,
        (5 + azar.nextDouble() * 9) * k,
        Paint()
          ..color = Colors.white.withAlpha(140 + azar.nextInt(100))
          ..strokeWidth = 1.2 * k
          ..strokeCap = StrokeCap.round,
      );
    }
    final nieve = Paint()..color = Colors.white.withAlpha(235);
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.88)
        ..quadraticBezierTo(w * 0.2, h * 0.86, w * 0.34, h)
        ..lineTo(0, h)
        ..close(),
      nieve,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, h * 0.86)
        ..quadraticBezierTo(w * 0.8, h * 0.85, w * 0.64, h)
        ..lineTo(w, h)
        ..close(),
      nieve,
    );
  }
}

/// Mariposas de colores.
class _Mariposas extends _Dibujo {
  _Mariposas(this.color);
  final Color color;

  void _mariposa(Canvas canvas, Offset p, double s, Color c, double giro) {
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(giro);
    final ala = Paint()..color = c.withAlpha(210);
    final ala2 = Paint()..color = Color.lerp(c, Colors.white, 0.35)!.withAlpha(210);
    for (final lado in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(lado * 6 * s, -4 * s);
      canvas.rotate(lado * 0.5);
      canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 11 * s, height: 13 * s),
          ala);
      canvas.restore();
      canvas.save();
      canvas.translate(lado * 5 * s, 5 * s);
      canvas.rotate(-lado * 0.4);
      canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 8 * s, height: 9 * s),
          ala2);
      canvas.restore();
    }
    final oscuro = Paint()
      ..color = const Color(0xFF3B2A20)
      ..strokeWidth = 0.8 * s
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 2.2 * s, height: 16 * s),
        Radius.circular(1.1 * s),
      ),
      Paint()..color = const Color(0xFF3B2A20),
    );
    canvas.drawLine(Offset(0, -8 * s), Offset(-3 * s, -13 * s), oscuro);
    canvas.drawLine(Offset(0, -8 * s), Offset(3 * s, -13 * s), oscuro);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(23);
    final colores = [
      color,
      Color.lerp(color, Colors.white, 0.4)!,
      const Color(0xFFFFB74D),
      const Color(0xFF64B5F6),
      const Color(0xFFBA68C8),
      const Color(0xFFF06292),
    ];
    var puestas = 0;
    var intentos = 0;
    final total = (11 * size.height / size.width).round();
    while (puestas < total && intentos < 200) {
      intentos++;
      final p = Offset(
          azar.nextDouble() * size.width, azar.nextDouble() * size.height);
      final s = (0.8 + azar.nextDouble() * 1.4) * k;
      final c = colores[azar.nextInt(colores.length)];
      final giro = (azar.nextDouble() - 0.5) * 1.2;
      if (_enElCentro(p, size)) continue;
      _mariposa(canvas, p, s, c, giro);
      puestas++;
    }
  }
}

/// Globos con hilos.
class _Globos extends _Dibujo {
  static const _lugares = [
    [0.12, 0.17, 1.0],
    [0.27, 0.07, 0.8],
    [0.88, 0.14, 1.1],
    [0.74, 0.06, 0.7],
    [0.92, 0.74, 0.9],
    [0.08, 0.78, 0.85],
  ];
  static const _colores = [
    Color(0xFFEF5350),
    Color(0xFFFFCA28),
    Color(0xFF42A5F5),
    Color(0xFF66BB6A),
    Color(0xFFAB47BC),
    Color(0xFFFF7043),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    for (var i = 0; i < _lugares.length; i++) {
      final l = _lugares[i];
      final c = Offset(l[0] * size.width, l[1] * size.height);
      final s = l[2] * k;
      final color = _colores[i % _colores.length];
      final abajo = c + Offset(0, 20 * s);
      final hilo = Path()..moveTo(abajo.dx, abajo.dy);
      for (var j = 1; j <= 6; j++) {
        hilo.lineTo(abajo.dx + (j.isEven ? 3 : -3) * s, abajo.dy + j * 9 * s);
      }
      canvas.drawPath(
        hilo,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9 * k
          ..color = const Color(0x8C3B2A20),
      );
      canvas.drawPath(
        Path()
          ..moveTo(abajo.dx, abajo.dy - 1 * s)
          ..lineTo(abajo.dx - 3 * s, abajo.dy + 4 * s)
          ..lineTo(abajo.dx + 3 * s, abajo.dy + 4 * s)
          ..close(),
        Paint()..color = color,
      );
      canvas.drawOval(
          Rect.fromCenter(center: c, width: 32 * s, height: 40 * s),
          Paint()..color = color.withAlpha(230));
      canvas.drawOval(
        Rect.fromCenter(
            center: c + Offset(-7 * s, -9 * s), width: 7 * s, height: 11 * s),
        Paint()..color = Colors.white.withAlpha(110),
      );
    }
  }
}

/// Nebulosas de colores y estrellas.
class _Galaxia extends _Dibujo {
  _Galaxia(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(19);
    final colores = [
      color,
      const Color(0xFF7E57C2),
      const Color(0xFF26C6DA),
      const Color(0xFFEC407A),
    ];
    for (var i = 0; i < 7; i++) {
      final p = Offset(
          azar.nextDouble() * size.width, azar.nextDouble() * size.height);
      final r = (50 + azar.nextDouble() * 80) * k;
      canvas.drawCircle(
        p,
        r,
        Paint()
          ..color = colores[i % colores.length].withAlpha(60)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.6),
      );
    }
    final cantidad = (170 * size.height / size.width).round();
    for (var i = 0; i < cantidad; i++) {
      canvas.drawCircle(
        Offset(azar.nextDouble() * size.width, azar.nextDouble() * size.height),
        (0.3 + azar.nextDouble() * 1.2) * k,
        Paint()..color = Colors.white.withAlpha(80 + azar.nextInt(170)),
      );
    }
    for (var i = 0; i < 5; i++) {
      final p = Offset(
          azar.nextDouble() * size.width, azar.nextDouble() * size.height);
      canvas.drawCircle(
        p,
        6 * k,
        Paint()
          ..color = Colors.white.withAlpha(120)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 * k),
      );
      canvas.drawCircle(p, 1.6 * k, Paint()..color = Colors.white);
    }
  }
}

/// Tela cuadrillé (como un mantel de campo).
class _Cuadrille extends _Dibujo {
  _Cuadrille(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final paso = 36 * k;
    final banda = 18 * k;
    final p = Paint()..color = color.withAlpha(42);
    for (var x = 0.0; x < size.width; x += paso) {
      canvas.drawRect(Rect.fromLTWH(x, 0, banda, size.height), p);
    }
    for (var y = 0.0; y < size.height; y += paso) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, banda), p);
    }
  }
}

/// Líneas onduladas en todo el fondo.
class _Ondas extends _Dibujo {
  _Ondas(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * k
      ..color = color.withAlpha(50);
    var fila = 0;
    for (var y = 8 * k; y < size.height + 10 * k; y += 16 * k) {
      final camino = Path()..moveTo(0, y);
      for (var x = 0.0; x <= size.width + 4; x += 4 * k) {
        camino.lineTo(x, y + math.sin(x / (24 * k) + fila * 0.5) * 5 * k);
      }
      canvas.drawPath(camino, p);
      fila++;
    }
  }
}

/// Guirnaldas de lucecitas arriba y abajo.
class _Guirnalda extends _Dibujo {
  static const _colores = [
    Color(0xFFFFD54F),
    Color(0xFFFF8A65),
    Color(0xFF81C784),
    Color(0xFF64B5F6),
    Color(0xFFF06292),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final w = size.width;
    final h = size.height;
    final cuerdas = [
      [Offset(-10, h * 0.03), Offset(w / 2, h * 0.2), Offset(w + 10, h * 0.03)],
      [Offset(-10, h * 0.97), Offset(w / 2, h * 0.82), Offset(w + 10, h * 0.97)],
    ];
    for (final c in cuerdas) {
      canvas.drawPath(
        Path()
          ..moveTo(c[0].dx, c[0].dy)
          ..quadraticBezierTo(c[1].dx, c[1].dy, c[2].dx, c[2].dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4 * k
          ..color = const Color(0x99222222),
      );
      const focos = 11;
      for (var i = 1; i < focos; i++) {
        final p = _bezier(c[0], c[1], c[2], i / focos);
        final color = _colores[i % _colores.length];
        final bajo = p + Offset(0, 7 * k);
        canvas.drawCircle(
          bajo,
          14 * k,
          Paint()
            ..color = color.withAlpha(90)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 9 * k),
        );
        canvas.drawRect(
          Rect.fromCenter(center: p + Offset(0, 1 * k), width: 4 * k, height: 4 * k),
          Paint()..color = const Color(0xFF444444),
        );
        canvas.drawOval(
          Rect.fromCenter(center: bajo, width: 7 * k, height: 10 * k),
          Paint()..color = color,
        );
      }
    }
  }
}

/// Carta antigua de correo aéreo con estampilla.
class _Carta extends _Dibujo {
  _Carta(this.color, this.papel);
  final Color color;
  final Color papel;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final afuera = Rect.fromLTWH(0, 0, size.width, size.height);
    final adentro = afuera.deflate(12 * k);
    canvas.save();
    canvas.clipPath(Path.combine(
      PathOperation.difference,
      Path()..addRect(afuera),
      Path()..addRect(adentro),
    ));
    var i = 0;
    for (var x = 0.0; x < size.width + size.height; x += 18 * k) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x - size.height, size.height),
        Paint()
          ..strokeWidth = 7 * k
          ..color = i.isEven ? const Color(0xFFC62828) : const Color(0xFF1565C0),
      );
      i++;
    }
    canvas.restore();

    // Estampilla
    final sello = Rect.fromLTWH(size.width - 72 * k, 22 * k, 46 * k, 56 * k);
    canvas.drawRect(sello, Paint()..color = Colors.white);
    final hueco = Paint()..color = papel;
    for (var x = sello.left; x <= sello.right; x += 5 * k) {
      canvas.drawCircle(Offset(x, sello.top), 1.6 * k, hueco);
      canvas.drawCircle(Offset(x, sello.bottom), 1.6 * k, hueco);
    }
    for (var y = sello.top; y <= sello.bottom; y += 5 * k) {
      canvas.drawCircle(Offset(sello.left, y), 1.6 * k, hueco);
      canvas.drawCircle(Offset(sello.right, y), 1.6 * k, hueco);
    }
    final dentro = sello.deflate(5 * k);
    canvas.drawRect(dentro, Paint()..color = color.withAlpha(190));
    canvas.save();
    canvas.translate(dentro.center.dx, dentro.center.dy);
    canvas.drawPath(_corazon(18 * k), Paint()..color = Colors.white);
    canvas.restore();
    // Matasellos
    final tinta = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * k
      ..color = const Color(0x593B2A20);
    final centro = Offset(sello.left - 6 * k, sello.center.dy + 4 * k);
    canvas.drawCircle(centro, 20 * k, tinta);
    canvas.drawCircle(centro, 15 * k, tinta);
    for (var j = 0; j < 3; j++) {
      final y = centro.dy - 8 * k + j * 8 * k;
      final onda = Path()..moveTo(centro.dx - 70 * k, y);
      for (var x = -70.0; x <= -24; x += 2) {
        onda.lineTo(centro.dx + x * k, y + math.sin(x / 4) * 2.5 * k);
      }
      canvas.drawPath(onda, tinta);
    }
  }
}

/// Pergamino con bordes gastados y rollos arriba y abajo.
class _Pergamino extends _Dibujo {
  _Pergamino(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(29);
    final todo = Offset.zero & size;
    for (var i = 0; i < 30; i++) {
      canvas.drawCircle(
        Offset(azar.nextDouble() * size.width, azar.nextDouble() * size.height),
        (4 + azar.nextDouble() * 18) * k,
        Paint()
          ..color = const Color(0xFF8B5A2B).withAlpha(8 + azar.nextInt(14))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 * k),
      );
    }
    canvas.drawRect(
      todo,
      Paint()
        ..shader = const RadialGradient(
          radius: 0.85,
          colors: [Color(0x00000000), Color(0x00000000), Color(0x806B3F1D)],
          stops: [0, 0.65, 1],
        ).createShader(todo),
    );
    final alto = 18 * k;
    for (final y in [0.0, size.height - alto]) {
      final rollo = Rect.fromLTWH(0, y, size.width, alto);
      canvas.drawRect(
        rollo,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(color, Colors.black, 0.35)!,
              Color.lerp(color, Colors.white, 0.35)!,
              Color.lerp(color, Colors.black, 0.45)!,
            ],
          ).createShader(rollo),
      );
    }
  }
}

/// Foto instantánea: un marco blanco con cinta.
class _Polaroid extends _Dibujo {
  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final tarjeta = RRect.fromRectAndRadius(
      Rect.fromLTRB(14 * k, 14 * k, size.width - 14 * k, size.height - 14 * k),
      Radius.circular(3 * k),
    );
    canvas.drawRRect(
      tarjeta.shift(Offset(0, 3 * k)),
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * k),
    );
    canvas.drawRRect(tarjeta, Paint()..color = const Color(0xFFFFFEFA));
    canvas.save();
    canvas.translate(size.width / 2, 14 * k);
    canvas.rotate(-0.04);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 84 * k, height: 22 * k),
      Paint()..color = const Color(0xB3F5E6C8),
    );
    canvas.restore();
  }
}

/// Corona de hojas y flores alrededor del texto.
class _Corona extends _Dibujo {
  _Corona(this.color, this.flor);
  final Color color;
  final Color flor;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final c = size.center(Offset.zero);
    final rx = size.width * 0.44;
    final ry = size.height * 0.44;
    const hojas = 46;
    final claro = Color.lerp(color, Colors.white, 0.3)!;
    for (var i = 0; i < hojas; i++) {
      final a = 2 * math.pi * i / hojas;
      final p = c + Offset(math.cos(a) * rx, math.sin(a) * ry);
      for (final lado in const [-1.0, 1.0]) {
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(a + math.pi / 2 + lado * 0.6);
        canvas.drawPath(
          _hojaPath(16 * k),
          Paint()..color = (lado > 0 ? color : claro).withAlpha(200),
        );
        canvas.restore();
      }
    }
    for (var i = 0; i < 8; i++) {
      final a = 2 * math.pi * i / 8 + 0.2;
      final p = c + Offset(math.cos(a) * rx, math.sin(a) * ry);
      _flor(canvas, p, 13 * k,
          i.isEven ? flor : Color.lerp(flor, Colors.white, 0.45)!, a);
    }
  }
}

/// Ramas de laurel a los costados, como una medalla.
class _Laurel extends _Dibujo {
  _Laurel(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final w = size.width;
    final h = size.height;
    for (final lado in const [-1.0, 1.0]) {
      final p0 = Offset(w / 2 + lado * 14 * k, h * 0.95);
      final p1 = Offset(w / 2 + lado * w * 0.5, h * 0.95);
      final p2 = Offset(w / 2 + lado * w * 0.42, h * 0.3);
      _ramaConHojas(canvas, p0, p1, p2, color, k, hojas: 14, largo: 17);
    }
  }
}

/// Formas de colores divertidas en los bordes.
class _Abstracto extends _Dibujo {
  _Abstracto(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(31);
    final colores = [
      color,
      const Color(0xFFFFC93C),
      const Color(0xFF5BC0EB),
      const Color(0xFFFF6B9A),
      const Color(0xFF9BC53D),
      const Color(0xFF2B2B2B),
    ];
    var puestas = 0;
    var intentos = 0;
    final total = (24 * size.height / size.width).round();
    while (puestas < total && intentos < 300) {
      intentos++;
      final p = Offset(
          azar.nextDouble() * size.width, azar.nextDouble() * size.height);
      final c = colores[azar.nextInt(colores.length)];
      final forma = azar.nextInt(6);
      final t = (8 + azar.nextDouble() * 14) * k;
      final giro = azar.nextDouble() * math.pi;
      if (_enElCentro(p, size)) continue;
      puestas++;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(giro);
      final relleno = Paint()..color = c.withAlpha(220);
      final linea = Paint()
        ..color = c.withAlpha(220)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * k
        ..strokeCap = StrokeCap.round;
      switch (forma) {
        case 0:
          canvas.drawCircle(Offset.zero, t * 0.6, relleno);
        case 1:
          canvas.drawCircle(Offset.zero, t * 0.6, linea);
        case 2:
          canvas.drawPath(
            Path()
              ..moveTo(0, -t * 0.7)
              ..lineTo(t * 0.6, t * 0.5)
              ..lineTo(-t * 0.6, t * 0.5)
              ..close(),
            relleno,
          );
        case 3:
          final zig = Path()..moveTo(-t, 0);
          for (var j = 1; j <= 4; j++) {
            zig.lineTo(-t + j * t / 2, j.isOdd ? -t * 0.3 : t * 0.3);
          }
          canvas.drawPath(zig, linea);
        case 4:
          canvas.drawArc(
            Rect.fromCircle(center: Offset.zero, radius: t * 0.7),
            0,
            math.pi,
            true,
            relleno,
          );
        default:
          for (var a = 0; a < 3; a++) {
            for (var b = 0; b < 3; b++) {
              canvas.drawCircle(
                Offset((a - 1) * t * 0.5, (b - 1) * t * 0.5),
                1.8 * k,
                relleno,
              );
            }
          }
      }
      canvas.restore();
    }
  }
}

/// Pared de ladrillos.
class _Ladrillos extends _Dibujo {
  _Ladrillos(this.ladrillo);
  final Color ladrillo;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final azar = math.Random(37);
    final alto = 22 * k;
    final ancho = 52 * k;
    final junta = 3 * k;
    var fila = 0;
    for (var y = 0.0; y < size.height; y += alto) {
      final corrimiento = fila.isOdd ? -ancho / 2 : 0.0;
      for (var x = corrimiento; x < size.width; x += ancho) {
        final variacion = azar.nextDouble() * 0.16 - 0.08;
        final c = variacion > 0
            ? Color.lerp(ladrillo, Colors.white, variacion)!
            : Color.lerp(ladrillo, Colors.black, -variacion)!;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + junta / 2, y + junta / 2, ancho - junta,
                alto - junta),
            Radius.circular(2 * k),
          ),
          Paint()..color = c,
        );
      }
      fila++;
    }
  }
}

/// Tulipanes a los costados, abajo.
class _Tulipanes extends _Dibujo {
  _Tulipanes(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final colores = [
      color,
      Color.lerp(color, Colors.white, 0.4)!,
      const Color(0xFFFFB300),
      const Color(0xFFE91E63),
    ];
    const lugares = [
      [0.05, 70.0],
      [0.13, 100.0],
      [0.21, 60.0],
      [0.79, 80.0],
      [0.87, 110.0],
      [0.95, 66.0],
    ];
    final verde = const Color(0xFF4C8C4A);
    for (var i = 0; i < lugares.length; i++) {
      final x = lugares[i][0] * size.width;
      final alto = lugares[i][1] * k;
      final base = size.height + 4;
      final flor = Offset(x, base - alto);
      canvas.drawLine(
        Offset(x, base),
        flor,
        Paint()
          ..color = verde
          ..strokeWidth = 2.5 * k,
      );
      canvas.save();
      canvas.translate(x, base - alto * 0.3);
      canvas.rotate(i.isEven ? -1.1 : -2.0);
      canvas.drawPath(_hojaPath(alto * 0.45), Paint()..color = verde.withAlpha(220));
      canvas.restore();
      final s = k;
      canvas.drawPath(
        Path()
          ..moveTo(flor.dx - 10 * s, flor.dy)
          ..quadraticBezierTo(flor.dx - 12 * s, flor.dy - 18 * s,
              flor.dx - 6 * s, flor.dy - 24 * s)
          ..lineTo(flor.dx - 3 * s, flor.dy - 15 * s)
          ..lineTo(flor.dx, flor.dy - 26 * s)
          ..lineTo(flor.dx + 3 * s, flor.dy - 15 * s)
          ..lineTo(flor.dx + 6 * s, flor.dy - 24 * s)
          ..quadraticBezierTo(
              flor.dx + 12 * s, flor.dy - 18 * s, flor.dx + 10 * s, flor.dy)
          ..quadraticBezierTo(flor.dx, flor.dy + 8 * s, flor.dx - 10 * s, flor.dy)
          ..close(),
        Paint()..color = colores[i % colores.length],
      );
    }
  }
}

/// Un faro que ilumina el mar.
class _Faro extends _Dibujo {
  _Faro(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _k(size);
    final w = size.width;
    final h = size.height;
    final x = w * 0.86;
    final base = h * 0.88;
    final alto = math.min(h * 0.34, 150 * k);
    final luz = Offset(x, base - alto - 10 * k);

    canvas.drawPath(
      Path()
        ..moveTo(luz.dx, luz.dy)
        ..lineTo(-w * 0.1, luz.dy - 70 * k)
        ..lineTo(-w * 0.1, luz.dy + 50 * k)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            const Color(0xFFFFF3C4).withAlpha(120),
            const Color(0xFFFFF3C4).withAlpha(0),
          ],
        ).createShader(Rect.fromLTRB(-w * 0.1, luz.dy - 70 * k, luz.dx, luz.dy + 50 * k)),
    );
    // Mar
    final mar = Path()..moveTo(0, base);
    for (var xx = 0.0; xx <= w + 4; xx += 4 * k) {
      mar.lineTo(xx, base + math.sin(xx / (20 * k)) * 2.5 * k);
    }
    mar
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(mar, Paint()..color = Color.lerp(color, Colors.black, 0.3)!);
    // Rocas
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, base + 4 * k), width: 70 * k, height: 22 * k),
      Paint()..color = const Color(0xFF3E3A36),
    );
    // Torre
    final abajoAncho = 26 * k;
    final arribaAncho = 16 * k;
    final torre = Path()
      ..moveTo(x - abajoAncho / 2, base)
      ..lineTo(x - arribaAncho / 2, base - alto)
      ..lineTo(x + arribaAncho / 2, base - alto)
      ..lineTo(x + abajoAncho / 2, base)
      ..close();
    canvas.drawPath(torre, Paint()..color = const Color(0xFFF5F5F5));
    canvas.save();
    canvas.clipPath(torre);
    for (var i = 0; i < 4; i++) {
      final y = base - alto * (0.12 + i * 0.25);
      canvas.drawRect(
        Rect.fromLTRB(x - abajoAncho, y - alto * 0.1, x + abajoAncho, y),
        Paint()..color = const Color(0xFFC62828),
      );
    }
    canvas.restore();
    // Cuarto de la luz
    canvas.drawCircle(
      luz,
      22 * k,
      Paint()
        ..color = const Color(0xFFFFE082).withAlpha(160)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * k),
    );
    canvas.drawRect(
      Rect.fromCenter(center: luz, width: 14 * k, height: 14 * k),
      Paint()..color = const Color(0xFFFFE082),
    );
    canvas.drawPath(
      Path()
        ..moveTo(luz.dx - 12 * k, luz.dy - 7 * k)
        ..lineTo(luz.dx, luz.dy - 18 * k)
        ..lineTo(luz.dx + 12 * k, luz.dy - 7 * k)
        ..close(),
      Paint()..color = const Color(0xFF3E3A36),
    );
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset(luz.dx, luz.dy + 8 * k), width: 22 * k, height: 3 * k),
      Paint()..color = const Color(0xFF3E3A36),
    );
  }
}
