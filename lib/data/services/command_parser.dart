import 'package:logging/logging.dart';
import '../../domain/models/voice_command.dart';

class CommandParser {
  static final Logger _logger = Logger('CommandParser');

  static const String wakeWord = 'jarvis';
  static const String wakeWordAlternative = 'hey jarvis';

  static final Map<String, CommandType> _intentPatterns = {
    'open': CommandType.openApp,
    'launch': CommandType.openApp,
    'start': CommandType.openApp,
    'call': CommandType.makeCall,
    'dial': CommandType.makeCall,
    'phone': CommandType.makeCall,
    'play': CommandType.playMusic,
    'play song': CommandType.playMusic,
    'play music': CommandType.playMusic,
    'search': CommandType.playMusic,
    'youtube': CommandType.playMusic,
    'watch': CommandType.playMusic,
    'open youtube': CommandType.playMusic,
    'play youtube': CommandType.playMusic,
    'play yt': CommandType.playMusic,
    'navigate': CommandType.launchScreen,
    'go to': CommandType.launchScreen,
    'show': CommandType.launchScreen,
  };

  static final Map<String, String> _appMappings = {
    'whatsapp': 'com.whatsapp',
    'messenger': 'com.facebook.orca',
    'facebook': 'com.facebook.katana',
    'instagram': 'com.instagram.android',
    'twitter': 'com.twitter.android',
    'chrome': 'com.android.chrome',
    'gmail': 'com.google.android.gm',
    'maps': 'com.google.android.apps.maps',
    'camera': 'com.android.camera',
    'settings': 'com.android.settings',
    'phone': 'com.android.contacts',
    'messages': 'com.android.mms',
    'spotify': 'com.spotify.music',
    'youtube': 'com.google.android.youtube',
    'yt music': 'com.google.android.apps.youtube.music',
    'youtube music': 'com.google.android.apps.youtube.music',
    'music': 'com.spotify.music',
    'spotify': 'com.spotify.music',
  };

  VoiceCommand? parseCommand(String text) {
    if (text.isEmpty) return null;

    final normalizedText = text.toLowerCase().trim();
    _logger.info('Parsing command: $normalizedText');

    final isWakeWord = _checkWakeWord(normalizedText);
    if (!isWakeWord) {
      return null;
    }

    final commandText = _extractCommandAfterWakeWord(normalizedText);
    if (commandText.isEmpty) {
      return null;
    }

    final intent = _detectIntent(commandText);
    if (intent == null) {
      return VoiceCommand(
        rawText: text,
        type: CommandType.unknown,
        confidence: 0.5,
      );
    }

    final target = _extractTarget(commandText, intent);
    final parameters = _extractParameters(commandText, intent);

    return VoiceCommand(
      rawText: text,
      type: intent,
      target: target,
      parameters: parameters,
      confidence: 0.8,
    );
  }

  bool _checkWakeWord(String text) {
    return text.startsWith(wakeWord) ||
        text.startsWith(wakeWordAlternative) ||
        text.contains(wakeWord) ||
        text.contains(wakeWordAlternative);
  }

  String _extractCommandAfterWakeWord(String text) {
    String result = text;
    result = result.replaceFirst(wakeWord, '').trim();
    result = result.replaceFirst(wakeWordAlternative, '').trim();
    return result;
  }

  CommandType? _detectIntent(String commandText) {
    for (final entry in _intentPatterns.entries) {
      if (commandText.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  String? _extractTarget(String commandText, CommandType intent) {
    switch (intent) {
      case CommandType.openApp:
        return _extractAppName(commandText);
      case CommandType.makeCall:
        return _extractContactName(commandText);
      case CommandType.launchScreen:
        return _extractScreenName(commandText);
      case CommandType.playMusic:
        return _extractSongName(commandText);
      default:
        return null;
    }
  }

  String? _extractAppName(String commandText) {
    for (final app in _appMappings.keys) {
      if (commandText.contains(app)) {
        return _appMappings[app];
      }
    }
    final words = commandText.split(' ');
    if (words.length > 1) {
      final potentialApp = words.lastWhere(
        (w) => w.length > 2,
        orElse: () => '',
      );
      return potentialApp.isNotEmpty ? potentialApp : null;
    }
    return null;
  }

  String? _extractContactName(String commandText) {
    final callIndex = commandText.indexOf('call');
    if (callIndex != -1) {
      final afterCall = commandText.substring(callIndex + 4).trim();
      if (afterCall.isNotEmpty) {
        return afterCall;
      }
    }
    final dialIndex = commandText.indexOf('dial');
    if (dialIndex != -1) {
      final afterDial = commandText.substring(dialIndex + 4).trim();
      if (afterDial.isNotEmpty) {
        return afterDial;
      }
    }
    return null;
  }

  String? _extractScreenName(String commandText) {
    final navigateIndex = commandText.indexOf('navigate');
    if (navigateIndex != -1) {
      return commandText.substring(navigateIndex + 9).trim();
    }
    final goToIndex = commandText.indexOf('go to');
    if (goToIndex != -1) {
      return commandText.substring(goToIndex + 6).trim();
    }
    final showIndex = commandText.indexOf('show');
    if (showIndex != -1) {
      return commandText.substring(showIndex + 4).trim();
    }
    return null;
  }

  Map<String, dynamic>? _extractParameters(
    String commandText,
    CommandType intent,
  ) {
    switch (intent) {
      case CommandType.makeCall:
        return {'contactName': _extractContactName(commandText)};
      case CommandType.playMusic:
        return {'songName': _extractSongName(commandText)};
      default:
        return null;
    }
  }

  String? _extractSongName(String commandText) {
    final phrases = [
      'play',
      'play song',
      'play music',
      'search',
      'youtube',
      'watch',
    ];
    for (final phrase in phrases) {
      final index = commandText.indexOf(phrase);
      if (index != -1) {
        final after = commandText.substring(index + phrase.length).trim();
        if (after.isNotEmpty) {
          return after;
        }
      }
    }
    if (commandText.contains('youtube') && commandText.length > 8) {
      final parts = commandText.split('youtube');
      if (parts.length > 1 && parts[1].trim().isNotEmpty) {
        return parts[1].trim();
      }
    }
    if (commandText.contains('watch') && commandText.length > 6) {
      final parts = commandText.split('watch');
      if (parts.length > 1 && parts[1].trim().isNotEmpty) {
        return parts[1].trim();
      }
    }
    return null;
  }
}
