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
  });

  static const double ancho = 360;

  final Promesa promesa;
  final Plantilla plantilla;
  final Paleta paleta;
  final Fuente fuente;
  final Formato formato;
  final bool conSignificado;

  @override
  Widget build(BuildContext context) {
    final alto = ancho / formato.proporcion;
    final minimal = plantilla.tipo == TipoFondo.minimalista;

    // Tamaños de letra según el formato y el largo del versículo.
    final esCuadrado = formato.proporcion >= 1;
    final esVertical = formato.proporcion < 0.7;
    var verso = esCuadrado ? 20.0 : (esVertical ? 25.0 : 22.0);
    var cuerpo = esCuadrado ? 12.5 : (esVertical ? 15.0 : 13.5);
    if (!conSignificado) verso += 4;
    if (promesa.texto.length > 180) verso *= 0.88;
    verso *= fuente.escala;

    final margenX = esCuadrado ? 26.0 : 30.0;
    final anchoTexto = ancho - margenX * 2;

    return SizedBox(
      width: ancho,
      height: alto,
      child: Stack(
        children: [
          Positioned.fill(
            child: FondoTarjeta(tipo: plantilla.tipo, paleta: paleta),
          ),
          if (!minimal && plantilla.tipo != TipoFondo.papelito)
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(12),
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
            padding: EdgeInsets.fromLTRB(margenX, 28, margenX, 18),
            child: Column(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: anchoTexto,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _adorno(minimal),
                          SizedBox(height: verso * 0.6),
                          Text(
                            '“${promesa.texto}”',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: fuente.familia,
                              fontSize: verso,
                              fontWeight: fuente.peso,
                              fontStyle: fuente.cursiva
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                              height: 1.38,
                              color: paleta.texto,
                            ),
                          ),
                          SizedBox(height: verso * 0.6),
                          Text(
                            minimal ? '— ${promesa.cita}' : promesa.cita,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: fuente.familiaCuerpo,
                              fontSize: cuerpo + 3,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: paleta.acento,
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
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _adorno(bool minimal) {
    if (minimal) {
      return Container(width: 36, height: 2.5, color: paleta.acento);
    }
    final simbolo = switch (plantilla.tipo) {
      TipoFondo.noche => '✧',
      TipoFondo.papelito => '♥',
      TipoFondo.madera => '✝',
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
  });

  final String texto;
  final Paleta paleta;
  final Fuente fuente;
  final double tamano;
  final bool minimal;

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
                  style: TextStyle(
                    fontFamily: fuente.familiaCuerpo,
                    fontSize: tamano * 0.78,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                    color: paleta.acento,
                  ),
                ),
              ),
              linea,
            ],
          ),
          SizedBox(height: tamano * 0.7),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: fuente.familiaCuerpo,
              fontSize: tamano,
              height: 1.45,
              color: paleta.texto,
            ),
          ),
        ],
      ),
    );
  }
}
