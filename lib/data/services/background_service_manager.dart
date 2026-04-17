import 'dart:ui';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logging/logging.dart';

class BackgroundServiceManager {
  static final Logger _logger = Logger('BackgroundServiceManager');

  static final FlutterBackgroundService _service = FlutterBackgroundService();
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    await _initializeNotifications();

    await _service.configure(
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: _onStart,
        onBackground: _onIosBackground,
      ),
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: 'voice_assistant_channel',
        foregroundServiceNotificationId: 888,
        initialNotificationTitle: 'MyVoice',
        initialNotificationContent: 'Voice assistant is active',
        foregroundServiceTypes: [AndroidForegroundType.microphone],
      ),
    );

    _isInitialized = true;
    _logger.info('Background service initialized');
  }

  static Future<void> _initializeNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      'ic_bg_service_small',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(initSettings);
  }

  @pragma('vm:entry-point')
  static Future<bool> _onIosBackground(ServiceInstance service) async {
    return true;
  }

  @pragma('vm:entry-point')
  static void _onStart(ServiceInstance service) async {
    _logger.info('Background service callback triggered');

    service.on('stopService').listen((event) {
      service.stopSelf();
    });
  }

  static Future<void> startService() async {
    if (!_isInitialized) await initialize();

    final isRunning = await _service.isRunning();
    if (!isRunning) {
      await _service.startService();
      _logger.info('Background service started');
    }
  }

  static Future<void> stopService() async {
    final isRunning = await _service.isRunning();
    if (isRunning) {
      _service.invoke('stopService');
      _logger.info('Background service stopped');
    }
  }

  static Future<bool> isRunning() async {
    return await _service.isRunning();
  }
}
