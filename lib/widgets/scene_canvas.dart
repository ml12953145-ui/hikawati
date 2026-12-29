import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/story_action.dart';
import 'character_puppet.dart';

class SceneCanvas extends StatelessWidget {
  final StoryAction action;
  final double phase;

  const SceneCanvas({
    super.key,
    required this.action,
    required this.phase,
  });

  Color get _sky {
    if (action.timeOfDay == 'ليل') return const Color(0xFF17233F);
    if (action.timeOfDay == 'غروب') return const Color(0xFFF2A65A);
    if (action.timeOfDay == 'عصر') return const Color(0xFFF7D08A);
    return const Color(0xFF9AD6F5);
  }

  Color get _ground {
    if (action.scene.contains('شارع') ||
        action.scene.contains('طريق') ||
        action.scene.contains('مدينة') ||
        action.scene.contains('موقف')) {
      return const Color(0xFF555B63);
    }
    if (action.scene.contains('حوش') ||
        action.scene.contains('مزرعة') ||
        action.scene.contains('حديقة')) {
      return const Color(0xFFD9B36C);
    }
    return const Color(0xFFC99B6A);
  }

  bool get _outdoor =>
      action.scene.contains('شارع') ||
      action.scene.contains('طريق') ||
      action.scene.contains('مدينة') ||
      action.scene.contains('حوش') ||
      action.scene.contains('سوق') ||
      action.scene.contains('موقف') ||
      action.scene.contains('مزرعة') ||
      action.scene.contains('نيل');

  @override
  Widget build(BuildContext context) {
    final talking = action.text.isNotEmpty;
    final focusName = action.focus.isEmpty ? action.character : action.focus;
    final people = <String>[action.character, ...action.others];

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            final zoom = action.camera.contains('قريبة') ? 1.28 : 1.0;
            final pan = action.camera.contains('بتتحرك')
                ? math.sin(phase * math.pi * 2) * w * 0.015
                : 0.0;

            return Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: _sky)),
                if (_outdoor) ...[
                  Positioned(
                    top: h * 0.07,
                    right: w * 0.07,
                    child: Icon(
                      action.timeOfDay == 'ليل'
                          ? Icons.nightlight_round
                          : Icons.wb_sunny,
                      size: h * 0.13,
                      color: action.timeOfDay == 'ليل'
                          ? const Color(0xFFF4E9C8)
                          : const Color(0xFFFFD93D),
                    ),
                  ),
                  Positioned(
                    top: h * 0.10,
                    left: w * (0.08 + (phase % 1) * 0.05),
                    child: Icon(Icons.cloud,
                        size: h * 0.16, color: Colors.white70),
                  ),
                  Positioned(
                    top: h * 0.30,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(5, (i) {
                        return Container(
                          width: w * 0.13,
                          height: h * (0.22 + (i % 3) * 0.07),
                          decoration: BoxDecoration(
                            color: [
                              const Color(0xFFE8C39E),
                              const Color(0xFFD9A679),
                              const Color(0xFFBFD7EA),
                              const Color(0xFFF2D5A0),
                              const Color(0xFFE8B4B8),
                            ][i],
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6)),
                          ),
                          child: const Icon(Icons.window,
                              color: Colors.white54, size: 18),
                        );
                      }),
                    ),
                  ),
                ] else ...[
                  Positioned(
                    top: h * 0.08,
                    left: w * 0.06,
                    child: Container(
                      width: w * 0.20,
                      height: h * 0.34,
                      decoration: BoxDecoration(
                        color: const Color(0xFFBFE7F5),
                        border: Border.all(color: Colors.white, width: 6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.wb_sunny,
                          color: Color(0xFFFFD93D)),
                    ),
                  ),
                  Positioned(
                    top: h * 0.10,
                    right: w * 0.07,
                    child: Container(
                      width: w * 0.16,
                      height: h * 0.24,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4D35E),
                        border: Border.all(
                            color: const Color(0xFF8B5E34), width: 5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.landscape,
                          color: Color(0xFF2E8B72)),
                    ),
                  ),
                ],
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: h * 0.24,
                  child: ColoredBox(color: _ground),
                ),
                if (action.scene.contains('شارع') ||
                    action.scene.contains('طريق'))
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: h * 0.105,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        7,
                        (_) => Container(
                            width: w * 0.07,
                            height: 5,
                            color: Colors.white70),
                      ),
                    ),
                  ),
                if (action.crowd != 'بدون')
                  Positioned(
                    left: w * 0.03,
                    right: w * 0.03,
                    bottom: h * 0.20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (i) {
                        final bob =
                            math.sin((phase + i * 0.17) * math.pi * 4) * 3;
                        return Transform.translate(
                          offset: Offset(0, bob),
                          child: Icon(Icons.person,
                              size: h * 0.13,
                              color: Colors.black.withOpacity(0.28)),
                        );
                      }),
                    ),
                  ),
                // الشخصيات: الأساسية كبيرة في النص
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(pan, 0),
                    child: Transform.scale(
                      scale: zoom,
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var i = 0; i < people.length; i++)
                            Padding(
                              padding:
                                  EdgeInsets.only(bottom: h * 0.035),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CharacterPuppet(
                                    name: people[i],
                                    action: action,
                                    phase: phase + i * 0.13,
                                    height: h *
                                        (people[i] == focusName
                                            ? 0.72
                                            : 0.58),
                                    flip: i.isOdd,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      people[i],
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (talking)
                  Positioned(
                    top: h * 0.035,
                    left: w * 0.16,
                    right: w * 0.16,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 3)),
                            ],
                          ),
                          child: Text(
                            action.text,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF222222),
                            ),
                          ),
                        ),
                        CustomPaint(
                          size: const Size(22, 12),
                          painter: _BubbleTail(),
                        ),
                      ],
                    ),
                  ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${action.scene} • ${action.type.label}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
                if (action.effect == 'قلوب')
                  Positioned(
                    top: h * 0.22,
                    right: w * 0.18,
                    child: Icon(Icons.favorite,
                        color: Colors.pinkAccent,
                        size: h * (0.08 + math.sin(phase * 6.28).abs() * 0.03)),
                  ),
                if (action.effect == 'نجوم')
                  Positioned(
                    top: h * 0.20,
                    left: w * 0.20,
                    child: Icon(Icons.star,
                        color: const Color(0xFFFFD93D), size: h * 0.11),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BubbleTail extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
