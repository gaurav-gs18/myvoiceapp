import 'package:equatable/equatable.dart';
import '../../../domain/models/voice_command.dart';

enum VoiceAssistantStateStatus {
  initial,
  initializing,
  ready,
  listening,
  processing,
  executing,
  awaitingConfirmation,
  error,
}

class VoiceAssistantState extends Equatable {
  final VoiceAssistantStateStatus status;
  final bool isInitialized;
  final bool isListening;
  final bool isBackgroundServiceEnabled;
  final String recognizedText;
  final VoiceCommand? parsedCommand;
  final CommandResult? lastResult;
  final String? errorMessage;
  final List<VoiceCommand> commandHistory;
  final String? confirmationQuestion;
  final VoiceCommand? pendingCommand;
  final List<VoiceCommand> recentMusicQueries;

  const VoiceAssistantState({
    this.status = VoiceAssistantStateStatus.initial,
    this.isInitialized = false,
    this.isListening = false,
    this.isBackgroundServiceEnabled = false,
    this.recognizedText = '',
    this.parsedCommand,
    this.lastResult,
    this.errorMessage,
    this.commandHistory = const [],
    this.confirmationQuestion,
    this.pendingCommand,
    this.recentMusicQueries = const [],
  });

  VoiceAssistantState copyWith({
    VoiceAssistantStateStatus? status,
    bool? isInitialized,
    bool? isListening,
    bool? isBackgroundServiceEnabled,
    String? recognizedText,
    VoiceCommand? parsedCommand,
    CommandResult? lastResult,
    String? errorMessage,
    List<VoiceCommand>? commandHistory,
    String? confirmationQuestion,
    VoiceCommand? pendingCommand,
    List<VoiceCommand>? recentMusicQueries,
  }) {
    return VoiceAssistantState(
      status: status ?? this.status,
      isInitialized: isInitialized ?? this.isInitialized,
      isListening: isListening ?? this.isListening,
      isBackgroundServiceEnabled:
          isBackgroundServiceEnabled ?? this.isBackgroundServiceEnabled,
      recognizedText: recognizedText ?? this.recognizedText,
      parsedCommand: parsedCommand ?? this.parsedCommand,
      lastResult: lastResult ?? this.lastResult,
      errorMessage: errorMessage ?? this.errorMessage,
      commandHistory: commandHistory ?? this.commandHistory,
      confirmationQuestion: confirmationQuestion ?? this.confirmationQuestion,
      pendingCommand: pendingCommand ?? this.pendingCommand,
      recentMusicQueries: recentMusicQueries ?? this.recentMusicQueries,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isInitialized,
    isListening,
    isBackgroundServiceEnabled,
    recognizedText,
    parsedCommand,
    lastResult,
    errorMessage,
    commandHistory,
    confirmationQuestion,
    pendingCommand,
    recentMusicQueries,
  ];
}
