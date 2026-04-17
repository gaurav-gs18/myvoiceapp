import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:logging/logging.dart';

import 'core/logging/app_logger.dart';
import 'data/services/tts_service.dart';
import 'presentation/bloc/voice_assistant_bloc.dart';
import 'presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.initialize();
  Logger('main').info('Starting MyVoice App');

  await _requestPermissions();
  await TtsService.initialize();

  runApp(const MyVoiceApp());
}

Future<void> _requestPermissions() async {
  final permissions = [
    Permission.microphone,
    Permission.phone,
    Permission.notification,
    Permission.ignoreBatteryOptimizations,
  ];

  for (final permission in permissions) {
    final status = await permission.status;
    if (!status.isGranted) {
      await permission.request();
    }
  }
}

class MyVoiceApp extends StatelessWidget {
  const MyVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VoiceAssistantBloc(),
      child: MaterialApp(
        title: 'MyVoice Assistant',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}
