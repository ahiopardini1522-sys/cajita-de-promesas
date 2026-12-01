import 'package:flutter/material.dart';

/// Qué fondo se dibuja detrás de la promesa.
enum TipoFondo { papelito, degradado, acuarela, minimalista, noche, madera }

/// Una combinación de colores dentro de una plantilla.
class Paleta {
  const Paleta({
    required this.nombre,
    required this.fondo,
    required this.texto,
    required this.acento,
    required this.panel,
  });

  final String nombre;

  /// Colores del fondo (degradado). En la acuarela, el primero es el papel
  /// y los demás son las manchas de color.
  final List<Color> fondo;

  /// Color de las letras.
  final Color texto;

  /// Color de la cita, los adornos y los títulos.
  final Color acento;

  /// Fondo del recuadro del significado.
  final Color panel;
}

/// Un diseño de imagen con sus variantes de color.
class Plantilla {
  const Plantilla({
    required this.nombre,
    required this.nombreCorto,
    required this.tipo,
    required this.paletas,
    required this.fuenteSugerida,
  });

  final String nombre;
  final String nombreCorto;
  final TipoFondo tipo;
  final List<Paleta> paletas;

  /// Posición en [fuentes] que mejor le queda a este diseño.
  final int fuenteSugerida;
}

/// Un tipo de letra. Son las que ya vienen en Android, así funcionan
/// sin internet.
class Fuente {
  const Fuente({
    required this.nombre,
    required this.familia,
    required this.familiaCuerpo,
    this.peso = FontWeight.w400,
    this.cursiva = false,
    this.escala = 1.0,
  });

  final String nombre;

  /// Letra del versículo.
  final String familia;

  /// Letra de la cita y del significado (siempre fácil de leer).
  final String familiaCuerpo;
  final FontWeight peso;
  final bool cursiva;

  /// Algunas letras se ven más chicas; esto las empareja.
  final double escala;
}

const List<Fuente> fuentes = [
  Fuente(
    nombre: 'Clásica',
    familia: 'serif',
    familiaCuerpo: 'serif',
    cursiva: true,
  ),
  Fuente(
    nombre: 'Moderna',
    familia: 'sans-serif',
    familiaCuerpo: 'sans-serif',
    peso: FontWeight.w500,
  ),
  Fuente(
    nombre: 'Fina',
    familia: 'sans-serif',
    familiaCuerpo: 'sans-serif',
    peso: FontWeight.w300,
  ),
  Fuente(
    nombre: 'Manuscrita',
    familia: 'cursive',
    familiaCuerpo: 'serif',
    escala: 1.18,
  ),
  Fuente(
    nombre: 'Alegre',
    familia: 'casual',
    familiaCuerpo: 'sans-serif',
  ),
  Fuente(
    nombre: 'Angosta',
    familia: 'sans-serif-condensed',
    familiaCuerpo: 'sans-serif-condensed',
    escala: 1.06,
  ),
];

/// Tamaño de la imagen.
class Formato {
  const Formato({
    required this.nombre,
    required this.uso,
    required this.proporcion,
  });

  final String nombre;
  final String uso;

  /// Ancho dividido alto.
  final double proporcion;
}

const List<Formato> formatos = [
  Formato(nombre: 'Cuadrado', uso: 'WhatsApp', proporcion: 1),
  Formato(nombre: 'Retrato', uso: 'Publicación', proporcion: 4 / 5),
  Formato(nombre: 'Vertical', uso: 'Estados', proporcion: 9 / 16),
];

Paleta _papel(String nombre, Color c) => Paleta(
      nombre: nombre,
      fondo: [Color.lerp(c, Colors.white, 0.55)!, Color.lerp(c, Colors.white, 0.2)!],
      texto: const Color(0xFF3B2A20),
      acento: Color.lerp(c, Colors.black, 0.55)!,
      panel: const Color(0x8CFFFFFF),
    );

/// Las 6 plantillas. La primera usa el color del papelito que salió hoy.
List<Plantilla> plantillasPara(Color colorPapel) => [
      Plantilla(
        nombre: 'Papelito de colores',
        nombreCorto: 'Papelito',
        tipo: TipoFondo.papelito,
        fuenteSugerida: 3,
        paletas: [
          _papel('Mi papelito', colorPapel),
          _papel('Rosa', const Color(0xFFF48FB1)),
          _papel('Celeste', const Color(0xFF81C7F0)),
          _papel('Amarillo', const Color(0xFFF7D154)),
          _papel('Verde', const Color(0xFF8ED081)),
          _papel('Lila', const Color(0xFFB79CE8)),
        ],
      ),
      const Plantilla(
        nombre: 'Degradado amanecer',
        nombreCorto: 'Amanecer',
        tipo: TipoFondo.degradado,
        fuenteSugerida: 0,
        paletas: [
          Paleta(
            nombre: 'Amanecer',
            fondo: [Color(0xFFFFE3B3), Color(0xFFFFB38A), Color(0xFFF28B9B)],
            texto: Color(0xFF3B1E2B),
            acento: Color(0xFF8E2442),
            panel: Color(0x73FFFFFF),
          ),
          Paleta(
            nombre: 'Lavanda',
            fondo: [Color(0xFFFFE0CC), Color(0xFFE6C1E8), Color(0xFFB8A4F0)],
            texto: Color(0xFF2E1F45),
            acento: Color(0xFF5B3A8C),
            panel: Color(0x73FFFFFF),
          ),
          Paleta(
            nombre: 'Cielo',
            fondo: [Color(0xFFFFF1C1), Color(0xFFB4DCF2), Color(0xFF79AEE0)],
            texto: Color(0xFF13304D),
            acento: Color(0xFF1D4E7E),
            panel: Color(0x73FFFFFF),
          ),
          Paleta(
            nombre: 'Atardecer',
            fondo: [Color(0xFFFF9A62), Color(0xFFE2537A), Color(0xFF6A3093)],
            texto: Color(0xFFFFFFFF),
            acento: Color(0xFFFFE29A),
            panel: Color(0x40000000),
          ),
        ],
      ),
      const Plantilla(
        nombre: 'Acuarela suave',
        nombreCorto: 'Acuarela',
        tipo: TipoFondo.acuarela,
        fuenteSugerida: 0,
        paletas: [
          Paleta(
            nombre: 'Rosas',
            fondo: [
              Color(0xFFFFFDF8),
              Color(0xFFF6B8C8),
              Color(0xFFF9D9A8),
              Color(0xFFC9B6E8),
            ],
            texto: Color(0xFF4A2B3A),
            acento: Color(0xFFA0446A),
            panel: Color(0x99FFFFFF),
          ),
          Paleta(
            nombre: 'Mar',
            fondo: [
              Color(0xFFFDFEFF),
              Color(0xFFA7D3E8),
              Color(0xFFB6E2D3),
              Color(0xFFD4C6F0),
            ],
            texto: Color(0xFF1F3A4D),
            acento: Color(0xFF2D6A8E),
            panel: Color(0x99FFFFFF),
          ),
          Paleta(
            nombre: 'Jardín',
            fondo: [
              Color(0xFFFFFEF7),
              Color(0xFFC5E3B5),
              Color(0xFFF6E3A1),
              Color(0xFFF4C2C2),
            ],
            texto: Color(0xFF2F3B26),
            acento: Color(0xFF5E7F3A),
            panel: Color(0x99FFFFFF),
          ),
        ],
      ),
      const Plantilla(
        nombre: 'Minimalista blanco',
        nombreCorto: 'Minimalista',
        tipo: TipoFondo.minimalista,
        fuenteSugerida: 2,
        paletas: [
          Paleta(
            nombre: 'Blanco',
            fondo: [Color(0xFFFFFFFF)],
            texto: Color(0xFF222222),
            acento: Color(0xFFB83242),
            panel: Color(0xFFF6F2F2),
          ),
          Paleta(
            nombre: 'Crema',
            fondo: [Color(0xFFFAF6EF)],
            texto: Color(0xFF2B2B2B),
            acento: Color(0xFF9A6B2F),
            panel: Color(0xFFF1EADC),
          ),
          Paleta(
            nombre: 'Gris',
            fondo: [Color(0xFFF2F3F5)],
            texto: Color(0xFF1F2933),
            acento: Color(0xFF2E5E8C),
            panel: Color(0xFFFFFFFF),
          ),
          Paleta(
            nombre: 'Negro',
            fondo: [Color(0xFF141414)],
            texto: Color(0xFFF5F5F5),
            acento: Color(0xFFE8C26A),
            panel: Color(0xFF222222),
          ),
        ],
      ),
      const Plantilla(
        nombre: 'Noche estrellada',
        nombreCorto: 'Noche',
        tipo: TipoFondo.noche,
        fuenteSugerida: 0,
        paletas: [
          Paleta(
            nombre: 'Noche',
            fondo: [Color(0xFF0B1026), Color(0xFF1B2440), Color(0xFF3A2E5C)],
            texto: Color(0xFFFFF6E5),
            acento: Color(0xFFE8C26A),
            panel: Color(0x1FFFFFFF),
          ),
          Paleta(
            nombre: 'Azul',
            fondo: [Color(0xFF020617), Color(0xFF0F2A5C), Color(0xFF1E3A8A)],
            texto: Color(0xFFF1F5FF),
            acento: Color(0xFFF2D27C),
            panel: Color(0x1FFFFFFF),
          ),
          Paleta(
            nombre: 'Violeta',
            fondo: [Color(0xFF12061F), Color(0xFF3B1D5E), Color(0xFF6B2E6E)],
            texto: Color(0xFFFFF0F6),
            acento: Color(0xFFF5C77E),
            panel: Color(0x1FFFFFFF),
          ),
          Paleta(
            nombre: 'Bosque',
            fondo: [Color(0xFF04140F), Color(0xFF0E3B33), Color(0xFF1F5D4F)],
            texto: Color(0xFFF0FFF8),
            acento: Color(0xFFE8C26A),
            panel: Color(0x1FFFFFFF),
          ),
        ],
      ),
      const Plantilla(
        nombre: 'Madera rústica',
        nombreCorto: 'Madera',
        tipo: TipoFondo.madera,
        fuenteSugerida: 0,
        paletas: [
          Paleta(
            nombre: 'Nogal',
            fondo: [Color(0xFF8B5A2B), Color(0xFF6B3F1D)],
            texto: Color(0xFFFFF3DC),
            acento: Color(0xFFF2C46D),
            panel: Color(0x52000000),
          ),
          Paleta(
            nombre: 'Pino',
            fondo: [Color(0xFFDDB680), Color(0xFFB98A55)],
            texto: Color(0xFF3A2414),
            acento: Color(0xFF6B3410),
            panel: Color(0x99FFF8EC),
          ),
          Paleta(
            nombre: 'Ébano',
            fondo: [Color(0xFF4A2C17), Color(0xFF2E1A0D)],
            texto: Color(0xFFF7E7C6),
            acento: Color(0xFFE0A85A),
            panel: Color(0x40000000),
          ),
          Paleta(
            nombre: 'Gastada',
            fondo: [Color(0xFF9A9184), Color(0xFF6F675C)],
            texto: Color(0xFFFFFFFF),
            acento: Color(0xFFFFE3A3),
            panel: Color(0x47000000),
          ),
        ],
      ),
    ];
