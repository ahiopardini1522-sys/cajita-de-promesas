import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Colores de la app para el modo claro y el oscuro.
///
/// Uso: en cada `build`, llamar a `T.mirar(context)` para que la pantalla
/// se redibuje cuando cambia el modo, y usar `T.fondo`, `T.texto`, etc.
class T {
  /// Lo actualiza la app cada vez que cambia el tema.
  static bool oscuro = false;

  /// Automático (como el celular), claro u oscuro.
  static final modo = ValueNotifier<ThemeMode>(ThemeMode.system);

  static Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      modo.value = ThemeMode.values[
          (p.getInt('tema_modo') ?? 0).clamp(0, ThemeMode.values.length - 1)];
    } catch (_) {}
  }

  /// Pasa al siguiente: automático → claro → oscuro → automático.
  static Future<void> siguienteModo() async {
    modo.value = switch (modo.value) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    try {
      final p = await SharedPreferences.getInstance();
      await p.setInt('tema_modo', modo.value.index);
    } catch (_) {}
  }

  static String get nombreModo => switch (modo.value) {
        ThemeMode.system => 'Modo automático (como el celular)',
        ThemeMode.light => 'Modo claro',
        ThemeMode.dark => 'Modo oscuro',
      };

  static IconData get iconoModo => switch (modo.value) {
        ThemeMode.system => Icons.brightness_auto_rounded,
        ThemeMode.light => Icons.light_mode_rounded,
        ThemeMode.dark => Icons.dark_mode_rounded,
      };

  /// Hace que el widget se redibuje cuando cambia el tema.
  static void mirar(BuildContext context) {
    Theme.of(context);
  }

  static Color _c(int claro, int noche) => Color(oscuro ? noche : claro);

  /// Fondo de las pantallas.
  static Color get fondo => _c(0xFFFFF6EA, 0xFF1C1512);

  /// Segundo color del degradado de la pantalla de la cajita.
  static Color get fondo2 => _c(0xFFF3D3B8, 0xFF3A2620);

  /// Fondo de las hojas que suben desde abajo.
  static Color get hoja => _c(0xFFFFFBF5, 0xFF241B17);

  /// Paneles y botones claros.
  static Color get panel => _c(0xFFFFFFFF, 0xFF2E231E);

  /// Fondito de las opciones del editor.
  static Color get crema => _c(0xFFFFF8EC, 0xFF3A2D27);

  /// Texto principal.
  static Color get texto => _c(0xFF3B2A20, 0xFFF3E6DA);

  /// Texto secundario.
  static Color get suave => _c(0xFF8A5A44, 0xFFC9A891);

  /// Títulos, íconos y lo elegido.
  static Color get acento => _c(0xFF7E1A2A, 0xFFF29AA8);

  /// Fondo de los botones principales.
  static Color get boton => _c(0xFF7E1A2A, 0xFFB8384C);

  /// Corazón de favoritas.
  static Color get corazon => _c(0xFFB83242, 0xFFFF7A8E);

  /// Bordes finos.
  static Color get borde => _c(0x33000000, 0x40FFFFFF);

  /// La rayita para arrastrar las hojas.
  static Color get manija => _c(0x42000000, 0x52FFFFFF);
}
