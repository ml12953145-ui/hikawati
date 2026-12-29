import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/story_action.dart';

class CharacterPuppet extends StatelessWidget {
  final String character;
  final String name;
  final String outfit;
  final String emotion;
  final String prop;
  final ActionType action;
  final double phase;
  final double height;

  const CharacterPuppet({
    super.key,
    this.character = '',
    this.name = '',
    this.outfit = '',
    this.emotion = '',
    this.prop = '',
    this.action = ActionType.stand,
    this.phase = 0,
    this.height = 230,
  });

  String get _who => character.isNotEmpty ? character : name;
  bool get _isKhalid => _who.contains('خالد') || _who.isEmpty;

  Widget _part(String file, double width) {
    return Image.asset(
      'assets/characters/khalid/$file',
      width: width,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => SizedBox(width: width),
    );
  }

  Widget _limb(String file, double left, double top, double width, double angle) {
    return Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.topCenter,
        child: _part(file, width),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = height * 0.72;
    final swing = math.sin(phase * math.pi * 4);
    final walking = action == ActionType.walk ||
        action == ActionType.enter ||
        action == ActionType.exit ||
        action == ActionType.run;
    final talking = action == ActionType.talk ||
        action == ActionType.sing ||
        action == ActionType.teach ||
        action == ActionType.phone ||
        action == ActionType.laugh;
    final waving = action == ActionType.wave || action == ActionType.greet;
    final dancing = action == ActionType.dance;
    final clapping = action == ActionType.clap;
    final sleeping = action == ActionType.sleep;

    final bounce = walking
        ? swing.abs() * -6
        : action == ActionType.jump
            ? -math.sin(phase * math.pi) * 45
            : dancing
                ? swing.abs() * -10
                : 0.0;
    final legSwing = walking ? swing * 0.55 : dancing ? swing * 0.35 : 0.0;
    final armSwing = walking ? swing * 0.45 : dancing ? swing * 0.7 : 0.0;
    final rightArm = waving
        ? -2.5 + math.sin(phase * math.pi * 8) * 0.45
        : action == ActionType.point
            ? -1.45
            : clapping
                ? -0.9 + swing * 0.35
                : action == ActionType.eat || action == ActionType.drink
                    ? -2.0 + swing * 0.15
                    : -armSwing - 0.08;
    final leftArm = clapping
        ? 0.9 - swing * 0.35
        : dancing
            ? 2.4 + swing * 0.4
            : armSwing + 0.08;
    final head = talking && math.sin(phase * math.pi * 16) > 0
        ? 'head_talk.png'
        : 'head_neutral.png';

    if (!_isKhalid) {
      return SizedBox(
        width: width,
        height: height,
        child: Transform.translate(
          offset: Offset(0, bounce),
          child: Center(
            child: Text(
              sleeping ? '😴' : talking ? '🗣️' : '🧍',
              style: TextStyle(fontSize: height * 0.55),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: Transform.translate(
        offset: Offset(0, bounce),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _limb('leg_left.png', width * 0.30, height * 0.68, width * 0.20, -legSwing),
            _limb('leg_right.png', width * 0.50, height * 0.68, width * 0.20, legSwing),
            _limb('arm_left.png', width * 0.08, height * 0.34, width * 0.22, leftArm),
            Positioned(
              left: width * 0.17,
              top: height * 0.27,
              child: _part('body.png', width * 0.66),
            ),
            _limb('arm_right.png', width * 0.70, height * 0.34, width * 0.22, rightArm),
            Positioned(
              left: width * 0.24,
              top: 0,
              child: _part(head, width * 0.52),
            ),
          ],
        ),
      ),
    );
  }
}
