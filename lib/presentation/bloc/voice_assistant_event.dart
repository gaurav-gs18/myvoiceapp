import 'package:equatable/equatable.dart';
import '../../../domain/models/voice_command.dart';

abstract class VoiceAssistantEvent extends Equatable {
  const VoiceAssistantEvent();

  @override
  List<Object?> get props => [];
}

class InitializeVoiceAssistant extends VoiceAssistantEvent {}

class StartListening extends VoiceAssistantEvent {}

class StopListening extends VoiceAssistantEvent {}

class SpeechResultReceived extends VoiceAssistantEvent {
  final String text;

  const SpeechResultReceived(this.text);

  @override
  List<Object?> get props => [text];
}

class CommandExecuted extends VoiceAssistantEvent {
  final CommandResult result;

  const CommandExecuted(this.result);

  @override
  List<Object?> get props => [result];
}

class ToggleService extends VoiceAssistantEvent {}

class UpdateListeningState extends VoiceAssistantEvent {
  final bool isListening;

  const UpdateListeningState(this.isListening);

  @override
  List<Object?> get props => [isListening];
}

class ErrorOccurred extends VoiceAssistantEvent {
  final String message;

  const ErrorOccurred(this.message);

  @override
  List<Object?> get props => [message];
}

class PlayRecentQuery extends VoiceAssistantEvent {
  final VoiceCommand command;

  const PlayRecentQuery(this.command);

  @override
  List<Object?> get props => [command];
}

class ResetCommand extends VoiceAssistantEvent {}
