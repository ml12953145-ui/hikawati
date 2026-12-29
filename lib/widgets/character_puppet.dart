import 'dart:math';

import 'package:flutter/material.dart';

import '../models/story_action.dart';

class CharacterPuppet extends StatelessWidget {
  final String character;
  final ActionType action;
  final double phase;

  const CharacterPuppet({
    super.key,
    required this.character,
    required this.action,
    this.phase = 0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(110, 190),
      painter: _PuppetPainter(character, action, phase),
    );
  }
}

class _PuppetPainter extends CustomPainter {
  final String character;
  final ActionType action;
  final double phase;

  _PuppetPainter(this.character, this.action, this.phase);

  bool get _female =>
      character == 'سيدة' || character == 'بنت';
  bool get _child => character == 'طفل';
  bool get _elder => character == 'كبير سن';

  Color get _cloth {
    switch (character) {
      case 'سيدة':
        return const Color(0xFFB91C1C);
      case 'بنت':
        return const Color(0xFFDB2777);
      case 'شاب':
        return const Color(0xFF2563EB);
      case 'طفل':
        return const Color(0xFFF59E0B);
      case 'كبير سن':
        return const Color(0xFFE7E5E4);
      default:
        return const Color(0xFFF8FAFC);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = _child ? 0.72 : 1.0;
    final cx = size.width / 2;
    final ground = size.height - 6;
    final bob = action == ActionType.walk
        ? sin(phase * pi * 4).abs() * -4
        : sin(phase * pi * 2) * 1.5;
    final sitDrop = action == ActionType.sit ? 34.0 : 0.0;
    final hipY = ground - 62 * scale + sitDrop + bob;
    final shoulderY = hipY - 58 * scale;
    final headR = 21 * scale;
    final headC = Offset(cx, shoulderY - headR - 4);

    final skin = Paint()..color = const Color(0xFF8D5524);
    final cloth = Paint()..color = _cloth;
    final dark = Paint()..color = const Color(0xFF1F2937);

    _shadow(canvas, cx, ground, size.width);

    // الرجلين
    final legPaint = Paint()
      ..color = _female ? _cloth : const Color(0xFF374151)
      ..strokeWidth = 11 * scale
      ..strokeCap = StrokeCap.round;
    if (action == ActionType.sit) {
      canvas.drawLine(Offset(cx - 10, hipY),
          Offset(cx - 26, hipY + 6), legPaint);
      canvas.drawLine(Offset(cx - 26, hipY + 6),
          Offset(cx - 26, ground), legPaint);
      canvas.drawLine(Offset(cx + 10, hipY),
          Offset(cx + 26, hipY + 6), legPaint);
      canvas.drawLine(Offset(cx + 26, hipY + 6),
          Offset(cx + 26, ground), legPaint);
    } else {
      final swing = action == ActionType.walk
          ? sin(phase * pi * 4) * 20
          : 8.0;
      canvas.drawLine(Offset(cx - 8, hipY),
          Offset(cx - swing, ground), legPaint);
      canvas.drawLine(Offset(cx + 8, hipY),
          Offset(cx + swing, ground), legPaint);
    }

    // الجسم: جلابية أو توب
    final body = Path()
      ..moveTo(cx - 17 * scale, shoulderY)
      ..lineTo(cx + 17 * scale, shoulderY)
      ..lineTo(cx + 30 * scale, hipY + 16 * scale)
      ..lineTo(cx - 30 * scale, hipY + 16 * scale)
      ..close();
    canvas.drawPath(body, cloth);

    // اليدين
    final armPaint = Paint()
      ..color = _cloth
      ..strokeWidth = 10 * scale
      ..strokeCap = StrokeCap.round;
    final handPaint = Paint()..color = const Color(0xFF8D5524);
    final ls = Offset(cx - 16 * scale, shoulderY + 8);
    final rs = Offset(cx + 16 * scale, shoulderY + 8);
    var lh = Offset(cx - 34 * scale, hipY - 6);
    var rh = Offset(cx + 34 * scale, hipY - 6);
    switch (action) {
      case ActionType.walk:
        final s = sin(phase * pi * 4) * 14;
        lh = Offset(cx - 32 * scale, hipY - 8 + s);
        rh = Offset(cx + 32 * scale, hipY - 8 - s);
        break;
      case ActionType.wave:
        rh = Offset(cx + 38 * scale,
            shoulderY - 30 + sin(phase * pi * 6) * 8);
        break;
      case ActionType.point:
        rh = Offset(cx + 52 * scale, shoulderY + 4);
        break;
      case ActionType.drink:
        rh = Offset(cx + 12, headC.dy + 14);
        break;
      case ActionType.talk:
        rh = Offset(cx + 36 * scale,
            hipY - 22 + sin(phase * pi * 6) * 6);
        break;
      case ActionType.laugh:
        lh = Offset(cx - 38 * scale, hipY - 26);
        rh = Offset(cx + 38 * scale, hipY - 26);
        break;
      default:
        break;
    }
    canvas.drawLine(ls, lh, armPaint);
    canvas.drawLine(rs, rh, armPaint);
    canvas.drawCircle(lh, 6 * scale, handPaint);
    canvas.drawCircle(rh, 6 * scale, handPaint);

    if (action == ActionType.drink) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: rh, width: 14, height: 18),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF38BDF8),
      );
    }

    // الراس
    canvas.drawCircle(headC, headR, skin);

    // الشعر أو العمامة أو الطرحة
    if (_female) {
      canvas.drawArc(
        Rect.fromCircle(center: headC, radius: headR + 3),
        pi,
        pi,
        false,
        Paint()
          ..color = _cloth
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9,
      );
    } else if (character == 'رجل' || _elder) {
      canvas.drawArc(
        Rect.fromCircle(center: headC, radius: headR),
        pi * 1.05,
        pi * 0.9,
        false,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10,
      );
    } else {
      canvas.drawArc(
        Rect.fromCircle(center: headC, radius: headR - 2),
        pi,
        pi,
        false,
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7,
      );
    }

    // الوش
    final eyeY = headC.dy - 2;
    if (action == ActionType.sleep) {
      final p = Paint()
        ..color = Colors.black
        ..strokeWidth = 2;
      canvas.drawLine(Offset(cx - 11, eyeY), Offset(cx - 4, eyeY), p);
      canvas.drawLine(Offset(cx + 4, eyeY), Offset(cx + 11, eyeY), p);
    } else {
      canvas.drawCircle(Offset(cx - 7, eyeY), 2.4, dark);
      canvas.drawCircle(Offset(cx + 7, eyeY), 2.4, dark);
    }
    final mouthOpen = action == ActionType.talk ||
        action == ActionType.laugh;
    if (mouthOpen) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, headC.dy + 10),
          width: 12,
          height: 7 + sin(phase * pi * 8).abs() * 6,
        ),
        Paint()..color = const Color(0xFF7F1D1D),
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(cx, headC.dy + 6), width: 14, height: 10),
        0.2,
        pi - 0.4,
        false,
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    if (_elder) {
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(cx, headC.dy + 12), width: 22, height: 18),
        0,
        pi,
        false,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );
    }
  }

  void _shadow(Canvas canvas, double cx, double ground, double w) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, ground + 2), width: w * 0.62, height: 12),
      Paint()..color = Colors.black.withOpacity(0.28),
    );
  }

  @override
  bool shouldRepaint(covariant _PuppetPainter old) =>
      old.character != character ||
      old.action != action ||
      old.phase != phase;
}
