import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/story_action.dart';

class CharacterPuppet extends StatelessWidget {
  final String character;
  final ActionType action;
  final double phase;
  final double height;

  const CharacterPuppet({
    super.key,
    required this.character,
    required this.action,
    required this.phase,
    this.height = 230,
  });

  bool get _isKhalid => character.contains('خالد');

  Widget _part(String name, double width) {
    return Image.asset(
      'assets/characters/khalid/$name',
      width: width,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(width: width);
      },
    );
  }

  Widget _limb({
    required String name,
    required double left,
    required double top,
    required double width,
    required double angle,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.topCenter,
        child: _part(name, width),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = height * 0.72;
    final cycle = phase * math.pi * 4;
    final swing = math.sin(cycle);

    final walking = action == ActionType.walk ||
        action == ActionType.enter ||
        action == ActionType.exit ||
        action == ActionType.run;
    final talking = action == ActionType.talk ||
        action == ActionType.sing ||
        action == ActionType.teach ||
        action == ActionType.phone ||
        action == ActionType.laugh;
    final waving =
        action == ActionType.wave || action == ActionType.greet;
    final pointing = action == ActionType.point;
    final jumping = action == ActionType.jump;
    final dancing = action == ActionType.dance;
    final clapping = action == ActionType.clap;
    final sleeping = action == ActionType.sleep;

    final bounce = walking
        ? swing.abs() * -6
        : jumping
            ? -math.sin(phase * math.pi) * 45
            : dancing
                ? swing.abs() * -10
                : action == ActionType.laugh
                    ? swing.abs() * -4
                    : 0.0;

    final bodyTilt = dancing
        ? swing * 0.08
        : sleeping
            ? 0.12
            : walking
                ? swing * 0.03
                : 0.0;

    final legSwing = walking ? swing * 0.55 : dancing ? swing * 0.35 : 0.0;
    final armSwing = walking ? swing * 0.45 : dancing ? swing * 0.7 : 0.0;

    final rightArmAngle = waving
        ? -2.5 + math.sin(cycle * 2) * 0.45
        : pointing
            ? -1.45
            : clapping
                ? -0.9 + swing * 0.35
                : action == ActionType.eat || action == ActionType.drink
                    ? -2.0 + swing * 0.15
                    : -armSwing - 0.08;

    final leftArmAngle = clapping
        ? 0.9 - swing * 0.35
        : dancing
            ? 2.4 + swing * 0.4
            : armSwing + 0.08;

    final mouthOpen = talking && math.sin(phase * math.pi * 16) > 0;
    final headName = mouthOpen ? 'head_talk.png' : 'head_neutral.png';
    final headTilt = sleeping
        ? 0.18
        : action == ActionType.laugh
            ? swing * 0.08
            : talking
                ? math.sin(phase * math.pi * 8) * 0.03
                : 0.0;

    if (!_isKhalid) {
      return SizedBox(
        width: width,
        height: height,
        child: Transform.translate(
          offset: Offset(0, bounce),
          child: Transform.rotate(
            angle: bodyTilt,
            child: Center(
              child: Text(
                sleeping ? '😴' : talking ? '🗣️' : '🧍',
                style: TextStyle(fontSize: height * 0.55),
              ),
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
        child: Transform.rotate(
          angle: bodyTilt,
          alignment: Alignment.bottomCenter,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _limb(
                name: 'leg_left.png',
                left: width * 0.30,
                top: height * 0.68,
                width: width * 0.20,
                angle: -legSwing,
              ),
              _limb(
                name: 'leg_right.png',
                left: width * 0.50,
                top: height * 0.68,
                width: width * 0.20,
                angle: legSwing,
              ),
              _limb(
                name: 'arm_left.png',
                left: width * 0.08,
                top: height * 0.34,
                width: width * 0.22,
                angle: leftArmAngle,
              ),
              Positioned(
                left: width * 0.17,
                top: height * 0.27,
                child: _part('body.png', width * 0.66),
              ),
              _limb(
                name: 'arm_right.png',
                left: width * 0.70,
                top: height * 0.34,
                width: width * 0.22,
                angle: rightArmAngle,
              ),
              Positioned(
                left: width * 0.24,
                top: 0,
                child: Transform.rotate(
                  angle: headTilt,
                  alignment: Alignment.bottomCenter,
                  child: _part(headName, width * 0.52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
