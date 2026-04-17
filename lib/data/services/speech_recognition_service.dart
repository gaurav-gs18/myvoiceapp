import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:logging/logging.dart';

enum SpeechRecognitionStatus {
  initialized,
  listening,
  processing,
  unavailable,
  error,
}

class SpeechRecognitionService {
  static final Logger _logger = Logger('SpeechRecognitionService');

  final SpeechToText _speechToText = SpeechToText();
  final StreamController<String> _recognizedTextController =
      StreamController<String>.broadcast();
  final StreamController<SpeechRecognitionStatus> _statusController =
      StreamController<SpeechRecognitionStatus>.broadcast();

  bool _isInitialized = false;
  bool _isListening = false;
  String _lastWords = '';

  Stream<String> get recognizedTextStream => _recognizedTextController.stream;
  Stream<SpeechRecognitionStatus> get statusStream => _statusController.stream;
  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      _statusController.add(SpeechRecognitionStatus.initialized);

      final hasPermission = await _speechToText.initialize(
        onError: (error) {
          _logger.severe('Speech recognition error: ${error.errorMsg}');
          _statusController.add(SpeechRecognitionStatus.error);
          _stopListening();
        },
        onStatus: (status) {
          _logger.info('Speech status: $status');
          if (status == 'done' || status == 'notListening') {
            if (_isListening) {
              _restartListening();
            }
          }
        },
      );

      _isInitialized = hasPermission;

      if (hasPermission) {
        _logger.info('Speech recognition initialized successfully');
        await _loadLocales();
      } else {
        _logger.warning('Speech recognition not available');
        _statusController.add(SpeechRecognitionStatus.unavailable);
      }

      return hasPermission;
    } catch (e) {
      _logger.severe('Failed to initialize speech recognition: $e');
      _statusController.add(SpeechRecognitionStatus.error);
      return false;
    }
  }

  Future<void> _loadLocales() async {
    try {
      final locales = await _speechToText.locales();
      _logger.info('Available locales: ${locales.length}');
    } catch (e) {
      _logger.warning('Could not load locales: $e');
    }
  }

  Future<void> startListening({
    String? localeId,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        _logger.severe('Cannot start listening - not initialized');
        return;
      }
    }

    if (_isListening) return;

    try {
      _isListening = true;
      _statusController.add(SpeechRecognitionStatus.listening);
      _lastWords = '';

      await _speechToText.listen(
        onResult: _onSpeechResult,
        listenFor: listenFor,
        pauseFor: pauseFor,
        localeId: localeId,
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.confirmation,
      );

      _logger.info('Started listening for voice commands');
    } catch (e) {
      _logger.severe('Failed to start listening: $e');
      _isListening = false;
      _statusController.add(SpeechRecognitionStatus.error);
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    _lastWords = result.recognizedWords;
    _recognizedTextController.add(_lastWords);

    if (result.finalResult) {
      _logger.info('Final recognized text: $_lastWords');
      _statusController.add(SpeechRecognitionStatus.processing);
    }
  }

  Future<void> _restartListening() async {
    if (_isListening && _isInitialized) {
      try {
        await _speechToText.listen(
          onResult: _onSpeechResult,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.confirmation,
        );
      } catch (e) {
        _logger.severe('Failed to restart listening: $e');
      }
    }
  }

  Future<void> stopListening() async {
    await _stopListening();
  }

  Future<void> _stopListening() async {
    if (!_isListening) return;

    try {
      await _speechToText.stop();
      _isListening = false;
      _logger.info('Stopped listening');
    } catch (e) {
      _logger.severe('Error stopping listening: $e');
    }
  }

  Future<void> cancelListening() async {
    try {
      await _speechToText.cancel();
      _isListening = false;
      _lastWords = '';
      _logger.info('Cancelled listening');
    } catch (e) {
      _logger.severe('Error cancelling listening: $e');
    }
  }

  Future<List<LocaleName>> getAvailableLocales() async {
    return await _speechToText.locales();
  }

  Future<void> dispose() async {
    await cancelListening();
    await _recognizedTextController.close();
    await _statusController.close();
  }
}
