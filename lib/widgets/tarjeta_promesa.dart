import 'dart:io';

import 'package:flutter/material.dart';

import '../datos/promesas.dart';
import 'disenos.dart';
import 'fondos.dart';

/// La tarjeta que se convierte en imagen.
///
/// Siempre mide [ancho] puntos de ancho; el alto depende del formato.
/// Al guardarla se agranda a 1080 px de ancho.
class TarjetaPromesa extends StatelessWidget {
  const TarjetaPromesa({
    super.key,
    required this.promesa,
    required this.plantilla,
    required this.paleta,
    required this.fuente,
    required this.formato,
    required this.conSignificado,
    required this.ajustes,
    this.foto,
  });

  static const double ancho = 360;

  final Promesa promesa;
  final Plantilla plantilla;
  final Paleta paleta;
  final Fuente fuente;
  final Formato formato;
  final bool conSignificado;
  final Ajustes ajustes;
  final File? foto;

  @override
  Widget build(BuildContext context) {
    final p = formato.proporcion;
    final alto = ancho / p;
    final minimal = plantilla.tipo == TipoFondo.minimalista;

    // Tamaños de letra según el formato y el largo del versículo.
    double verso;
    double cuerpo;
    if (p > 1.2) {
      verso = 16;
      cuerpo = 10.5;
    } else if (p >= 1) {
      verso = 20;
      cuerpo = 12.5;
    } else if (p < 0.7) {
      verso = 25;
      cuerpo = 15;
    } else {
      verso = 22;
      cuerpo = 13.5;
    }
    if (!conSignificado) verso += 4;
    if (promesa.texto.length > 180) verso *= 0.88;
    verso *= fuente.escala * ajustes.tamano;
    cuerpo *= 1 + (ajustes.tamano - 1) * 0.7;

    final margenX = p >= 1 ? 26.0 : 30.0;
    const conBorde = {
      TipoFondo.pizarra,
      TipoFondo.pergamino,
      TipoFondo.carta,
      TipoFondo.polaroid,
    };
    final margenArriba = conBorde.contains(plantilla.tipo) ? 34.0 : 26.0;
    final anchoTexto = ancho - margenX * 2;
    final alinear = ajustes.izquierda ? TextAlign.left : TextAlign.center;
    final sombras = ajustes.sombra
        ? [
            Shadow(
              color: (paleta.texto.computeLuminance() > 0.5
                      ? Colors.black
                      : Colors.white)
                  .withAlpha(150),
              blurRadius: 6,
              offset: const Offset(0, 1.5),
            ),
          ]
        : null;

    return SizedBox(
      width: ancho,
      height: alto,
      child: Stack(
        children: [
          Positioned.fill(
            child: FondoTarjeta(
              tipo: plantilla.tipo,
              paleta: paleta,
              foto: foto,
            ),
          ),
          if (ajustes.marco)
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(
                    plantilla.tipo == TipoFondo.pizarra ? 26 : 12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: paleta.acento.withAlpha(110),
                      width: 1.2,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          Padding(
            padding:
                EdgeInsets.fromLTRB(margenX, margenArriba, margenX, margenArriba - 8),
            child: Column(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: anchoTexto,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: ajustes.izquierda
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          if (_tieneAdorno(minimal)) ...[
                            _adorno(minimal),
                            SizedBox(height: verso * 0.6),
                          ],
                          Text(
                            '“${promesa.texto}”',
                            textAlign: alinear,
                            style: fuente.verso(
                              TextStyle(
                                fontSize: verso,
                                height: 1.38,
                                color: paleta.texto,
                                shadows: sombras,
                              ),
                            ),
                          ),
                          SizedBox(height: verso * 0.6),
                          Text(
                            minimal ? '— ${promesa.cita}' : promesa.cita,
                            textAlign: alinear,
                            style: fuente.cuerpo(
                              TextStyle(
                                fontSize: cuerpo + 3,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: paleta.acento,
                                shadows: sombras,
                              ),
                            ),
                          ),
                          if (conSignificado) ...[
                            SizedBox(height: verso * 0.9),
                            _Significado(
                              texto: promesa.explicacion,
                              paleta: paleta,
                              fuente: fuente,
                              tamano: cuerpo,
                              minimal: minimal,
                              alinear: alinear,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                if (ajustes.marca) ...[
                  const SizedBox(height: 10),
                  Text(
                    'CAJITA DE PROMESAS',
                    style: TextStyle(
                      fontSize: 8.5,
                      letterSpacing: 2.5,
                      color: paleta.texto.withAlpha(140),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _tieneAdorno(bool minimal) => ajustes.adorno != '';

  Widget _adorno(bool minimal) {
    final elegido = ajustes.adorno;
    if (elegido == null && minimal) {
      return Container(width: 36, height: 2.5, color: paleta.acento);
    }
    final simbolo = elegido ??
        switch (plantilla.tipo) {
          TipoFondo.noche || TipoFondo.bokeh => '✧',
          TipoFondo.papelito || TipoFondo.corazones => '♥',
          TipoFondo.madera ||
          TipoFondo.cruz ||
          TipoFondo.rayos ||
          TipoFondo.biblia ||
          TipoFondo.paloma ||
          TipoFondo.laurel ||
          TipoFondo.pergamino =>
            '✝',
          TipoFondo.tulipanes || TipoFondo.corona || TipoFondo.mariposas =>
            '✿',
          TipoFondo.nieve => '❄',
          TipoFondo.arcoiris => '☁',
          TipoFondo.sol || TipoFondo.trigo || TipoFondo.dunas => '☀',
          TipoFondo.flores || TipoFondo.lunares => '❀',
          TipoFondo.hojas => '🌿',
          TipoFondo.nubes => '☁',
          TipoFondo.olas || TipoFondo.montanas => '☀',
          _ => '✦',
        };
    return Text(simbolo, style: TextStyle(fontSize: 22, color: paleta.acento));
  }
}

/// El recuadro de abajo con la explicación de la promesa.
class _Significado extends StatelessWidget {
  const _Significado({
    required this.texto,
    required this.paleta,
    required this.fuente,
    required this.tamano,
    required this.minimal,
    required this.alinear,
  });

  final String texto;
  final Paleta paleta;
  final Fuente fuente;
  final double tamano;
  final bool minimal;
  final TextAlign alinear;

  @override
  Widget build(BuildContext context) {
    final linea = Expanded(
      child: Container(height: 1, color: paleta.acento.withAlpha(110)),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: paleta.panel,
        borderRadius: BorderRadius.circular(minimal ? 6 : 14),
        border: minimal
            ? null
            : Border.all(color: paleta.acento.withAlpha(70), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              linea,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'LO QUE SIGNIFICA',
                  style: fuente.cuerpo(
                    TextStyle(
                      fontSize: tamano * 0.78,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                      color: paleta.acento,
                    ),
                  ),
                ),
              ),
              linea,
            ],
          ),
          SizedBox(height: tamano * 0.7),
          SizedBox(
            width: double.infinity,
            child: Text(
              texto,
              textAlign: alinear,
              style: fuente.cuerpo(
                TextStyle(
                  fontSize: tamano,
                  height: 1.45,
                  color: paleta.texto,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
