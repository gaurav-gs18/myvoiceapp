import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import '../../data/services/speech_recognition_service.dart';
import '../../data/services/command_parser.dart';
import '../../data/services/command_executor.dart';
import '../../data/services/background_service_manager.dart';
import '../../data/services/tts_service.dart';
import '../../domain/models/voice_command.dart';
import 'voice_assistant_event.dart';
import 'voice_assistant_state.dart';

class VoiceAssistantBloc
    extends Bloc<VoiceAssistantEvent, VoiceAssistantState> {
  static final Logger _logger = Logger('VoiceAssistantBloc');

  final SpeechRecognitionService _speechService;
  final CommandParser _commandParser;
  final CommandExecutor _commandExecutor;

  StreamSubscription<String>? _speechSubscription;

  VoiceAssistantBloc({
    SpeechRecognitionService? speechService,
    CommandParser? commandParser,
    CommandExecutor? commandExecutor,
  }) : _speechService = speechService ?? SpeechRecognitionService(),
       _commandParser = commandParser ?? CommandParser(),
       _commandExecutor = commandExecutor ?? CommandExecutor(),
       super(const VoiceAssistantState()) {
    on<InitializeVoiceAssistant>(_onInitialize);
    on<StartListening>(_onStartListening);
    on<StopListening>(_onStopListening);
    on<SpeechResultReceived>(_onSpeechResultReceived);
    on<CommandExecuted>(_onCommandExecuted);
    on<ToggleService>(_onToggleService);
    on<UpdateListeningState>(_onUpdateListeningState);
    on<ErrorOccurred>(_onErrorOccurred);
    on<PlayRecentQuery>(_onPlayRecentQuery);
    on<ResetCommand>(_onResetCommand);
  }

  Future<void> _onInitialize(
    InitializeVoiceAssistant event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    emit(state.copyWith(status: VoiceAssistantStateStatus.initializing));

    try {
      final success = await _speechService.initialize();

      if (success) {
        _setupSpeechStreamListener();

        emit(
          state.copyWith(
            status: VoiceAssistantStateStatus.ready,
            isInitialized: true,
          ),
        );

        _logger.info('Voice assistant initialized successfully');
      } else {
        emit(
          state.copyWith(
            status: VoiceAssistantStateStatus.error,
            errorMessage: 'Failed to initialize speech recognition',
          ),
        );
      }
    } catch (e) {
      _logger.severe('Initialization error: $e');
      emit(
        state.copyWith(
          status: VoiceAssistantStateStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _setupSpeechStreamListener() {
    _speechSubscription?.cancel();
    _speechSubscription = _speechService.recognizedTextStream.listen(
      (text) {
        add(SpeechResultReceived(text));
      },
      onError: (error) {
        _logger.severe('Speech stream error: $error');
        add(ErrorOccurred(error.toString()));
      },
    );
  }

  Future<void> _onStartListening(
    StartListening event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    if (!state.isInitialized) {
      add(InitializeVoiceAssistant());
      return;
    }

    emit(
      state.copyWith(
        status: VoiceAssistantStateStatus.listening,
        isListening: true,
        recognizedText: '',
      ),
    );

    await _speechService.startListening();
    _logger.info('Started listening');
  }

  Future<void> _onStopListening(
    StopListening event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    await _speechService.stopListening();

    emit(
      state.copyWith(
        status: VoiceAssistantStateStatus.ready,
        isListening: false,
      ),
    );

    _logger.info('Stopped listening');
  }

  Future<void> _onSpeechResultReceived(
    SpeechResultReceived event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    final text = event.text;

    if (text.isEmpty) return;

    emit(
      state.copyWith(
        recognizedText: text,
        status: VoiceAssistantStateStatus.processing,
      ),
    );

    if (state.status == VoiceAssistantStateStatus.awaitingConfirmation) {
      await _handleConfirmation(text, emit);
      return;
    }

    final command = _commandParser.parseCommand(text);

    if (command == null) {
      return;
    }

    if (command.type == CommandType.playMusic) {
      final songName = command.parameters?['songName'] ?? command.target;

      if (songName == null || songName.isEmpty || songName == 'youtube') {
        await TtsService.speak('Opening YouTube');

        final result = await _commandExecutor.execute(command);
        add(CommandExecuted(result));
        return;
      }

      _logger.info('Playing: $songName');

      final result = await _commandExecutor.execute(command);
      add(CommandExecuted(result));
      return;
    }

    if (command.type == CommandType.unknown) {
      emit(
        state.copyWith(
          status: VoiceAssistantStateStatus.listening,
          recognizedText: text,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        parsedCommand: command,
        status: VoiceAssistantStateStatus.executing,
      ),
    );

    _logger.info('Parsed command: ${command.type} - ${command.target}');

    final result = await _commandExecutor.execute(command);

    add(CommandExecuted(result));
  }

  Future<void> _handleConfirmation(
    String text,
    Emitter<VoiceAssistantState> emit,
  ) async {
    final lowerText = text.toLowerCase();

    _logger.info(
      'Handling confirmation: $lowerText, pending: ${state.pendingCommand?.target}',
    );

    if (lowerText.contains('yes') ||
        lowerText.contains('play') ||
        lowerText.contains('ok') ||
        lowerText.contains('sure') ||
        lowerText.contains('go')) {
      final pendingCommand = state.pendingCommand;
      if (pendingCommand != null) {
        TtsService.stop();

        final songToPlay =
            pendingCommand.target ??
            pendingCommand.parameters?['songName'] ??
            'youtube';

        _logger.info('Executing: search $songToPlay');

        final finalCommand = VoiceCommand(
          rawText: pendingCommand.rawText,
          type: CommandType.playMusic,
          target: songToPlay,
          parameters: {'songName': songToPlay},
        );

        final result = await _commandExecutor.execute(finalCommand);
        add(CommandExecuted(result));
      }

      emit(
        state.copyWith(
          status: VoiceAssistantStateStatus.listening,
          confirmationQuestion: null,
          pendingCommand: null,
        ),
      );
    } else if (lowerText.contains('no') || lowerText.contains('cancel')) {
      TtsService.speak('Cancelled');

      emit(
        state.copyWith(
          status: VoiceAssistantStateStatus.listening,
          confirmationQuestion: null,
          pendingCommand: null,
        ),
      );
    } else {
      final pendingCommand = state.pendingCommand;
      if (pendingCommand != null) {
        final modifiedCommand = pendingCommand.copyWith(
          target: text,
          parameters: {...?pendingCommand.parameters, 'songName': text},
        );
        final result = await _commandExecutor.execute(modifiedCommand);
        add(CommandExecuted(result));
      }

      emit(
        state.copyWith(
          status: VoiceAssistantStateStatus.listening,
          confirmationQuestion: null,
          pendingCommand: null,
        ),
      );
    }
  }

  void _onCommandExecuted(
    CommandExecuted event,
    Emitter<VoiceAssistantState> emit,
  ) {
    final result = event.result;
    final history = List<VoiceCommand>.from(state.commandHistory);

    if (state.parsedCommand != null) {
      history.insert(0, state.parsedCommand!);
      if (history.length > 10) {
        history.removeLast();
      }
    }

    final recentQueries = List<VoiceCommand>.from(state.recentMusicQueries);
    if (result.success && state.parsedCommand?.type == CommandType.playMusic) {
      recentQueries.insert(0, state.parsedCommand!);
      if (recentQueries.length > 10) {
        recentQueries.removeLast();
      }
    }

    emit(
      state.copyWith(
        lastResult: result,
        status: result.success
            ? VoiceAssistantStateStatus.listening
            : VoiceAssistantStateStatus.error,
        commandHistory: history,
        recentMusicQueries: recentQueries,
        errorMessage: result.success ? null : result.message,
      ),
    );

    _logger.info('Command executed: ${result.success} - ${result.message}');
  }

  void _onToggleService(
    ToggleService event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    final newState = !state.isBackgroundServiceEnabled;

    if (newState) {
      await BackgroundServiceManager.startService();
    } else {
      await BackgroundServiceManager.stopService();
    }

    emit(state.copyWith(isBackgroundServiceEnabled: newState));
    _logger.info('Background service toggled: $newState');
  }

  void _onUpdateListeningState(
    UpdateListeningState event,
    Emitter<VoiceAssistantState> emit,
  ) {
    emit(
      state.copyWith(
        isListening: event.isListening,
        status: event.isListening
            ? VoiceAssistantStateStatus.listening
            : VoiceAssistantStateStatus.ready,
      ),
    );
  }

  void _onErrorOccurred(
    ErrorOccurred event,
    Emitter<VoiceAssistantState> emit,
  ) {
    emit(
      state.copyWith(
        status: VoiceAssistantStateStatus.error,
        errorMessage: event.message,
      ),
    );
    _logger.severe('Voice assistant error: ${event.message}');
  }

  Future<void> _onPlayRecentQuery(
    PlayRecentQuery event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    final command = event.command;
    _logger.info('Playing recent: ${command.target}');

    emit(state.copyWith(status: VoiceAssistantStateStatus.executing));

    final result = await _commandExecutor.execute(command);
    add(CommandExecuted(result));
  }

  void _onResetCommand(ResetCommand event, Emitter<VoiceAssistantState> emit) {
    emit(
      state.copyWith(
        status: VoiceAssistantStateStatus.ready,
        recognizedText: '',
        parsedCommand: null,
        confirmationQuestion: null,
        pendingCommand: null,
      ),
    );
  }

  @override
  Future<void> close() {
    _speechSubscription?.cancel();
    _speechService.dispose();
    return super.close();
  }
}
