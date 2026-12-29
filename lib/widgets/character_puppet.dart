import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/story_action.dart';

class CharacterPuppet extends StatelessWidget {
  final String name;
  final StoryAction action;
  final double phase;
  final double height;
  final bool flip;

  const CharacterPuppet({
    super.key,
    required this.name,
    required this.action,
    required this.phase,
    this.height = 220,
    this.flip = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * 0.52,
      height: height,
      child: CustomPaint(
        painter: _PuppetPainter(
          name: name,
          action: action,
          phase: phase,
          flip: flip,
        ),
      ),
    );
  }
}

class _PuppetPainter extends CustomPainter {
  final String name;
  final StoryAction action;
  final double phase;
  final bool flip;

  _PuppetPainter({
    required this.name,
    required this.action,
    required this.phase,
    required this.flip,
  });

  bool get isFemale =>
      name.contains('زوجة') ||
      name.contains('سارة') ||
      name.contains('أم') ||
      name.contains('بنت') ||
      name.contains('دكتورة') ||
      name.contains('معلمة') ||
      name.contains('جدة') ||
      name.contains('حاجة') ||
      name.contains('ممرضة');

  bool get isChild =>
      name.contains('طفل') ||
      name.contains('عمر') ||
      name.contains('ولد') ||
      name.contains('بنت صغيرة') ||
      name.contains('تلميذ');

  bool get isOld =>
      name.contains('جد') ||
      name.contains('حاج') ||
      name.contains('عجوز') ||
      name.contains('كبير');

  Color get skin {
    final tones = [
      const Color(0xFF8D5524),
      const Color(0xFFA0662C),
      const Color(0xFF6F4518),
      const Color(0xFFB07A45),
    ];
    return tones[name.hashCode.abs() % tones.length];
  }

  Color get shirt {
    switch (action.outfit) {
      case 'بيجامة نوم':
        return const Color(0xFF7EC8E3);
      case 'بدلة رسمية':
        return const Color(0xFF2F3E63);
      case 'جلابية بيضاء':
        return Colors.white;
      case 'جلابية ملونة':
        return const Color(0xFF2E8B72);
      case 'زي دكتور':
        return Colors.white;
      case 'زي مدرسة':
        return const Color(0xFF3E7CB1);
      case 'عباية':
        return const Color(0xFF222222);
      case 'توب سوداني':
        return const Color(0xFFB23A6D);
      case 'فستان':
        return const Color(0xFFE56B9F);
      case 'زي شغل':
        return const Color(0xFFF2A541);
      case 'زي رياضة':
        return const Color(0xFF35B558);
      default:
        final colors = [
          const Color(0xFFF2A541),
          const Color(0xFF3E7CB1),
          const Color(0xFF35B558),
          const Color(0xFFB23A6D),
        ];
        return colors[name.hashCode.abs() % colors.length];
    }
  }

  Color get pants =>
      action.outfit == 'بيجامة نوم'
          ? const Color(0xFF5B8DB8)
          : const Color(0xFF34495E);

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final t = phase * math.pi * 2;
    final walking = action.type == ActionType.walk ||
        action.type == ActionType.run;
    final speed = action.type == ActionType.run ? 2.2 : 1.2;
    final swing = walking ? math.sin(t * speed) : math.sin(t) * 0.12;
    final bob = walking ? math.sin(t * speed * 2).abs() * -h * 0.012 : 0.0;
    final sleeping = action.type == ActionType.sleep ||
        action.type == ActionType.wake;

    canvas.save();
    if (flip) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    canvas.translate(0, bob);

    final headR = h * (isChild ? 0.115 : 0.105);
    final headY = h * 0.14;
    final neckY = headY + headR * 0.92;
    final shoulderY = h * 0.30;
    final hipY = h * (isChild ? 0.58 : 0.60);
    final footY = h * 0.97;
    final shoulderW = w * (isChild ? 0.30 : 0.36);
    final hipW = w * 0.27;

    // ظل الأرض
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(cx, h * 0.985),
          width: w * 0.72,
          height: h * 0.035),
      _fill(Colors.black.withOpacity(0.18)),
    );

    final longDress = isFemale &&
        (action.outfit == 'عباية' ||
            action.outfit == 'توب سوداني' ||
            action.outfit == 'فستان' ||
            action.outfit == 'جلابية بيضاء');
    final jalabiya = action.outfit.contains('جلابية');

    // الرجلين
    if (!longDress && !jalabiya) {
      for (final side in [-1.0, 1.0]) {
        final hip = Offset(cx + side * hipW * 0.55, hipY);
        final knee = Offset(
            cx + side * hipW * 0.62 + swing * side * w * 0.10, h * 0.79);
        final foot = Offset(
            cx + side * hipW * 0.66 - swing * side * w * 0.13, footY);
        final leg = Path()
          ..moveTo(hip.dx, hip.dy)
          ..lineTo(knee.dx, knee.dy)
          ..lineTo(foot.dx, foot.dy);
        canvas.drawPath(leg, _stroke(pants, w * 0.17));
        canvas.drawPath(leg, _stroke(Colors.black.withOpacity(0.12), w * 0.17));
        // الحذاء
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(foot.dx + w * 0.045, footY),
                width: w * 0.24,
                height: h * 0.035),
            Radius.circular(h * 0.018),
          ),
          _fill(const Color(0xFF222222)),
        );
        canvas.drawRect(
          Rect.fromCenter(
              center: Offset(foot.dx + w * 0.045, footY + h * 0.016),
              width: w * 0.24,
              height: h * 0.008),
          _fill(Colors.white),
        );
      }
    }

    // الجسم والملابس
    final bodyBottom = (longDress || jalabiya) ? h * 0.95 : hipY + h * 0.03;
    final body = Path()
      ..moveTo(cx - shoulderW, shoulderY)
      ..quadraticBezierTo(cx, shoulderY - h * 0.035, cx + shoulderW, shoulderY)
      ..lineTo(cx + (longDress || jalabiya ? hipW * 1.35 : hipW), bodyBottom)
      ..quadraticBezierTo(cx, bodyBottom + h * 0.02,
          cx - (longDress || jalabiya ? hipW * 1.35 : hipW), bodyBottom)
      ..close();
    canvas.drawPath(body, _fill(shirt));
    canvas.drawPath(body, _stroke(Colors.black.withOpacity(0.20), 2));

    // تظليل جنب الجسم
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(
      Rect.fromLTWH(cx + shoulderW * 0.35, shoulderY, shoulderW, h),
      _fill(Colors.black.withOpacity(0.10)),
    );
    canvas.drawRect(
      Rect.fromLTWH(cx - shoulderW, shoulderY, shoulderW * 0.35, h),
      _fill(Colors.white.withOpacity(0.14)),
    );
    canvas.restore();

    // ياقة وأزرار وجيب
    final collar = Path()
      ..moveTo(cx - w * 0.13, shoulderY - h * 0.005)
      ..lineTo(cx, shoulderY + h * 0.075)
      ..lineTo(cx + w * 0.13, shoulderY - h * 0.005)
      ..lineTo(cx + w * 0.07, shoulderY - h * 0.025)
      ..lineTo(cx, shoulderY + h * 0.035)
      ..lineTo(cx - w * 0.07, shoulderY - h * 0.025)
      ..close();
    canvas.drawPath(
        collar, _fill(Color.lerp(shirt, Colors.black, 0.22)!));
    if (action.outfit == 'بدلة رسمية') {
      final tie = Path()
        ..moveTo(cx - w * 0.045, shoulderY + h * 0.03)
        ..lineTo(cx + w * 0.045, shoulderY + h * 0.03)
        ..lineTo(cx + w * 0.025, hipY - h * 0.04)
        ..lineTo(cx, hipY)
        ..lineTo(cx - w * 0.025, hipY - h * 0.04)
        ..close();
      canvas.drawPath(tie, _fill(const Color(0xFFC0392B)));
    } else {
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(cx, shoulderY + h * (0.11 + i * 0.09)),
            w * 0.022, _fill(Colors.white.withOpacity(0.9)));
      }
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx - shoulderW * 0.48, shoulderY + h * 0.15),
            width: w * 0.16,
            height: h * 0.07),
        const Radius.circular(4),
      ),
      _stroke(Colors.black.withOpacity(0.25), 2),
    );

    // اليدين بكوع وكف
    void arm(double side, double angle) {
      final shoulder = Offset(cx + side * shoulderW * 0.92, shoulderY + h * 0.03);
      final elbow = Offset(
        shoulder.dx + side * w * 0.16 + math.sin(angle) * w * 0.10,
        shoulder.dy + h * 0.16,
      );
      final hand = Offset(
        elbow.dx + side * w * 0.05 + math.sin(angle + 0.6) * w * 0.14,
        elbow.dy + h * 0.15 + math.cos(angle) * h * 0.03,
      );
      final upper = Path()
        ..moveTo(shoulder.dx, shoulder.dy)
        ..lineTo(elbow.dx, elbow.dy);
      canvas.drawPath(upper, _stroke(shirt, w * 0.155));
      final fore = Path()
        ..moveTo(elbow.dx, elbow.dy)
        ..lineTo(hand.dx, hand.dy);
      canvas.drawPath(fore, _stroke(skin, w * 0.105));
      canvas.drawCircle(hand, w * 0.075, _fill(skin));
      for (var i = -1; i <= 1; i++) {
        canvas.drawLine(
          hand,
          Offset(hand.dx + i * w * 0.035, hand.dy + h * 0.035),
          _stroke(skin, w * 0.028),
        );
      }
    }

    var leftAngle = swing;
    var rightAngle = -swing;
    if (action.type == ActionType.wave ||
        action.type == ActionType.open ||
        action.type == ActionType.point) {
      rightAngle = -2.4 + math.sin(t * 2) * 0.35;
    }
    if (action.type == ActionType.phone) rightAngle = -2.9;
    if (action.type == ActionType.drink ||
        action.type == ActionType.eat) {
      rightAngle = -2.55 + math.sin(t) * 0.12;
    }
    if (action.type == ActionType.hug ||
        action.type == ActionType.carry) {
      leftAngle = 1.25;
      rightAngle = -1.25;
    }
    arm(-1, leftAngle);
    arm(1, rightAngle);

    // الرقبة والودنين
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, neckY), width: w * 0.17, height: h * 0.09),
        Radius.circular(w * 0.05),
      ),
      _fill(Color.lerp(skin, Colors.black, 0.12)!),
    );
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(cx + side * headR * 0.98, headY + headR * 0.08),
            width: headR * 0.34,
            height: headR * 0.48),
        _fill(skin),
      );
    }

    // الوش
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(cx, headY),
          width: headR * 1.82,
          height: headR * 2.05),
      _fill(skin),
    );
    // خدود
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(cx + side * headR * 0.55, headY + headR * 0.42),
            width: headR * 0.42,
            height: headR * 0.24),
        _fill(const Color(0xFFE88B7D).withOpacity(0.35)),
      );
    }

    // الشعر أو الطرحة أو الطاقية
    if (isFemale) {
      final hijab = action.outfit == 'عباية'
          ? const Color(0xFF333333)
          : const Color(0xFFF4D35E);
      final cover = Path()
        ..moveTo(cx - headR * 1.08, headY + headR * 1.25)
        ..quadraticBezierTo(cx - headR * 1.25, headY - headR * 1.25, cx,
            headY - headR * 1.22)
        ..quadraticBezierTo(cx + headR * 1.25, headY - headR * 1.25,
            cx + headR * 1.08, headY + headR * 1.25)
        ..quadraticBezierTo(cx, headY + headR * 0.82,
            cx - headR * 1.08, headY + headR * 1.25)
        ..close();
      canvas.drawPath(cover, _fill(hijab));
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(cx, headY + headR * 0.05),
            width: headR * 1.55,
            height: headR * 1.85),
        _fill(skin),
      );
    } else {
      final hairColor =
          isOld ? const Color(0xFFDDDDDD) : const Color(0xFF1B120B);
      final hair = Path()
        ..moveTo(cx - headR * 0.95, headY - headR * 0.18)
        ..quadraticBezierTo(cx - headR * 0.95, headY - headR * 1.18, cx,
            headY - headR * 1.08)
        ..quadraticBezierTo(cx + headR * 0.95, headY - headR * 1.18,
            cx + headR * 0.95, headY - headR * 0.18)
        ..quadraticBezierTo(cx + headR * 0.45, headY - headR * 0.52, cx,
            headY - headR * 0.38)
        ..quadraticBezierTo(cx - headR * 0.45, headY - headR * 0.52,
            cx - headR * 0.95, headY - headR * 0.18)
        ..close();
      canvas.drawPath(hair, _fill(hairColor));
      if (action.outfit.contains('جلابية') || isOld) {
        canvas.drawArc(
          Rect.fromCenter(
              center: Offset(cx, headY - headR * 0.28),
              width: headR * 1.85,
              height: headR * 1.35),
          math.pi,
          math.pi,
          false,
          _stroke(Colors.white, headR * 0.34),
        );
      }
      if (isOld) {
        canvas.drawArc(
          Rect.fromCenter(
              center: Offset(cx, headY + headR * 0.48),
              width: headR * 1.15,
              height: headR * 1.25),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          _stroke(const Color(0xFFEEEEEE), headR * 0.28),
        );
      }
    }

    // الحواجب والعيون
    final blink = (phase % 1) > 0.96 || sleeping;
    final worried = action.emotion == 'قلقان' ||
        action.emotion == 'خايف' ||
        action.emotion == 'زعلان';
    for (final side in [-1.0, 1.0]) {
      final eye = Offset(cx + side * headR * 0.36, headY + headR * 0.02);
      canvas.drawLine(
        Offset(eye.dx - headR * 0.22,
            eye.dy - headR * (worried ? 0.30 : 0.38)),
        Offset(eye.dx + headR * 0.22,
            eye.dy - headR * (worried ? 0.42 : 0.38)),
        _stroke(const Color(0xFF1B120B), headR * 0.09),
      );
      if (blink) {
        canvas.drawArc(
          Rect.fromCenter(
              center: eye, width: headR * 0.42, height: headR * 0.28),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          _stroke(const Color(0xFF1B120B), headR * 0.07),
        );
      } else {
        canvas.drawOval(
          Rect.fromCenter(
              center: eye, width: headR * 0.40, height: headR * 0.50),
          _fill(Colors.white),
        );
        canvas.drawCircle(
            Offset(eye.dx + headR * 0.04, eye.dy + headR * 0.03),
            headR * 0.13,
            _fill(const Color(0xFF2B1A0E)));
        canvas.drawCircle(
            Offset(eye.dx + headR * 0.09, eye.dy - headR * 0.03),
            headR * 0.045,
            _fill(Colors.white));
        canvas.drawArc(
          Rect.fromCenter(
              center: eye, width: headR * 0.42, height: headR * 0.52),
          math.pi * 1.05,
          math.pi * 0.9,
          false,
          _stroke(const Color(0xFF1B120B), headR * 0.055),
        );
      }
    }

    // الأنف
    canvas.drawPath(
      Path()
        ..moveTo(cx + headR * 0.03, headY + headR * 0.14)
        ..quadraticBezierTo(cx + headR * 0.17, headY + headR * 0.38, cx,
            headY + headR * 0.43),
      _stroke(Color.lerp(skin, Colors.black, 0.28)!, headR * 0.065),
    );

    // الخشم
    final talking = action.text.isNotEmpty &&
        (action.type == ActionType.talk ||
            action.type == ActionType.phone ||
            action.type == ActionType.laugh);
    final mouthOpen = talking ? (math.sin(t * 3).abs() * 0.5 + 0.25) : 0.0;
    if (action.emotion == 'زعلان' || action.emotion == 'تعبان') {
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(cx, headY + headR * 0.82),
            width: headR * 0.72,
            height: headR * 0.55),
        math.pi * 1.15,
        math.pi * 0.7,
        false,
        _stroke(const Color(0xFF5B2418), headR * 0.08),
      );
    } else if (mouthOpen > 0) {
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(cx, headY + headR * 0.62),
            width: headR * 0.58,
            height: headR * (0.25 + mouthOpen * 0.45)),
        _fill(const Color(0xFF6E2418)),
      );
      canvas.drawRect(
        Rect.fromCenter(
            center: Offset(cx, headY + headR * 0.50),
            width: headR * 0.48,
            height: headR * 0.13),
        _fill(Colors.white),
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(cx, headY + headR * 0.38),
            width: headR * 0.82,
            height: headR * 0.68),
        0.18 * math.pi,
        0.64 * math.pi,
        false,
        _stroke(const Color(0xFF5B2418), headR * 0.085),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PuppetPainter old) =>
      old.phase != phase || old.action != action || old.name != name;
}
