import 'package:url_launcher/url_launcher.dart';
import '../../domain/models/voice_command.dart';

abstract class CommandHandler {
  Future<CommandResult> execute(VoiceCommand command);
}

class OpenAppHandler implements CommandHandler {
  @override
  Future<CommandResult> execute(VoiceCommand command) async {
    if (command.target == null) {
      return const CommandResult(success: false, message: 'No app specified');
    }
    final uri = Uri.parse('market://details?id=${command.target}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return CommandResult(success: true, message: 'Opening ${command.target}');
    }
    return const CommandResult(success: false, message: 'Cannot open app');
  }
}

class MakeCallHandler implements CommandHandler {
  @override
  Future<CommandResult> execute(VoiceCommand command) async {
    final contact = command.parameters?['contactName'] ?? command.target;
    if (contact == null)
      return const CommandResult(success: false, message: 'No contact');
    final uri = Uri.parse('tel:${Uri.encodeComponent(contact)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return CommandResult(success: true, message: 'Calling $contact');
    }
    return const CommandResult(success: false, message: 'Cannot make call');
  }
}

class LaunchScreenHandler implements CommandHandler {
  @override
  Future<CommandResult> execute(VoiceCommand command) async {
    return CommandResult(
      success: true,
      message: 'Navigating to ${command.target}',
    );
  }
}

class PlayMusicHandler implements CommandHandler {
  @override
  Future<CommandResult> execute(VoiceCommand command) async {
    final songName = command.parameters?['songName'] ?? command.target;

    if (songName == null || songName.isEmpty) {
      final spotifyUri = Uri.parse('market://details?id=com.spotify.music');
      if (await canLaunchUrl(spotifyUri)) {
        await launchUrl(spotifyUri);
        return const CommandResult(success: true, message: 'Opening Spotify');
      }
      return const CommandResult(
        success: false,
        message: 'Cannot open music app',
      );
    }

    final query = Uri.encodeComponent(songName);

    final spotifySearch = Uri.parse('spotify:search:$query');
    if (await canLaunchUrl(spotifySearch)) {
      await launchUrl(spotifySearch);
      return CommandResult(
        success: true,
        message: 'Playing: $songName',
        data: {'song': songName},
      );
    }

    final ytUri = Uri.parse(
      'https://www.youtube.com/results?search_query=$query',
    );
    if (await canLaunchUrl(ytUri)) {
      await launchUrl(ytUri);
      return CommandResult(
        success: true,
        message: 'Playing: $songName',
        data: {'song': songName},
      );
    }

    return CommandResult(success: false, message: 'Cannot open music app');
  }
}

class CommandExecutor {
  final Map<CommandType, CommandHandler> _handlers = {
    CommandType.openApp: OpenAppHandler(),
    CommandType.makeCall: MakeCallHandler(),
    CommandType.launchScreen: LaunchScreenHandler(),
    CommandType.playMusic: PlayMusicHandler(),
  };

  Future<CommandResult> execute(VoiceCommand command) async {
    final handler = _handlers[command.type];
    if (handler == null) {
      return CommandResult(success: false, message: 'No handler');
    }
    return handler.execute(command);
  }
}
