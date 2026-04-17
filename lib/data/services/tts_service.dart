import 'package:flutter_tts/flutter_tts.dart';
import 'package:logging/logging.dart';

class TtsService {
  static final Logger _logger = Logger('TtsService');

  static final FlutterTts _tts = FlutterTts();
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    _isInitialized = true;
    _logger.info('TTS initialized');
  }

  static Future<void> speak(String text) async {
    await initialize();
    await _tts.speak(text);
  }

  static Future<void> stop() async {
    await _tts.stop();
  }

  static Future<void> setSpeed(double speed) async {
    await _tts.setSpeechRate(speed);
  }
}
