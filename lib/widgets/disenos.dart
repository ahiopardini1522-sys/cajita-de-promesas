import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Qué fondo se dibuja detrás de la promesa.
enum TipoFondo {
  papelito,
  degradado,
  acuarela,
  minimalista,
  noche,
  madera,
  flores,
  corazones,
  olas,
  montanas,
  rayos,
  bokeh,
  geometrico,
  confeti,
  pizarra,
  kraft,
  marmol,
  hojas,
  nubes,
  cruz,
  lunares,
  rayas,
  arcoiris,
  paloma,
  biblia,
  velas,
  trigo,
  sol,
  dunas,
  lluvia,
  nieve,
  mariposas,
  globos,
  galaxia,
  cuadrille,
  ondas,
  guirnalda,
  carta,
  pergamino,
  polaroid,
  corona,
  laurel,
  abstracto,
  ladrillos,
  tulipanes,
  faro,
  foto,
}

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

  /// Colores del fondo. En la acuarela, el primero es el papel y los demás
  /// son las manchas. En "Tu foto", el primero es el filtro sobre la foto.
  final List<Color> fondo;

  /// Color de las letras.
  final Color texto;

  /// Color de la cita, los adornos y los dibujos.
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
    this.fuenteSugerida = 'Clásica',
    this.marco = true,
    this.sombra = false,
  });

  final String nombre;
  final String nombreCorto;
  final TipoFondo tipo;
  final List<Paleta> paletas;

  /// Nombre de la letra que mejor le queda.
  final String fuenteSugerida;

  /// Si por defecto lleva un marco fino.
  final bool marco;

  /// Si por defecto las letras llevan sombra.
  final bool sombra;
}

/// Un tipo de letra. Las "del celular" funcionan sin internet; las demás
/// se bajan una sola vez la primera vez que se usan y quedan guardadas.
class Fuente {
  const Fuente(
    this.nombre, {
    this.google,
    this.sistema = 'serif',
    this.cuerpoGoogle,
    this.cuerpoSistema = 'serif',
    this.peso = FontWeight.w400,
    this.cursiva = false,
    this.escala = 1.0,
  });

  final String nombre;
  final String? google;
  final String sistema;
  final String? cuerpoGoogle;
  final String cuerpoSistema;
  final FontWeight peso;
  final bool cursiva;

  /// Algunas letras se ven más chicas; esto las empareja.
  final double escala;

  static TextStyle _aplicar(String? google, String sistema, TextStyle base) {
    if (google != null) {
      try {
        return GoogleFonts.getFont(google, textStyle: base);
      } catch (_) {
        // Si la letra no existe, se usa la del celular.
      }
    }
    return base.copyWith(fontFamily: sistema);
  }

  /// Estilo para el versículo.
  TextStyle verso(TextStyle base) => _aplicar(
        google,
        sistema,
        base.copyWith(
          fontWeight: peso,
          fontStyle: cursiva ? FontStyle.italic : FontStyle.normal,
        ),
      );

  /// Estilo para la cita y el significado (siempre fácil de leer).
  TextStyle cuerpo(TextStyle base) =>
      _aplicar(cuerpoGoogle, cuerpoSistema, base);
}

const List<Fuente> fuentes = [
  // Del celular (sin internet)
  Fuente('Clásica', cursiva: true),
  Fuente('Moderna',
      sistema: 'sans-serif', cuerpoSistema: 'sans-serif', peso: FontWeight.w500),
  Fuente('Manuscrita', sistema: 'cursive', escala: 1.18),
  Fuente('Alegre', sistema: 'casual', cuerpoSistema: 'sans-serif'),
  Fuente('Angosta',
      sistema: 'sans-serif-condensed',
      cuerpoSistema: 'sans-serif-condensed',
      escala: 1.06),
  // Elegantes
  Fuente('Elegante',
      google: 'Playfair Display', cuerpoGoogle: 'Lora', cursiva: true),
  Fuente('Libro', google: 'Lora', cuerpoGoogle: 'Lora'),
  Fuente('Lectura',
      google: 'Merriweather', cuerpoGoogle: 'Merriweather', peso: FontWeight.w300),
  Fuente('Antigua',
      google: 'Cormorant Garamond',
      cuerpoGoogle: 'EB Garamond',
      peso: FontWeight.w600,
      cursiva: true,
      escala: 1.12),
  Fuente('Romana', google: 'Cinzel', cuerpoGoogle: 'Lora', escala: 0.9),
  Fuente('Titular', google: 'Abril Fatface', cuerpoGoogle: 'Lora', escala: 0.95),
  // Caligrafía
  Fuente('Caligrafía', google: 'Great Vibes', cuerpoGoogle: 'Lora', escala: 1.35),
  Fuente('Romántica', google: 'Allura', cuerpoGoogle: 'Lora', escala: 1.4),
  Fuente('Firma', google: 'Sacramento', cuerpoGoogle: 'Quicksand', escala: 1.45),
  Fuente('Bailarina',
      google: 'Dancing Script', cuerpoGoogle: 'Quicksand', escala: 1.15),
  Fuente('Pincel', google: 'Satisfy', cuerpoGoogle: 'Quicksand', escala: 1.15),
  Fuente('Ternura', google: 'Courgette', cuerpoGoogle: 'Quicksand'),
  Fuente('Brocha', google: 'Kaushan Script', cuerpoGoogle: 'Poppins', escala: 1.05),
  Fuente('Divertida', google: 'Pacifico', cuerpoGoogle: 'Quicksand', escala: 0.95),
  Fuente('Cartel', google: 'Lobster', cuerpoGoogle: 'Poppins', escala: 1.05),
  // A mano
  Fuente('A mano', google: 'Caveat', cuerpoGoogle: 'Patrick Hand', escala: 1.25),
  Fuente('Cuaderno', google: 'Kalam', cuerpoGoogle: 'Kalam'),
  Fuente('Escolar',
      google: 'Patrick Hand', cuerpoGoogle: 'Patrick Hand', escala: 1.1),
  Fuente('Dibujada',
      google: 'Amatic SC',
      cuerpoGoogle: 'Patrick Hand',
      peso: FontWeight.w700,
      escala: 1.4),
  Fuente('Infantil',
      google: 'Indie Flower', cuerpoGoogle: 'Patrick Hand', escala: 1.1),
  Fuente('Lápiz',
      google: 'Shadows Into Light', cuerpoGoogle: 'Patrick Hand', escala: 1.15),
  // Modernas
  Fuente('Redonda',
      google: 'Comfortaa',
      cuerpoGoogle: 'Comfortaa',
      peso: FontWeight.w600,
      escala: 0.95),
  Fuente('Suave',
      google: 'Quicksand', cuerpoGoogle: 'Quicksand', peso: FontWeight.w500),
  Fuente('Fuerte',
      google: 'Montserrat',
      cuerpoGoogle: 'Montserrat',
      peso: FontWeight.w700,
      escala: 0.95),
  Fuente('Limpia',
      google: 'Poppins',
      cuerpoGoogle: 'Poppins',
      peso: FontWeight.w500,
      escala: 0.95),
  Fuente('Fina',
      google: 'Raleway', cuerpoGoogle: 'Raleway', peso: FontWeight.w300),
  Fuente('Retro',
      google: 'Josefin Sans', cuerpoGoogle: 'Josefin Sans', peso: FontWeight.w600),
  Fuente('Impacto', google: 'Bebas Neue', cuerpoGoogle: 'Montserrat', escala: 1.25),
];

int indiceDeFuente(String nombre) {
  final i = fuentes.indexWhere((f) => f.nombre == nombre);
  return i < 0 ? 0 : i;
}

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
  Formato(nombre: 'Ancho', uso: 'Facebook', proporcion: 16 / 9),
];

/// Ajustes extra de la pestaña "Más".
class Ajustes {
  const Ajustes({
    this.tamano = 1.0,
    this.izquierda = false,
    this.marco = true,
    this.sombra = false,
    this.marca = true,
    this.adorno,
  });

  final double tamano;
  final bool izquierda;
  final bool marco;
  final bool sombra;
  final bool marca;

  /// null = el del diseño; '' = ninguno.
  final String? adorno;

  Ajustes copiar({
    double? tamano,
    bool? izquierda,
    bool? marco,
    bool? sombra,
    bool? marca,
    String? adorno,
    bool adornoAuto = false,
  }) =>
      Ajustes(
        tamano: tamano ?? this.tamano,
        izquierda: izquierda ?? this.izquierda,
        marco: marco ?? this.marco,
        sombra: sombra ?? this.sombra,
        marca: marca ?? this.marca,
        adorno: adornoAuto ? null : (adorno ?? this.adorno),
      );
}

const List<String> adornos = ['✝', '✦', '✧', '♥', '❀', '✿', '☀', '☁', '♪', '🕊️', '🙏', '🌿', '⭐', '🌸'];

/// Colores para armar una combinación propia.
const List<Color> coloresLibres = [
  Color(0xFFFFFFFF), Color(0xFFFFF8EC), Color(0xFFF5E6CC), Color(0xFFE8D5B5),
  Color(0xFFFFD1DC), Color(0xFFF48FB1), Color(0xFFE91E63), Color(0xFFB71C1C),
  Color(0xFF7E1A2A), Color(0xFFFFCC80), Color(0xFFFF9800), Color(0xFFE65100),
  Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFF2C46D), Color(0xFFC5E1A5),
  Color(0xFF8BC34A), Color(0xFF2E7D32), Color(0xFF1B5E20), Color(0xFFB2EBF2),
  Color(0xFF26C6DA), Color(0xFF00838F), Color(0xFFBBDEFB), Color(0xFF2196F3),
  Color(0xFF0D47A1), Color(0xFF1A237E), Color(0xFFD1C4E9), Color(0xFF7E57C2),
  Color(0xFF4A148C), Color(0xFFBCAAA4), Color(0xFF8D6E63), Color(0xFF5D4037),
  Color(0xFF3E2723), Color(0xFFBDBDBD), Color(0xFF757575), Color(0xFF424242),
  Color(0xFF212121), Color(0xFF000000),
];

/// Arma una combinación con los colores que eligió la persona.
Paleta paletaLibre(TipoFondo tipo, Color fondo1, Color fondo2, Color letras,
    Color detalles) {
  final letrasClaras = letras.computeLuminance() > 0.45;
  final List<Color> fondo;
  switch (tipo) {
    case TipoFondo.acuarela:
      fondo = [fondo1, fondo2, Color.lerp(fondo2, detalles, 0.4)!];
    case TipoFondo.foto:
      fondo = [fondo1.withAlpha(140)];
    default:
      fondo = [fondo1, fondo2];
  }
  return Paleta(
    nombre: 'Mía',
    fondo: fondo,
    texto: letras,
    acento: detalles,
    panel: letrasClaras ? const Color(0x38000000) : const Color(0x8CFFFFFF),
  );
}

// ---------- Ayudas para escribir las paletas ----------

/// Paleta clara (letras oscuras).
Paleta _c(String nombre, List<int> fondo, int acento,
        {int texto = 0xFF2B2420, int panel = 0x8CFFFFFF}) =>
    Paleta(
      nombre: nombre,
      fondo: [for (final v in fondo) Color(v)],
      texto: Color(texto),
      acento: Color(acento),
      panel: Color(panel),
    );

/// Paleta oscura (letras claras).
Paleta _o(String nombre, List<int> fondo, int acento,
        {int texto = 0xFFFFF8EE, int panel = 0x33000000}) =>
    Paleta(
      nombre: nombre,
      fondo: [for (final v in fondo) Color(v)],
      texto: Color(texto),
      acento: Color(acento),
      panel: Color(panel),
    );

Paleta _papel(String nombre, Color c) => Paleta(
      nombre: nombre,
      fondo: [
        Color.lerp(c, Colors.white, 0.55)!,
        Color.lerp(c, Colors.white, 0.2)!,
      ],
      texto: const Color(0xFF3B2A20),
      acento: Color.lerp(c, Colors.black, 0.55)!,
      panel: const Color(0x8CFFFFFF),
    );

/// Todas las plantillas. La primera usa el color del papelito que salió hoy.
List<Plantilla> plantillasPara(Color colorPapel) => [
      Plantilla(
        nombre: 'Papelito de colores',
        nombreCorto: 'Papelito',
        tipo: TipoFondo.papelito,
        fuenteSugerida: 'Manuscrita',
        marco: false,
        paletas: [
          _papel('Mi papelito', colorPapel),
          _papel('Rosa', const Color(0xFFF48FB1)),
          _papel('Celeste', const Color(0xFF81C7F0)),
          _papel('Amarillo', const Color(0xFFF7D154)),
          _papel('Verde', const Color(0xFF8ED081)),
          _papel('Lila', const Color(0xFFB79CE8)),
          _papel('Naranja', const Color(0xFFFFA463)),
          _papel('Turquesa', const Color(0xFF4DD0C4)),
          _papel('Blanco', const Color(0xFFE6E0D8)),
        ],
      ),
      Plantilla(
        nombre: 'Degradado amanecer',
        nombreCorto: 'Amanecer',
        tipo: TipoFondo.degradado,
        paletas: [
          _c('Amanecer', [0xFFFFE3B3, 0xFFFFB38A, 0xFFF28B9B], 0xFF8E2442,
              texto: 0xFF3B1E2B),
          _c('Lavanda', [0xFFFFE0CC, 0xFFE6C1E8, 0xFFB8A4F0], 0xFF5B3A8C,
              texto: 0xFF2E1F45),
          _c('Cielo', [0xFFFFF1C1, 0xFFB4DCF2, 0xFF79AEE0], 0xFF1D4E7E,
              texto: 0xFF13304D),
          _c('Menta', [0xFFE0F7EF, 0xFFA8E6CF, 0xFF7FD1B9], 0xFF1E6B57),
          _c('Durazno', [0xFFFFF1E6, 0xFFFFCDB2, 0xFFE5989B], 0xFF8C3B4A),
          _o('Atardecer', [0xFFFF9A62, 0xFFE2537A, 0xFF6A3093], 0xFFFFE29A,
              texto: 0xFFFFFFFF),
          _o('Océano', [0xFF1A2980, 0xFF26D0CE], 0xFFFFF2B2),
          _o('Uva', [0xFF41295A, 0xFF2F0743], 0xFFF5C77E),
          _o('Fuego', [0xFFF12711, 0xFFF5AF19], 0xFFFFF6D5, texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Acuarela suave',
        nombreCorto: 'Acuarela',
        tipo: TipoFondo.acuarela,
        marco: false,
        fuenteSugerida: 'Elegante',
        paletas: [
          _c('Rosas', [0xFFFFFDF8, 0xFFF6B8C8, 0xFFF9D9A8, 0xFFC9B6E8],
              0xFFA0446A, texto: 0xFF4A2B3A, panel: 0x99FFFFFF),
          _c('Mar', [0xFFFDFEFF, 0xFFA7D3E8, 0xFFB6E2D3, 0xFFD4C6F0],
              0xFF2D6A8E, texto: 0xFF1F3A4D, panel: 0x99FFFFFF),
          _c('Jardín', [0xFFFFFEF7, 0xFFC5E3B5, 0xFFF6E3A1, 0xFFF4C2C2],
              0xFF5E7F3A, texto: 0xFF2F3B26, panel: 0x99FFFFFF),
          _c('Atardecer', [0xFFFFFDF9, 0xFFFFC2A1, 0xFFF7A8B8, 0xFFFFE6A7],
              0xFFB5543C, panel: 0x99FFFFFF),
          _c('Lavanda', [0xFFFDFCFF, 0xFFCDB4DB, 0xFFBDE0FE, 0xFFFFC8DD],
              0xFF6A4C93, panel: 0x99FFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Minimalista',
        nombreCorto: 'Minimal',
        tipo: TipoFondo.minimalista,
        fuenteSugerida: 'Fina',
        marco: false,
        paletas: [
          _c('Blanco', [0xFFFFFFFF], 0xFFB83242, panel: 0xFFF6F2F2),
          _c('Crema', [0xFFFAF6EF], 0xFF9A6B2F, panel: 0xFFF1EADC),
          _c('Gris', [0xFFF2F3F5], 0xFF2E5E8C, panel: 0xFFFFFFFF),
          _c('Rosa suave', [0xFFFFF0F3], 0xFFC9184A, panel: 0xFFFFFFFF),
          _c('Oliva', [0xFFEEF0E5], 0xFF556B2F, panel: 0xFFFFFFFF),
          _o('Negro', [0xFF141414], 0xFFE8C26A, panel: 0xFF222222),
          _o('Marino', [0xFF0F1C2E], 0xFFE8C26A, panel: 0xFF18293F),
        ],
      ),
      Plantilla(
        nombre: 'Noche estrellada',
        nombreCorto: 'Noche',
        tipo: TipoFondo.noche,
        paletas: [
          _o('Noche', [0xFF0B1026, 0xFF1B2440, 0xFF3A2E5C], 0xFFE8C26A,
              panel: 0x1FFFFFFF),
          _o('Azul', [0xFF020617, 0xFF0F2A5C, 0xFF1E3A8A], 0xFFF2D27C,
              panel: 0x1FFFFFFF),
          _o('Violeta', [0xFF12061F, 0xFF3B1D5E, 0xFF6B2E6E], 0xFFF5C77E,
              panel: 0x1FFFFFFF),
          _o('Bosque', [0xFF04140F, 0xFF0E3B33, 0xFF1F5D4F], 0xFFE8C26A,
              panel: 0x1FFFFFFF),
          _o('Medianoche', [0xFF000000, 0xFF0B0B2B, 0xFF1B1B4F], 0xFFD7DFFF,
              panel: 0x1FFFFFFF),
          _o('Aurora', [0xFF0B1026, 0xFF0F3B4F, 0xFF2C6E63], 0xFF9EF0C8,
              panel: 0x1FFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Madera rústica',
        nombreCorto: 'Madera',
        tipo: TipoFondo.madera,
        paletas: [
          _o('Nogal', [0xFF8B5A2B, 0xFF6B3F1D], 0xFFF2C46D, panel: 0x52000000),
          _c('Pino', [0xFFDDB680, 0xFFB98A55], 0xFF6B3410,
              texto: 0xFF3A2414, panel: 0x99FFF8EC),
          _o('Ébano', [0xFF4A2C17, 0xFF2E1A0D], 0xFFE0A85A, panel: 0x40000000),
          _o('Gastada', [0xFF9A9184, 0xFF6F675C], 0xFFFFE3A3,
              texto: 0xFFFFFFFF, panel: 0x47000000),
          _o('Roble', [0xFFA0693A, 0xFF7A4A24], 0xFFFFD98A, panel: 0x47000000),
          _c('Blanca', [0xFFE9E1D4, 0xFFCFC3B0], 0xFF7A4A24,
              texto: 0xFF3A2A1A, panel: 0x99FFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Flores',
        nombreCorto: 'Flores',
        tipo: TipoFondo.flores,
        fuenteSugerida: 'Bailarina',
        paletas: [
          _c('Rosado', [0xFFFFF5F7, 0xFFFFE3EA], 0xFFD6336C, texto: 0xFF4A2030),
          _c('Campo', [0xFFFFFCEB, 0xFFFFF3C4], 0xFFE07A1F, texto: 0xFF4A3415),
          _c('Lila', [0xFFF7F2FF, 0xFFE9DDFB], 0xFF7B4FC4, texto: 0xFF33224D),
          _c('Celeste', [0xFFF0F8FF, 0xFFD9ECFB], 0xFF2B6CB0, texto: 0xFF1B2E45),
          _c('Blanco', [0xFFFFFFFF, 0xFFF6F6F6], 0xFFC0392B),
          _o('Noche', [0xFF2A1B3D, 0xFF1A1026], 0xFFF4A6C8, texto: 0xFFFFF0F6),
        ],
      ),
      Plantilla(
        nombre: 'Corazones',
        nombreCorto: 'Corazones',
        tipo: TipoFondo.corazones,
        fuenteSugerida: 'Ternura',
        paletas: [
          _c('Rosa', [0xFFFFE4EC, 0xFFFFC2D4], 0xFFC2185B),
          _c('Durazno', [0xFFFFF0E5, 0xFFFFD6C2], 0xFFD1495B),
          _c('Lila', [0xFFF3E8FF, 0xFFE0C8FF], 0xFF8E44AD),
          _c('Blanco', [0xFFFFFFFF, 0xFFFFF5F7], 0xFFE91E63),
          _o('Rojo', [0xFFB71C1C, 0xFF7F0000], 0xFFFFD6DE, texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Olas del mar',
        nombreCorto: 'Mar',
        tipo: TipoFondo.olas,
        paletas: [
          _c('Playa', [0xFFE6F7FF, 0xFFBDE8F5], 0xFF0B6E99, texto: 0xFF103446),
          _c('Turquesa', [0xFFE0FBF7, 0xFFA6EDE2], 0xFF0E8C7F, texto: 0xFF0F3B36),
          _c('Atardecer', [0xFFFFE3C2, 0xFFFFB199], 0xFF1F4E79),
          _c('Celeste', [0xFFF5FBFF, 0xFFD6ECFF], 0xFF3D7CC9),
          _o('Noche', [0xFF0B1D33, 0xFF14365C], 0xFF7FD3F5, texto: 0xFFF0FAFF),
        ],
      ),
      Plantilla(
        nombre: 'Montañas',
        nombreCorto: 'Montañas',
        tipo: TipoFondo.montanas,
        paletas: [
          _c('Amanecer', [0xFFFFE8C7, 0xFFFFC3A0, 0xFFFF9F9F], 0xFF5B2C48),
          _c('Azul', [0xFFDFF1FF, 0xFFB5D8F5], 0xFF25476A),
          _c('Verde', [0xFFEAF6E1, 0xFFC9E7B5], 0xFF2F5D3A),
          _o('Atardecer', [0xFFFF7E5F, 0xFFFEB47B], 0xFF3B1F4A,
              texto: 0xFFFFFFFF),
          _o('Noche', [0xFF0B1026, 0xFF2B2F5C], 0xFF5A6399, texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Rayos de luz',
        nombreCorto: 'Luz',
        tipo: TipoFondo.rayos,
        fuenteSugerida: 'Romana',
        paletas: [
          _c('Dorado', [0xFFFFF6D5, 0xFFFFD97A], 0xFF8A5A00, texto: 0xFF3A2A00),
          _c('Celeste', [0xFFEAF6FF, 0xFFB9DDF7], 0xFF1F5B8F),
          _c('Rosa', [0xFFFFF0F5, 0xFFFFC9DD], 0xFFA3325C),
          _o('Gloria', [0xFF8E0E00, 0xFF1F1C18], 0xFFFFD36E, texto: 0xFFFFFFFF),
          _o('Violeta', [0xFF3A1C71, 0xFFD76D77], 0xFFFFE9A8, texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Luces',
        nombreCorto: 'Luces',
        tipo: TipoFondo.bokeh,
        sombra: true,
        paletas: [
          _o('Dorado', [0xFF1A1208, 0xFF3B2A10], 0xFFF2C46D),
          _o('Rosa', [0xFF2B0A1E, 0xFF5C1A3E], 0xFFFF9EC7),
          _o('Azul', [0xFF06142E, 0xFF123B6B], 0xFF9ED8FF),
          _o('Verde', [0xFF061A12, 0xFF0F3D2B], 0xFFB6F5C9),
          _c('Claro', [0xFFFFF8F0, 0xFFFFE7D1], 0xFFC46B2A, texto: 0xFF3A2414),
        ],
      ),
      Plantilla(
        nombre: 'Geométrico',
        nombreCorto: 'Geométrico',
        tipo: TipoFondo.geometrico,
        fuenteSugerida: 'Limpia',
        paletas: [
          _o('Azul', [0xFF1E3C72, 0xFF2A5298], 0xFFFFD36E),
          _o('Coral', [0xFFFF9A8B, 0xFFFF6A88], 0xFFFFF2C2, texto: 0xFFFFFFFF),
          _o('Violeta', [0xFF5F2C82, 0xFF49A09D], 0xFFFFE9A8),
          _c('Menta', [0xFFD4FCE5, 0xFF9BE7C4], 0xFF0F6B4F),
          _c('Gris', [0xFFECEFF3, 0xFFCBD2DC], 0xFF34495E),
        ],
      ),
      Plantilla(
        nombre: 'Confeti',
        nombreCorto: 'Confeti',
        tipo: TipoFondo.confeti,
        fuenteSugerida: 'Divertida',
        paletas: [
          _c('Fiesta', [0xFFFFFDF7, 0xFFFFF4E0], 0xFFD7263D),
          _c('Rosa', [0xFFFFF3F7, 0xFFFFE3EC], 0xFFB0245C),
          _c('Azul', [0xFFF2F8FF, 0xFFDDEBFF], 0xFF1F5FA0),
          _o('Oscuro', [0xFF1D1D2B, 0xFF2B2B40], 0xFFFFD36E),
        ],
      ),
      Plantilla(
        nombre: 'Pizarra',
        nombreCorto: 'Pizarra',
        tipo: TipoFondo.pizarra,
        fuenteSugerida: 'A mano',
        marco: false,
        paletas: [
          _o('Verde', [0xFF2F4F3A, 0xFF24402F], 0xFFFFE29A,
              texto: 0xFFF5F5F0, panel: 0x1AFFFFFF),
          _o('Negra', [0xFF2A2A2A, 0xFF1A1A1A], 0xFF9ED8FF,
              texto: 0xFFF5F5F0, panel: 0x1AFFFFFF),
          _o('Azul', [0xFF24364F, 0xFF1B2A3F], 0xFFFFC9DD,
              texto: 0xFFF5F5F0, panel: 0x1AFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Papel madera',
        nombreCorto: 'Kraft',
        tipo: TipoFondo.kraft,
        fuenteSugerida: 'Escolar',
        marco: false,
        paletas: [
          _c('Kraft', [0xFFD2B48C, 0xFFC19A6B], 0xFF7A2E1A,
              texto: 0xFF3A2414, panel: 0x66FFF8EC),
          _c('Claro', [0xFFE6D3B3, 0xFFD8C09A], 0xFF6B3410,
              texto: 0xFF3A2414, panel: 0x66FFF8EC),
          _c('Gris', [0xFFC9C3B6, 0xFFB3AC9E], 0xFF4A4036,
              texto: 0xFF2E2822, panel: 0x66FFFFFF),
          _o('Oscuro', [0xFF9C7A54, 0xFF7E5F3E], 0xFFFFE3A3),
        ],
      ),
      Plantilla(
        nombre: 'Mármol',
        nombreCorto: 'Mármol',
        tipo: TipoFondo.marmol,
        fuenteSugerida: 'Elegante',
        paletas: [
          _c('Blanco', [0xFFFAFAFA, 0xFFEDEDED], 0xFFB08D57),
          _c('Rosa', [0xFFFFF4F4, 0xFFF6E3E3], 0xFFB76E79),
          _c('Verde', [0xFFEEF3EF, 0xFFDCE6DE], 0xFF3E6B53),
          _o('Negro', [0xFF1B1B1B, 0xFF2A2A2A], 0xFFD4AF37, texto: 0xFFF5F5F5),
        ],
      ),
      Plantilla(
        nombre: 'Hojas',
        nombreCorto: 'Hojas',
        tipo: TipoFondo.hojas,
        fuenteSugerida: 'Libro',
        paletas: [
          _c('Verde', [0xFFF4FAF1, 0xFFE3F1DC], 0xFF2E7D32, texto: 0xFF1F3320),
          _c('Otoño', [0xFFFFF6EA, 0xFFFCE3C4], 0xFFC0582B),
          _c('Olivo', [0xFFF5F3E8, 0xFFE4E0C8], 0xFF5D6B2F),
          _c('Eucalipto', [0xFFEEF5F3, 0xFFD5E8E2], 0xFF4F7F74),
          _o('Oscuro', [0xFF12261C, 0xFF1C3A2B], 0xFFA8E6A1, texto: 0xFFF0FFF4),
        ],
      ),
      Plantilla(
        nombre: 'Nubes',
        nombreCorto: 'Nubes',
        tipo: TipoFondo.nubes,
        fuenteSugerida: 'Suave',
        paletas: [
          _c('Celeste', [0xFFBFE6FF, 0xFFEAF7FF], 0xFF1F5B8F, texto: 0xFF12324F),
          _c('Rosa', [0xFFFFD6E5, 0xFFFFF0F5], 0xFFA3325C),
          _c('Dorado', [0xFFFFE3A3, 0xFFFFF7E0], 0xFF8A5A00),
          _c('Lila', [0xFFD9C8FF, 0xFFF3EEFF], 0xFF5B3A8C),
          _o('Tormenta', [0xFF4B5D73, 0xFF8BA0B5], 0xFFFFE9A8,
              texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Cruz de luz',
        nombreCorto: 'Cruz',
        tipo: TipoFondo.cruz,
        fuenteSugerida: 'Antigua',
        paletas: [
          _o('Dorado', [0xFF2B1D0E, 0xFF5A3A12], 0xFFF2C46D, texto: 0xFFFFF6E5),
          _o('Azul', [0xFF0B1D3A, 0xFF1E3A6B], 0xFFF2D27C),
          _o('Rojo', [0xFF3D0A0F, 0xFF7A1424], 0xFFFFD36E),
          _c('Blanco', [0xFFFFFFFF, 0xFFF3EEE6], 0xFFB08D57),
          _c('Celeste', [0xFFEAF6FF, 0xFFC9E4F7], 0xFF1F5B8F),
        ],
      ),
      Plantilla(
        nombre: 'Lunares',
        nombreCorto: 'Lunares',
        tipo: TipoFondo.lunares,
        fuenteSugerida: 'Redonda',
        paletas: [
          _c('Rosa', [0xFFFFE4EC], 0xFFC2185B, panel: 0xCCFFFFFF),
          _c('Celeste', [0xFFE1F2FF], 0xFF1F5FA0, panel: 0xCCFFFFFF),
          _c('Amarillo', [0xFFFFF5CC], 0xFFA06A00, panel: 0xCCFFFFFF),
          _c('Menta', [0xFFDDF7EC], 0xFF1E7A5A, panel: 0xCCFFFFFF),
          _o('Rojo', [0xFFC62828], 0xFFFFF0F0, texto: 0xFFFFFFFF),
          _o('Negro', [0xFF1E1E1E], 0xFFF2C46D),
        ],
      ),
      Plantilla(
        nombre: 'Rayas',
        nombreCorto: 'Rayas',
        tipo: TipoFondo.rayas,
        fuenteSugerida: 'Retro',
        paletas: [
          _c('Rosa', [0xFFFFFFFF, 0xFFFFD6E3], 0xFFC2185B, panel: 0xD9FFFFFF),
          _c('Celeste', [0xFFFFFFFF, 0xFFD6ECFF], 0xFF1F5FA0, panel: 0xD9FFFFFF),
          _c('Menta', [0xFFFFFFFF, 0xFFD2F5E6], 0xFF1E7A5A, panel: 0xD9FFFFFF),
          _c('Amarillo', [0xFFFFFDF2, 0xFFFFEFB0], 0xFFA06A00, panel: 0xD9FFFFFF),
          _c('Marinero', [0xFFFFFFFF, 0xFFCFE0F5], 0xFF1F3A6B, panel: 0xD9FFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Arcoíris de la promesa',
        nombreCorto: 'Arcoíris',
        tipo: TipoFondo.arcoiris,
        fuenteSugerida: 'Suave',
        paletas: [
          _c('Cielo', [0xFFDFF3FF, 0xFFFFFFFF], 0xFF1F5B8F, texto: 0xFF12324F),
          _c('Blanco', [0xFFFFFFFF, 0xFFF7F7F7], 0xFF8E24AA),
          _c('Amanecer', [0xFFFFF1E0, 0xFFFFFFFF], 0xFFC2185B),
          _o('Tormenta', [0xFF37474F, 0xFF607D8B], 0xFFFFE082, texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Paloma de paz',
        nombreCorto: 'Paloma',
        tipo: TipoFondo.paloma,
        fuenteSugerida: 'Antigua',
        paletas: [
          _c('Celeste', [0xFFCFE8FF, 0xFFF2F9FF], 0xFF1F5B8F),
          _c('Dorado', [0xFFFFE9B5, 0xFFFFF9EA], 0xFF8A5A00),
          _c('Rosa', [0xFFFFD9E6, 0xFFFFF5F8], 0xFFA3325C),
          _o('Azul', [0xFF1E3A6B, 0xFF4A78B5], 0xFFFFE9A8),
          _o('Atardecer', [0xFFF6A35B, 0xFFE2537A], 0xFFFFF4D6, texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Biblia abierta',
        nombreCorto: 'Biblia',
        tipo: TipoFondo.biblia,
        fuenteSugerida: 'Libro',
        paletas: [
          _c('Pergamino', [0xFFFFF8EC, 0xFFF1DDBB], 0xFF8B5A2B, texto: 0xFF3B2A20),
          _c('Blanco', [0xFFFFFFFF, 0xFFF3EEE6], 0xFF7E1A2A),
          _o('Noche', [0xFF1B2440, 0xFF0B1026], 0xFFE8C26A),
          _o('Vino', [0xFF4A0E1C, 0xFF2B0710], 0xFFF2C46D),
        ],
      ),
      Plantilla(
        nombre: 'Velas',
        nombreCorto: 'Velas',
        tipo: TipoFondo.velas,
        fuenteSugerida: 'Elegante',
        sombra: true,
        paletas: [
          _o('Cálido', [0xFF2B1A0E, 0xFF120A05], 0xFFFFC46B),
          _o('Vino', [0xFF3A0D1A, 0xFF14040A], 0xFFFFB38A),
          _o('Azul', [0xFF0F1C33, 0xFF060B16], 0xFFFFD98A),
          _c('Crema', [0xFFFFF4E2, 0xFFF3DFC1], 0xFF8A4B14, texto: 0xFF3B2A20),
        ],
      ),
      Plantilla(
        nombre: 'Campo de trigo',
        nombreCorto: 'Trigo',
        tipo: TipoFondo.trigo,
        fuenteSugerida: 'Libro',
        paletas: [
          _c('Dorado', [0xFFFFF8E1, 0xFFFFE9B0], 0xFFB8860B, texto: 0xFF3B2A10),
          _c('Cielo', [0xFFDFF1FF, 0xFFFFF5D6], 0xFFC08A1E),
          _c('Blanco', [0xFFFFFFFF, 0xFFFAF4E6], 0xFFB08D57),
          _o('Atardecer', [0xFF8E4A2B, 0xFFE09A4F], 0xFFFFE08A, texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Sol radiante',
        nombreCorto: 'Sol',
        tipo: TipoFondo.sol,
        fuenteSugerida: 'Fuerte',
        paletas: [
          _c('Amarillo', [0xFFFFF3C4, 0xFFFFFFFF], 0xFFF5A623, texto: 0xFF3A2A00),
          _c('Naranja', [0xFFFFE0C2, 0xFFFFF6EC], 0xFFE65100),
          _c('Celeste', [0xFFBDE3FF, 0xFFF0F9FF], 0xFFFFA000, texto: 0xFF12324F),
          _o('Rojo', [0xFFB71C1C, 0xFF4A0A0A], 0xFFFFD54F),
        ],
      ),
      Plantilla(
        nombre: 'Desierto',
        nombreCorto: 'Desierto',
        tipo: TipoFondo.dunas,
        fuenteSugerida: 'Romana',
        paletas: [
          _c('Atardecer', [0xFFFFD8B0, 0xFFFFB38A], 0xFFC97B3C, texto: 0xFF3B1E10),
          _c('Día', [0xFFBFE3FF, 0xFFFFF3D6], 0xFFD4A15A, texto: 0xFF3B2A10),
          _o('Noche', [0xFF1B2440, 0xFF6B4E7A], 0xFFB892C9, texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Lluvia de bendición',
        nombreCorto: 'Lluvia',
        tipo: TipoFondo.lluvia,
        fuenteSugerida: 'Suave',
        paletas: [
          _o('Gris', [0xFF546E7A, 0xFF37474F], 0xFFB3E5FC),
          _o('Azul', [0xFF1E3A5F, 0xFF0F2038], 0xFF9ED8FF),
          _c('Claro', [0xFFE3EEF5, 0xFFC9DCE8], 0xFF2F5D7C, texto: 0xFF1F3344),
        ],
      ),
      Plantilla(
        nombre: 'Nieve',
        nombreCorto: 'Nieve',
        tipo: TipoFondo.nieve,
        fuenteSugerida: 'Suave',
        paletas: [
          _o('Noche', [0xFF0F2A5C, 0xFF1E4D8C], 0xFFCFE8FF),
          _o('Lila', [0xFF4A3A7A, 0xFF8C7BC4], 0xFFFFE9F5),
          _o('Verde', [0xFF0E3B33, 0xFF1F5D4F], 0xFFFFD36E),
          _o('Rojo', [0xFF7F0000, 0xFFC62828], 0xFFFFE9A8),
        ],
      ),
      Plantilla(
        nombre: 'Mariposas',
        nombreCorto: 'Mariposas',
        tipo: TipoFondo.mariposas,
        fuenteSugerida: 'Bailarina',
        paletas: [
          _c('Primavera', [0xFFF4FFF0, 0xFFE0F5D8], 0xFF7B4FC4),
          _c('Rosa', [0xFFFFF3F7, 0xFFFFE0EB], 0xFFD81B60),
          _c('Celeste', [0xFFF0F8FF, 0xFFDCEEFF], 0xFF1E88E5),
          _o('Noche', [0xFF1F1B2E, 0xFF332A4D], 0xFFFFB74D),
        ],
      ),
      Plantilla(
        nombre: 'Globos',
        nombreCorto: 'Globos',
        tipo: TipoFondo.globos,
        fuenteSugerida: 'Divertida',
        paletas: [
          _c('Cielo', [0xFFCDEBFF, 0xFFF3FAFF], 0xFF1F5FA0),
          _c('Rosa', [0xFFFFE0EC, 0xFFFFF7FA], 0xFFC2185B),
          _c('Amarillo', [0xFFFFF3C4, 0xFFFFFCEF], 0xFFC0582B),
          _o('Atardecer', [0xFF6A3093, 0xFFFF9A62], 0xFFFFF2C2, texto: 0xFFFFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Galaxia',
        nombreCorto: 'Galaxia',
        tipo: TipoFondo.galaxia,
        fuenteSugerida: 'Romana',
        sombra: true,
        paletas: [
          _o('Violeta', [0xFF0B0620, 0xFF1A0B3D], 0xFFE59CFF),
          _o('Azul', [0xFF020617, 0xFF0B1E4A], 0xFF7FD3F5),
          _o('Rosa', [0xFF1A0612, 0xFF3D0B2A], 0xFFFF9EC7),
          _o('Verde', [0xFF02140F, 0xFF0B3328], 0xFF8CF5C6),
        ],
      ),
      Plantilla(
        nombre: 'Cuadrillé',
        nombreCorto: 'Cuadrillé',
        tipo: TipoFondo.cuadrille,
        fuenteSugerida: 'Escolar',
        paletas: [
          _c('Rojo', [0xFFFFFFFF], 0xFFD32F2F, panel: 0xE6FFFFFF),
          _c('Azul', [0xFFFFFFFF], 0xFF1E5AA8, panel: 0xE6FFFFFF),
          _c('Verde', [0xFFFFFFFF], 0xFF2E7D32, panel: 0xE6FFFFFF),
          _c('Rosa', [0xFFFFFFFF], 0xFFE91E63, panel: 0xE6FFFFFF),
          _c('Amarillo', [0xFFFFFFFF], 0xFFE69500, panel: 0xE6FFFFFF),
        ],
      ),
      Plantilla(
        nombre: 'Ondas',
        nombreCorto: 'Ondas',
        tipo: TipoFondo.ondas,
        fuenteSugerida: 'Retro',
        paletas: [
          _o('Turquesa', [0xFF00897B, 0xFF26A69A], 0xFFFFF2C2, texto: 0xFFFFFFFF),
          _o('Violeta', [0xFF5E35B1, 0xFF8E24AA], 0xFFFFE9A8, texto: 0xFFFFFFFF),
          _c('Arena', [0xFFFFF4E0, 0xFFFFE6C2], 0xFFC0582B),
          _c('Menta', [0xFFE8FFF6, 0xFFC9F2E3], 0xFF1E7A5A),
        ],
      ),
      Plantilla(
        nombre: 'Lucecitas',
        nombreCorto: 'Lucecitas',
        tipo: TipoFondo.guirnalda,
        fuenteSugerida: 'Ternura',
        paletas: [
          _o('Noche', [0xFF14182E, 0xFF262B4F], 0xFFFFD54F),
          _o('Vino', [0xFF2B0A1E, 0xFF4A1230], 0xFFFFB38A),
          _o('Verde', [0xFF0D2A22, 0xFF16423A], 0xFFFFE082),
          _c('Crema', [0xFFFFF8EC, 0xFFFFEBD1], 0xFFC0392B, texto: 0xFF3B2A20),
        ],
      ),
      Plantilla(
        nombre: 'Carta de amor de Dios',
        nombreCorto: 'Carta',
        tipo: TipoFondo.carta,
        fuenteSugerida: 'A mano',
        marco: false,
        paletas: [
          _c('Papel', [0xFFFFF8EC], 0xFFC62828, texto: 0xFF2B2B4A),
          _c('Celeste', [0xFFF1F7FF], 0xFF1565C0, texto: 0xFF1F2A44),
          _c('Antiguo', [0xFFF3E6C9], 0xFF8B4513, texto: 0xFF3B2A20),
          _c('Rosa', [0xFFFFF0F3], 0xFFC2185B),
        ],
      ),
      Plantilla(
        nombre: 'Pergamino',
        nombreCorto: 'Pergamino',
        tipo: TipoFondo.pergamino,
        fuenteSugerida: 'Antigua',
        marco: false,
        paletas: [
          _c('Clásico', [0xFFFBF0D9, 0xFFC9A66B], 0xFF7A4A24, texto: 0xFF3B2A20),
          _c('Viejo', [0xFFF0DDB5, 0xFFA87B45], 0xFF6B3410, texto: 0xFF2E1F12),
          _c('Claro', [0xFFFFF9EC, 0xFFD9B98A], 0xFF8E2442),
        ],
      ),
      Plantilla(
        nombre: 'Foto instantánea',
        nombreCorto: 'Polaroid',
        tipo: TipoFondo.polaroid,
        fuenteSugerida: 'A mano',
        marco: false,
        paletas: [
          _c('Madera', [0xFFB98A55, 0xFF8B5A2B], 0xFF8E2442, panel: 0xFFF7F2EA),
          _c('Rosa', [0xFFF8BBD0, 0xFFF48FB1], 0xFFC2185B, panel: 0xFFF7F2EA),
          _c('Celeste', [0xFFB3E5FC, 0xFF81D4FA], 0xFF1565C0, panel: 0xFFF7F2EA),
          _c('Verde', [0xFFC8E6C9, 0xFFA5D6A7], 0xFF2E7D32, panel: 0xFFF7F2EA),
          _c('Oscuro', [0xFF455A64, 0xFF263238], 0xFF37474F, panel: 0xFFF7F2EA),
        ],
      ),
      Plantilla(
        nombre: 'Corona de flores',
        nombreCorto: 'Corona',
        tipo: TipoFondo.corona,
        fuenteSugerida: 'Elegante',
        marco: false,
        paletas: [
          _c('Rosas', [0xFFFFFBF7, 0xFFFFF1EC], 0xFFD6336C),
          _c('Lavanda', [0xFFFBF9FF, 0xFFF1EBFF], 0xFF7B4FC4),
          _c('Amarillo', [0xFFFFFDF2, 0xFFFFF6D6], 0xFFE08A00),
          _o('Verde', [0xFF1C3A2B, 0xFF12261C], 0xFFF4A6C8, texto: 0xFFF0FFF4),
        ],
      ),
      Plantilla(
        nombre: 'Laurel',
        nombreCorto: 'Laurel',
        tipo: TipoFondo.laurel,
        fuenteSugerida: 'Romana',
        paletas: [
          _c('Dorado', [0xFFFFFBF0, 0xFFFFF1D0], 0xFFB08D57),
          _c('Verde', [0xFFF4FAF1, 0xFFE3F1DC], 0xFF4E7D3A),
          _o('Noche', [0xFF0F1C2E, 0xFF1B2F4A], 0xFFE8C26A),
          _o('Vino', [0xFF3D0A0F, 0xFF5E1220], 0xFFE8C26A),
        ],
      ),
      Plantilla(
        nombre: 'Abstracto',
        nombreCorto: 'Abstracto',
        tipo: TipoFondo.abstracto,
        fuenteSugerida: 'Fuerte',
        paletas: [
          _c('Crema', [0xFFFFF8EC], 0xFFE4572E),
          _c('Blanco', [0xFFFFFFFF], 0xFF3D5A80),
          _c('Rosa', [0xFFFFEEF3], 0xFF7B2CBF),
          _o('Negro', [0xFF1E1E1E], 0xFFFFC93C),
        ],
      ),
      Plantilla(
        nombre: 'Pared de ladrillos',
        nombreCorto: 'Ladrillos',
        tipo: TipoFondo.ladrillos,
        fuenteSugerida: 'Fuerte',
        marco: false,
        sombra: true,
        paletas: [
          _o('Rojo', [0xFFA0432F, 0xFFD9CFC1], 0xFFFFE3A3,
              texto: 0xFFFFFFFF, panel: 0x8C000000),
          _c('Blanco', [0xFFF2EEE8, 0xFFC9C1B6], 0xFF8E2442, panel: 0xD9FFFFFF),
          _o('Gris', [0xFF6D6A66, 0xFF3E3C3A], 0xFFFFD36E,
              texto: 0xFFFFFFFF, panel: 0x8C000000),
        ],
      ),
      Plantilla(
        nombre: 'Tulipanes',
        nombreCorto: 'Tulipanes',
        tipo: TipoFondo.tulipanes,
        fuenteSugerida: 'Ternura',
        paletas: [
          _c('Primavera', [0xFFEAF6FF, 0xFFFFFFFF], 0xFFE53935),
          _c('Rosa', [0xFFFFF0F5, 0xFFFFFFFF], 0xFFD81B60),
          _c('Lila', [0xFFF5F0FF, 0xFFFFFFFF], 0xFF8E24AA),
          _c('Amarillo', [0xFFFFFBE6, 0xFFFFFFFF], 0xFFF57C00),
        ],
      ),
      Plantilla(
        nombre: 'Faro de luz',
        nombreCorto: 'Faro',
        tipo: TipoFondo.faro,
        fuenteSugerida: 'Romana',
        sombra: true,
        paletas: [
          _o('Atardecer', [0xFF2B2F5C, 0xFFF28B6B], 0xFF5FA8D3, texto: 0xFFFFFFFF),
          _o('Noche', [0xFF050B1F, 0xFF14284B], 0xFF7FB3E0),
          _o('Tormenta', [0xFF263238, 0xFF546E7A], 0xFF90CAF9),
          _c('Día', [0xFFBDE3FF, 0xFFEAF6FF], 0xFF1F5FA0, texto: 0xFF12324F),
        ],
      ),
      Plantilla(
        nombre: 'Tu foto',
        nombreCorto: 'Tu foto',
        tipo: TipoFondo.foto,
        sombra: true,
        paletas: [
          _o('Oscuro', [0x8C000000], 0xFFF2C46D, texto: 0xFFFFFFFF),
          _o('Suave', [0x4D000000], 0xFFFFFFFF, texto: 0xFFFFFFFF),
          _c('Claro', [0x99FFFFFF], 0xFF8E2442, panel: 0x80FFFFFF),
          _o('Cálido', [0x8C3B1E0A], 0xFFFFD36E, texto: 0xFFFFF6E5),
          _o('Azul', [0x8C0B1D3A], 0xFF9ED8FF, texto: 0xFFFFFFFF),
          _o('Rosa', [0x80C2185B], 0xFFFFF0F5, texto: 0xFFFFFFFF),
        ],
      ),
    ];
