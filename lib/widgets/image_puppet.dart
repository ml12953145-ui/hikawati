import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/story_action.dart';
import 'character_puppet.dart';

class ImagePuppet extends StatelessWidget {
  final String name;
  final StoryAction action;
  final double phase;
  final double height;
  final bool flip;

  const ImagePuppet({
    super.key,
    required this.name,
    required this.action,
    required this.phase,
    this.height = 240,
    this.flip = false,
  });

  String get folder {
    if (name.contains('سارة') || name.contains('زوجة')) return 'sara';
    if (name.contains('عمر') || name.contains('طفل')) return 'omar';
    if (name.contains('بت') || name.contains('نور')) return 'noor';
    if (name.contains('جد') && !name.contains('جدة')) return 'grandpa';
    if (name.contains('جدة') || name.contains('حاجة')) return 'grandma';
    if (name.contains('دكتور')) return 'doctor';
    if (name.contains('معلم') || name.contains('أستاذ')) return 'teacher';
    if (name.contains('مزارع')) return 'farmer';
    if (name.contains('عسكري') || name.contains('شرطي')) return 'police';
    return 'khalid';
  }

  Widget _part(String file, double width) {
    return Image.asset(
      'assets/characters/$folder/$file',
      width: width,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) => const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = height * 0.52;
    final t = phase * math.pi * 2;
    final walking = action.type == ActionType.walk ||
        action.type == ActionType.run;
    final speed = action.type == ActionType.run ? 2.2 : 1.2;
    final legSwing = walking ? math.sin(t * speed) * 0.55 : 0.0;
    final talking = action.text.isNotEmpty;
    final mouthOpen = talking && math.sin(t * 3) > 0;
    final headTilt = talking ? math.sin(t * 1.5) * 0.05 : math.sin(t) * 0.02;
    final bob = walking
        ? math.sin(t * speed * 2).abs() * -height * 0.015
        : talking
            ? math.sin(t * 3).abs() * -height * 0.006
            : 0.0;

    var armLeft = walking ? math.sin(t * speed) * 0.5 : math.sin(t) * 0.08;
    var armRight = walking ? -math.sin(t * speed) * 0.5 : -math.sin(t) * 0.08;
    if (talking) {
      armRight = -0.7 + math.sin(t * 2) * 0.35;
      armLeft = 0.35 + math.cos(t * 2) * 0.25;
    }
    if (action.type == ActionType.wave) {
      armRight = -2.6 + math.sin(t * 2.5) * 0.4;
    }
    if (action.type == ActionType.phone) armRight = -2.9;
    if (action.type == ActionType.hug || action.type == ActionType.carry) {
      armLeft = 1.2;
      armRight = -1.2;
    }

    return SizedBox(
      width: w,
      height: height,
      child: FutureBuilder<bool>(
        future: _hasBody(context),
        builder: (context, snap) {
          if (snap.data != true) {
            return CharacterPuppet(
              name: name,
              action: action,
              phase: phase,
              height: height,
              flip: flip,
            );
          }
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..scale(flip ? -1.0 : 1.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, bob),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // الرجل الشمال
                  Positioned(
                    left: w * 0.24,
                    top: height * 0.58,
                    child: Transform.rotate(
                      angle: legSwing,
                      alignment: Alignment.topCenter,
                      child: _part('leg_left.png', w * 0.30),
                    ),
                  ),
                  // الرجل اليمين
                  Positioned(
                    right: w * 0.24,
                    top: height * 0.58,
                    child: Transform.rotate(
                      angle: -legSwing,
                      alignment: Alignment.topCenter,
                      child: _part('leg_right.png', w * 0.30),
                    ),
                  ),
                  // الجسم
                  Positioned(
                    left: w * 0.08,
                    top: height * 0.24,
                    child: _part('body.png', w * 0.84),
                  ),
                  // اليد الشمال
                  Positioned(
                    left: -w * 0.02,
                    top: height * 0.27,
                    child: Transform.rotate(
                      angle: armLeft,
                      alignment: Alignment.topCenter,
                      child: _part('arm_left.png', w * 0.28),
                    ),
                  ),
                  // اليد اليمين
                  Positioned(
                    right: -w * 0.02,
                    top: height * 0.27,
                    child: Transform.rotate(
                      angle: armRight,
                      alignment: Alignment.topCenter,
                      child: _part('arm_right.png', w * 0.28),
                    ),
                  ),
                  // الراس بيتبدل مع الكلام
                  Positioned(
                    left: w * 0.18,
                    top: 0,
                    child: Transform.rotate(
                      angle: headTilt,
                      alignment: Alignment.bottomCenter,
                      child: _part(
                        mouthOpen ? 'head_talk.png' : 'head_neutral.png',
                        w * 0.64,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<bool> _hasBody(BuildContext context) async {
    try {
      await DefaultAssetBundle.of(context)
          .load('assets/characters/$folder/body.png');
      return true;
    } catch (_) {
      return false;
    }
  }
}
