import 'package:flutter_tts/flutter_tts.dart';

import '../models/voice_profile.dart';

class VoiceService {
  final FlutterTts _tts = FlutterTts();

  double _basePitchFor(String character) {
    switch (character) {
      case 'سيدة':
        return 1.2;
      case 'بنت':
        return 1.4;
      case 'طفل':
        return 1.6;
      case 'كبير سن':
        return 0.8;
      case 'شاب':
        return 1.05;
      default:
        return 0.95;
    }
  }

  Future<void> speak(
    String character,
    String text, {
    VoiceProfile profile = const VoiceProfile(),
  }) async {
    if (text.trim().isEmpty) return;
    final dialect = VoiceCatalog.dialectByName(profile.dialect);
    final tone = VoiceCatalog.toneByName(profile.tone);

    await _tts.stop();
    var result = await _tts.setLanguage(dialect.code);
    if (result != 1) {
      await _tts.setLanguage('ar-SA');
    }
    await _tts.setVolume(1.0);
    await _tts.setSpeechRate(tone.rate);
    await _tts.setPitch(_basePitchFor(character) * tone.pitch);
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
