import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Efectos de sonido de la cajita. Se pueden apagar.
class Sonidos {
  static bool activo = true;
  static final Map<String, AudioPlayer> _reproductores = {};

  static Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      activo = p.getBool('sonido_activo') ?? true;
    } catch (_) {}
  }

  static Future<void> alternar() async {
    activo = !activo;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('sonido_activo', activo);
    } catch (_) {}
  }

  static Future<void> tocar(String nombre) async {
    if (!activo) return;
    try {
      final r = _reproductores[nombre] ?? await _crear(nombre);
      await r.stop();
      await r.resume();
    } catch (_) {}
  }

  static Future<AudioPlayer> _crear(String nombre) async {
    final r = AudioPlayer();
    _reproductores[nombre] = r;
    // Que no corte la música que esté escuchando la persona.
    await r.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          audioFocus: AndroidAudioFocus.none,
          usageType: AndroidUsageType.assistanceSonification,
          contentType: AndroidContentType.sonification,
        ),
      ),
    );
    await r.setReleaseMode(ReleaseMode.stop);
    await r.setVolume(0.8);
    await r.setSource(AssetSource('sonidos/$nombre.wav'));
    return r;
  }
}
