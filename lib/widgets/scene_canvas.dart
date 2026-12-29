import 'package:flutter/material.dart';
import '../models/story_action.dart';

class SceneCanvas extends StatelessWidget {
  final String scene;
  final String crowd;
  final String prop;
  final String timeOfDay;
  final String weather;
  final String camera;
  final String effect;
  final StoryAction? action;
  final double phase;

  const SceneCanvas({
    super.key,
    this.scene = '',
    this.crowd = 'بدون',
    this.prop = 'بدون',
    this.timeOfDay = 'نهار',
    this.weather = 'صافي',
    this.camera = 'عادية',
    this.effect = 'بدون',
    this.action,
    this.phase = 0,
  });

  String get _scene =>
      action != null && action!.scene.isNotEmpty ? action!.scene : scene;
  String get _crowd => action?.crowd ?? crowd;
  String get _time => action?.timeOfDay ?? timeOfDay;

  List<Color> get _sky {
    if (_time.contains('ليل')) {
      return const [Color(0xFF0B1026), Color(0xFF1B2A4A)];
    }
    if (_time.contains('غروب') || _time.contains('عصر')) {
      return const [Color(0xFFFF9A56), Color(0xFFFFD29D)];
    }
    if (_scene.contains('بحر') || _scene.contains('شاطئ')) {
      return const [Color(0xFF7ED6F2), Color(0xFFE0F7FF)];
    }
    if (_scene.contains('صحراء')) {
      return const [Color(0xFFFFE3A3), Color(0xFFFFF3D6)];
    }
    return const [Color(0xFF8ECDF0), Color(0xFFE8F6FF)];
  }

  String get _emoji {
    if (_scene.contains('مدرسة') || _scene.contains('فصل')) return '🏫';
    if (_scene.contains('سوق') || _scene.contains('دكان')) return '🏪';
    if (_scene.contains('بحر') || _scene.contains('شاطئ')) return '🌊';
    if (_scene.contains('صحراء')) return '🏜️';
    if (_scene.contains('غابة')) return '🌳';
    if (_scene.contains('بيت') || _scene.contains('حوش')) return '🏠';
    if (_scene.contains('مستشفى')) return '🏥';
    if (_scene.contains('شارع') || _scene.contains('مدينة')) return '🏙️';
    return '🌤️';
  }

  String get _crowdEmoji {
    if (_crowd.contains('طلاب')) return '🧑‍🎓 👩‍🎓 🧑‍🎓 👩‍🎓';
    if (_crowd.contains('أطفال')) return '🧒 👧 🧒 👧';
    if (_crowd.contains('سوق') || _crowd.contains('ناس')) return '🧍 👩 🧍 👨';
    if (_crowd.contains('جمهور')) return '👏 👏 👏 👏';
    if (_crowd.contains('عيلة')) return '👨 👩 🧒 👧';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _sky,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 12,
            left: 16,
            child: Text(_emoji, style: const TextStyle(fontSize: 54)),
          ),
          if (_crowdEmoji.isNotEmpty)
            Positioned(
              left: 12,
              bottom: 48,
              child: Text(_crowdEmoji, style: const TextStyle(fontSize: 30)),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 46,
            child: Container(color: const Color(0xFF8A6D4B)),
          ),
        ],
      ),
    );
  }
}
