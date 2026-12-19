import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final FlutterTts _tts = FlutterTts();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    await _tts.setLanguage('zh-CN');
    await _tts.setPitch(1.0);
    _initialized = true;
  }

  static Future<void> speak(String text, {double rate = 0.45}) async {
    await init();
    await _tts.stop();
    await _tts.setSpeechRate(rate);
    await _tts.speak(text);
  }
}
