import 'package:speech_to_text/speech_to_text.dart';

class ServicioVoz {
  final SpeechToText _stt = SpeechToText();
  bool _iniciado = false;
  String? _localeId;

  Future<bool> iniciar({void Function(String)? onError}) async {
    if (_iniciado) return true;
    _iniciado = await _stt.initialize(
      onError: (e) => onError?.call(e.errorMsg),
    );
    if (_iniciado) {
      final locales = await _stt.locales();
      String norm(String s) => s.replaceAll('-', '_');
      final co = locales.where((l) => norm(l.localeId) == 'es_CO');
      final es = locales.where((l) => norm(l.localeId).startsWith('es'));
      _localeId = co.isNotEmpty
          ? co.first.localeId
          : (es.isNotEmpty ? es.first.localeId : null);
    }
    return _iniciado;
  }

  bool get escuchando => _stt.isListening;

  Future<void> escuchar({
    required void Function(String texto, bool finalizado) onResultado,
  }) async {
    await _stt.listen(
      localeId: _localeId,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 4),
      onResult: (r) => onResultado(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.dictation,
      ),
    );
  }

  Future<void> detener() => _stt.stop();
}