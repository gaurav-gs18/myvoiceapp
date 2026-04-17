import 'package:equatable/equatable.dart';

enum CommandType { openApp, makeCall, launchScreen, playMusic, unknown }

class VoiceCommand extends Equatable {
  final String rawText;
  final CommandType type;
  final String? target;
  final Map<String, dynamic>? parameters;
  final double confidence;

  const VoiceCommand({
    required this.rawText,
    required this.type,
    this.target,
    this.parameters,
    this.confidence = 0.0,
  });

  @override
  List<Object?> get props => [rawText, type, target, parameters, confidence];

  VoiceCommand copyWith({
    String? rawText,
    CommandType? type,
    String? target,
    Map<String, dynamic>? parameters,
    double? confidence,
  }) {
    return VoiceCommand(
      rawText: rawText ?? this.rawText,
      type: type ?? this.type,
      target: target ?? this.target,
      parameters: parameters ?? this.parameters,
      confidence: confidence ?? this.confidence,
    );
  }
}

class CommandResult extends Equatable {
  final bool success;
  final String message;
  final String? errorCode;
  final dynamic data;

  const CommandResult({
    required this.success,
    required this.message,
    this.errorCode,
    this.data,
  });

  @override
  List<Object?> get props => [success, message, errorCode, data];
}

class AppInfo extends Equatable {
  final String packageName;
  final String appName;
  final String? deepLink;

  const AppInfo({
    required this.packageName,
    required this.appName,
    this.deepLink,
  });

  @override
  List<Object?> get props => [packageName, appName, deepLink];
}
