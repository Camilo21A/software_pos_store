import 'package:flutter_tts/flutter_tts.dart';

class ServicioTts {
  final FlutterTts _tts = FlutterTts();
  bool _listo = false;

  // Estos tres valores se conectarán a la configuración (RF-16)
  bool activo = true;
  double velocidad = 0.5; // 0.0 a 1.0
  double volumen = 1.0;   // 0.0 a 1.0

  Future<void> _preparar() async {
    if (_listo) return;
    try {
      await _tts.setLanguage('es-CO');
    } catch (_) {
      await _tts.setLanguage('es-ES');
    }
    await _tts.awaitSpeakCompletion(true);
    _listo = true;
  }

  Future<void> hablar(String texto) async {
    if (!activo || texto.trim().isEmpty) return;
    try {
      await _preparar();
      await _tts.setSpeechRate(velocidad);
      await _tts.setVolume(volumen);
      await _tts.stop();
      await _tts.speak(texto);
    } catch (_) {
      // Si el celular no tiene voz, la venta sigue funcionando sin sonido
    }
  }

  Future<void> detener() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}