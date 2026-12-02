import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Recordatorio diario (la parte de Android está en PromesaWidget.kt y
/// Recordatorio.kt).
class RecordatorioDiario {
  static const _canal = MethodChannel('cajita/recordatorio');

  static Future<({bool activo, int hora, int minuto})> estado() async {
    final p = await SharedPreferences.getInstance();
    return (
      activo: p.getBool('rec_activo') ?? false,
      hora: p.getInt('rec_hora') ?? 8,
      minuto: p.getInt('rec_minuto') ?? 0,
    );
  }

  static Future<void> activar(int hora, int minuto) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('rec_activo', true);
    await p.setInt('rec_hora', hora);
    await p.setInt('rec_minuto', minuto);
    try {
      await _canal.invokeMethod('pedirPermiso');
      await _canal.invokeMethod('programar', {'hora': hora, 'minuto': minuto});
    } catch (_) {}
  }

  static Future<void> desactivar() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('rec_activo', false);
    try {
      await _canal.invokeMethod('cancelar');
    } catch (_) {}
  }

  /// Al abrir la app se vuelve a programar, por si se borró la alarma.
  static Future<void> rearmar() async {
    final e = await estado();
    if (!e.activo) return;
    try {
      await _canal.invokeMethod('programar', {'hora': e.hora, 'minuto': e.minuto});
    } catch (_) {}
  }

  static Future<void> probar() async {
    try {
      await _canal.invokeMethod('pedirPermiso');
      await _canal.invokeMethod('probar');
    } catch (_) {}
  }
}
