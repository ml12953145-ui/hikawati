import 'package:flutter/material.dart';

import '../models/story_action.dart';

class SceneCanvas extends StatelessWidget {
  final String scene;
  final StoryAction? action;
  final double phase;
  final String timeOfDay;
  final String weather;

  const SceneCanvas({
    super.key,
    this.scene = '',
    this.action,
    this.phase = 0,
    this.timeOfDay = 'نهار',
    this.weather = 'صافي',
  });

  List<Color> get _sky {
    final s = action?.scene.isNotEmpty == true ? action!.scene : scene;
    final t = action?.timeOfDay ?? timeOfDay;
    if (t.contains('ليل')) {
      return const [Color(0xFF0B1026), Color(0xFF1B2A4A)];
    }
    if (t.contains('غروب') || t.contains('عصر')) {
      return const [Color(0xFFFF9A56), Color(0xFFFFD29D)];
    }
    if (s.contains('بحر') || s.contains('شاطئ')) {
      return const [Color(0xFF7ED6F2), Color(0xFFE0F7FF)];
    }
    if (s.contains('صحراء')) {
      return const [Color(0xFFFFE3A3), Color(0xFFFFF3D6)];
    }
    if (s.contains('غابة') || s.contains('حديقة') || s.contains('مزرعة')) {
      return const [Color(0xFFB7E4C7), Color(0xFFE9FBD8)];
    }
    return const [Color(0xFF8ECDF0), Color(0xFFE8F6FF)];
  }

  String get _emoji {
    final s = action?.scene.isNotEmpty == true ? action!.scene : scene;
    if (s.contains('مدرسة') || s.contains('فصل')) return '🏫';
    if (s.contains('سوق') || s.contains('دكان')) return '🏪';
    if (s.contains('بحر') || s.contains('شاطئ')) return '🌊';
    if (s.contains('صحراء')) return '🏜️';
    if (s.contains('غابة')) return '🌳';
    if (s.contains('بيت') || s.contains('حوش')) return '🏠';
    if (s.contains('مستشفى')) return '🏥';
    if (s.contains('مطار')) return '✈️';
    if (s.contains('شارع') || s.contains('مدينة')) return '🏙️';
    if (s.contains('فضاء') || s.contains('قمر')) return '🌙';
    return '🌤️';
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
