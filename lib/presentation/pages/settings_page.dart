import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/voice_assistant_bloc.dart';
import '../bloc/voice_assistant_event.dart';
import '../bloc/voice_assistant_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<VoiceAssistantBloc, VoiceAssistantState>(
        builder: (context, state) {
          return ListView(
            children: [
              _buildSectionHeader('Voice Commands'),
              _buildInfoTile('Wake Word', 'Hey App', Icons.record_voice_over),
              _buildInfoTile(
                'Available Commands',
                'Open apps, make calls, navigate',
                Icons.text_fields,
              ),
              const Divider(),
              _buildSectionHeader('Background Service'),
              SwitchListTile(
                title: const Text('Enable Background Listening'),
                subtitle: const Text('Keep listening when app is minimized'),
                value: state.isBackgroundServiceEnabled,
                onChanged: (_) {
                  context.read<VoiceAssistantBloc>().add(ToggleService());
                },
                secondary: const Icon(Icons.play_circle),
              ),
              const Divider(),
              _buildSectionHeader('Permissions'),
              _buildPermissionTile(
                'Microphone',
                'Required for voice input',
                Icons.mic,
                true,
              ),
              _buildPermissionTile(
                'Phone',
                'Required for making calls',
                Icons.phone,
                true,
              ),
              _buildPermissionTile(
                'Notifications',
                'Required for background service',
                Icons.notifications,
                true,
              ),
              const Divider(),
              _buildSectionHeader('About'),
              _buildInfoTile('Version', '1.0.0', Icons.info),
              _buildInfoTile('Developer', 'MyVoice Team', Icons.code),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple,
        ),
      ),
    );
  }

  Widget _buildInfoTile(String title, String subtitle, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }

  Widget _buildPermissionTile(
    String title,
    String subtitle,
    IconData icon,
    bool granted,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Icon(
        granted ? Icons.check_circle : Icons.cancel,
        color: granted ? Colors.green : Colors.red,
      ),
    );
  }
}
