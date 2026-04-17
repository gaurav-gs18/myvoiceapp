import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/voice_assistant_bloc.dart';
import '../bloc/voice_assistant_event.dart';
import '../bloc/voice_assistant_state.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<VoiceAssistantBloc>().add(InitializeVoiceAssistant());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyVoice Assistant'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<VoiceAssistantBloc, VoiceAssistantState>(
        builder: (context, state) {
          return SingleChildScrollView(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStatusIndicator(state),
                  const SizedBox(height: 32),
                  _buildRecognizedText(state),
                  const SizedBox(height: 32),
                  _buildActionButton(state),
                  const SizedBox(height: 16),
                  _buildResultDisplay(state),
                  const SizedBox(height: 24),
                  _buildRecentQueries(state),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusIndicator(VoiceAssistantState state) {
    Color statusColor;
    String statusText;

    switch (state.status) {
      case VoiceAssistantStateStatus.initial:
      case VoiceAssistantStateStatus.initializing:
        statusColor = Colors.orange;
        statusText = 'Initializing...';
        break;
      case VoiceAssistantStateStatus.ready:
        statusColor = Colors.green;
        statusText = 'Ready';
        break;
      case VoiceAssistantStateStatus.listening:
        statusColor = Colors.blue;
        statusText = 'Listening...';
        break;
      case VoiceAssistantStateStatus.processing:
      case VoiceAssistantStateStatus.executing:
        statusColor = Colors.purple;
        statusText = 'Processing...';
        break;
      case VoiceAssistantStateStatus.awaitingConfirmation:
        statusColor = Colors.amber;
        statusText = state.confirmationQuestion ?? 'Confirm...';
        break;
      case VoiceAssistantStateStatus.error:
        statusColor = Colors.red;
        statusText = state.errorMessage ?? 'Error';
        break;
    }

    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: statusColor.withAlpha(51),
            border: Border.all(color: statusColor, width: 4),
          ),
          child: Icon(
            state.isListening ? Icons.mic : Icons.mic_none,
            size: 60,
            color: statusColor,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          statusText,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: statusColor,
          ),
        ),
      ],
    );
  }

  Widget _buildRecognizedText(VoiceAssistantState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          state.recognizedText.isEmpty
              ? 'Say "Jarvis" followed by a command'
              : state.recognizedText,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildActionButton(VoiceAssistantState state) {
    final isLoading =
        state.status == VoiceAssistantStateStatus.initializing ||
        state.status == VoiceAssistantStateStatus.processing ||
        state.status == VoiceAssistantStateStatus.executing;

    final canListen =
        state.status == VoiceAssistantStateStatus.ready ||
        state.status == VoiceAssistantStateStatus.listening ||
        state.status == VoiceAssistantStateStatus.error;

    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: canListen && !isLoading
              ? () {
                  if (state.isListening) {
                    context.read<VoiceAssistantBloc>().add(StopListening());
                  } else {
                    context.read<VoiceAssistantBloc>().add(StartListening());
                  }
                }
              : null,
          icon: Icon(state.isListening ? Icons.stop : Icons.mic),
          label: Text(state.isListening ? 'Stop Listening' : 'Start Listening'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
        ),
        if (state.isListening) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              context.read<VoiceAssistantBloc>().add(StopListening());
              context.read<VoiceAssistantBloc>().add(ResetCommand());
            },
            icon: const Icon(Icons.cancel),
            label: const Text('Cancel'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRecentQueries(VoiceAssistantState state) {
    if (state.recentMusicQueries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: state.recentMusicQueries.take(5).map((cmd) {
              final label =
                  cmd.target ?? cmd.parameters?['songName'] ?? 'Unknown';
              return ActionChip(
                label: Text(label),
                avatar: const Icon(Icons.play_arrow, size: 18),
                onPressed: () {
                  context.read<VoiceAssistantBloc>().add(PlayRecentQuery(cmd));
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResultDisplay(VoiceAssistantState state) {
    if (state.lastResult == null) return const SizedBox.shrink();

    final result = state.lastResult!;
    final isSuccess = result.success;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSuccess ? Colors.green[50] : Colors.red[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSuccess ? Colors.green : Colors.red),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: isSuccess ? Colors.green : Colors.red,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                result.message,
                style: TextStyle(
                  color: isSuccess ? Colors.green[800] : Colors.red[800],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
