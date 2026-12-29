import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _tts.setLanguage('ar-SA');
    await _tts.setSpeechRate(0.48);
    await _tts.setVolume(1.0);
    _ready = true;
  }

  double _pitchFor(String character) {
    switch (character) {
      case 'سيدة':
        return 1.25;
      case 'بنت':
        return 1.45;
      case 'طفل':
        return 1.65;
      case 'كبير سن':
        return 0.75;
      case 'شاب':
        return 1.05;
      default:
        return 0.9;
    }
  }

  Future<void> speak(String character, String text) async {
    if (text.trim().isEmpty) return;
    await _init();
    await _tts.stop();
    await _tts.setPitch(_pitchFor(character));
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
