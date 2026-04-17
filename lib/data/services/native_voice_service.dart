import 'dart:async';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';

class NativeVoiceService {
  static final Logger _logger = Logger('NativeVoiceService');

  static const _channel = MethodChannel('com.myvoiceapp/voice_service');
  static const _eventChannel = EventChannel('com.myvoiceapp/voice_events');

  static Stream<String>? _voiceStream;
  static StreamSubscription? _subscription;

  static Stream<String> get voiceEvents {
    _voiceStream ??= _eventChannel.receiveBroadcastStream().map(
      (event) => event.toString(),
    );
    return _voiceStream!;
  }

  static Future<bool> initialize() async {
    try {
      await _channel.invokeMethod('initialize');
      _logger.info('Native voice service initialized');
      return true;
    } catch (e) {
      _logger.severe('Failed to initialize native voice service: $e');
      return false;
    }
  }

  static Future<void> startListening() async {
    try {
      await _channel.invokeMethod('startListening');
      _logger.info('Started native listening');
    } catch (e) {
      _logger.severe('Failed to start native listening: $e');
    }
  }

  static Future<void> stopListening() async {
    try {
      await _channel.invokeMethod('stopListening');
      _logger.info('Stopped native listening');
    } catch (e) {
      _logger.severe('Failed to stop native listening: $e');
    }
  }

  static Future<bool> isServiceRunning() async {
    try {
      final result = await _channel.invokeMethod<bool>('isRunning');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  static void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}
