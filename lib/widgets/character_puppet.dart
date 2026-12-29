import 'dart:math';

import 'package:flutter/material.dart';

import '../models/story_action.dart';

class CharacterPuppet extends StatelessWidget {
  final String character;
  final ActionType action;
  final double phase;
  final String outfit;
  final String emotion;

  const CharacterPuppet({
    super.key,
    required this.character,
    required this.action,
    required this.phase,
    this.outfit = 'عادية',
    this.emotion = 'عادي',
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PuppetPainter(character, action, phase, outfit, emotion),
      size: Size.infinite,
    );
  }
}

class _PuppetPainter extends CustomPainter {
  final String character;
  final ActionType action;
  final double phase;
  final String outfit;
  final String emotion;
  _PuppetPainter(
      this.character, this.action, this.phase, this.outfit, this.emotion);

  bool get _female =>
      character.contains('أم') ||
      character.contains('حاجة') ||
      character.contains('سارة') ||
      character.contains('فاطمة') ||
      character.contains('هدى') ||
      character.contains('ندى') ||
      character.contains('ليلى') ||
      character.contains('مريم') ||
      character.contains('نور') ||
      character.contains('معلمة') ||
      character.contains('دكتورة') ||
      character.contains('عروسة') ||
      character.contains('ملكة') ||
      character.contains('أميرة') ||
      outfit.contains('فستان') ||
      outfit.contains('توب') ||
      outfit.contains('عباية') ||
      outfit.contains('حجاب');

  bool get _child =>
      character.contains('طفل') || character.contains('عمر') && outfit.contains('مدرسة');

  bool get _old =>
      character.contains('حاج') || character.contains('عجوز') || character.contains('جد');

  Color get _clothes {
    if (outfit.contains('مدرسة')) return const Color(0xFF2E5E8C);
    if (outfit.contains('بدلة رسمية') || outfit.contains('عريس')) {
      return const Color(0xFF2B2D42);
    }
    if (outfit.contains('بيجامة')) return const Color(0xFF8ECAE6);
    if (outfit.contains('جلابية')) return Colors.white;
    if (outfit.contains('عباية')) return Colors.black87;
    if (outfit.contains('توب')) return const Color(0xFFD94F70);
    if (outfit.contains('فستان عروسة')) return Colors.white;
    if (outfit.contains('فستان')) return const Color(0xFFE4572E);
    if (outfit.contains('رياضية') || outfit.contains('كورة')) {
      return const Color(0xFF2E9E6B);
    }
    if (outfit.contains('دكتور')) return Colors.white;
    if (outfit.contains('شرطي')) return const Color(0xFF274C77);
    if (outfit.contains('جندي')) return const Color(0xFF556B2F);
    if (outfit.contains('طيار')) return const Color(0xFF1D3557);
    if (outfit.contains('طباخ')) return Colors.white;
    if (outfit.contains('مزارع')) return const Color(0xFF8A5A33);
    if (outfit.contains('ملكي')) return const Color(0xFF7B2D8B);
    if (outfit.contains('بطل خارق')) return const Color(0xFFD90429);
    if (outfit.contains('قرصان')) return const Color(0xFF6B4226);
    if (outfit.contains('فضاء')) return const Color(0xFFE8ECF1);
    if (outfit.contains('غوص')) return const Color(0xFF023047);
    if (outfit.contains('سباحة')) return const Color(0xFF219EBC);
    if (outfit.contains('شتاء')) return const Color(0xFF9D4EDD);
    if (outfit.contains('مطر')) return const Color(0xFFFFD93B);
    if (outfit.contains('مهرج')) return const Color(0xFFFF70A6);
    final colors = [
      const Color(0xFF3E7CB1),
      const Color(0xFFE4572E),
      const Color(0xFF2E9E6B),
      const Color(0xFFF2B134),
      const Color(0xFF8E5EA3),
      const Color(0xFF2A9D8F),
    ];
    return colors[character.hashCode.abs() % colors.length];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = phase * pi * 2;
    final moving = action == ActionType.walk ||
        action == ActionType.run ||
        action == ActionType.enter ||
        action == ActionType.exit ||
        action == ActionType.dance;
    final speed = action == ActionType.run ? 3 : 2;
    final swing = moving ? sin(t * speed) : 0.0;
    var bob = moving ? (sin(t * speed * 2)).abs() * -4 : sin(t) * 1.5;
    if (action == ActionType.jump) bob = -sin(phase * pi) * 42;
    if (action == ActionType.fall) bob = phase * 30;

    final scale = _child ? 0.78 : 1.0;
    final cx = w / 2;
    final ground = h - 6;
    final hipY = ground - h * 0.42 * scale + bob;
    final shoulderY = hipY - h * 0.30 * scale;
    final headR = w * 0.21 * ( _child ? 1.15 : 1);
    final headC = Offset(cx, shoulderY - headR - 4);

    final skin = Paint()..color = const Color(0xFFF2C79B);
    final clothes = Paint()..color = _clothes;
    final pants = Paint()
      ..color = outfit.contains('جلابية') || outfit.contains('فستان') || outfit.contains('توب') || outfit.contains('عباية')
          ? _clothes
          : const Color(0xFF33415C);
    final limb = Paint()
      ..color = _clothes
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;
    final legPaint = Paint()
      ..color = pants.color
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    if (action == ActionType.sleep) {
      canvas.save();
      canvas.translate(cx, ground - 26);
      canvas.rotate(-0.12);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(-w * 0.42, -20, w * 0.84, 42),
              const Radius.circular(20)),
          clothes);
      canvas.drawCircle(Offset(-w * 0.38, -14), headR * 0.9, skin);
      _face(canvas, Offset(-w * 0.38, -14), headR * 0.9, sleeping: true);
      canvas.restore();
      return;
    }

    // الرجلين
    final sitting = action == ActionType.sit ||
        action == ActionType.drive ||
        action == ActionType.getIn ||
        action == ActionType.eat && false;
    if (sitting) {
      canvas.drawLine(Offset(cx - 10, hipY), Offset(cx - 26, hipY + 22), legPaint);
      canvas.drawLine(Offset(cx - 26, hipY + 22), Offset(cx - 24, ground), legPaint);
      canvas.drawLine(Offset(cx + 10, hipY), Offset(cx + 28, hipY + 22), legPaint);
      canvas.drawLine(Offset(cx + 28, hipY + 22), Offset(cx + 30, ground), legPaint);
    } else if (action == ActionType.swim) {
      canvas.drawLine(Offset(cx - 10, hipY),
          Offset(cx - 22 + swing * 14, ground - 8), legPaint);
      canvas.drawLine(Offset(cx + 10, hipY),
          Offset(cx + 22 - swing * 14, ground - 8), legPaint);
    } else {
      canvas.drawLine(Offset(cx - 10, hipY),
          Offset(cx - 14 + swing * 20, ground), legPaint);
      canvas.drawLine(Offset(cx + 10, hipY),
          Offset(cx + 14 - swing * 20, ground), legPaint);
    }
    // جزمة
    final shoe = Paint()..color = Colors.black87;
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(cx - 14 + swing * 20, ground), width: 24, height: 10),
        shoe);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(cx + 14 - swing * 20, ground), width: 24, height: 10),
        shoe);

    // الجسم
    final dressLike = _female &&
        (outfit.contains('فستان') ||
            outfit.contains('توب') ||
            outfit.contains('عباية') ||
            outfit.contains('جلابية'));
    if (dressLike || outfit.contains('جلابية')) {
      final path = Path()
        ..moveTo(cx - 20, shoulderY)
        ..lineTo(cx + 20, shoulderY)
        ..lineTo(cx + 34, ground - 16)
        ..lineTo(cx - 34, ground - 16)
        ..close();
      canvas.drawPath(path, clothes);
    } else {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - 24, shoulderY, 48, hipY - shoulderY + 12),
              const Radius.circular(14)),
          clothes);
    }
    if (outfit.contains('بدلة رسمية') || outfit.contains('عريس')) {
      canvas.drawRect(Rect.fromLTWH(cx - 7, shoulderY + 4, 14, 34),
          Paint()..color = Colors.white);
      canvas.drawRect(Rect.fromLTWH(cx - 3, shoulderY + 8, 6, 30),
          Paint()..color = const Color(0xFFD90429));
    }
    if (outfit.contains('بطل خارق')) {
      final cape = Path()
        ..moveTo(cx - 22, shoulderY)
        ..lineTo(cx - 52, ground - 30)
        ..lineTo(cx - 8, ground - 44)
        ..close();
      canvas.drawPath(cape, Paint()..color = const Color(0xFF9D0208));
    }

    // اليدين حسب الحركة
    Offset leftHand;
    Offset rightHand;
    final armLen = h * 0.26 * scale;
    switch (action) {
      case ActionType.wave:
      case ActionType.greet:
        leftHand = Offset(cx - 34, shoulderY + armLen);
        rightHand = Offset(cx + 38 + sin(t * 3) * 10, shoulderY - armLen * 0.85);
        break;
      case ActionType.talk:
      case ActionType.teach:
      case ActionType.sing:
        leftHand = Offset(cx - 36, shoulderY + armLen * 0.55 + sin(t * 2) * 8);
        rightHand = Offset(cx + 36, shoulderY + armLen * 0.55 - sin(t * 2) * 8);
        break;
      case ActionType.drive:
      case ActionType.getIn:
        leftHand = Offset(cx + 26, shoulderY + armLen * 0.55);
        rightHand = Offset(cx + 40, shoulderY + armLen * 0.75);
        break;
      case ActionType.eat:
      case ActionType.drink:
        leftHand = Offset(cx - 30, shoulderY + armLen * 0.8);
        rightHand = Offset(cx + 14, headC.dy + headR * 0.75 + sin(t * 2) * 4);
        break;
      case ActionType.phone:
        leftHand = Offset(cx - 32, shoulderY + armLen);
        rightHand = Offset(cx + headR + 2, headC.dy);
        break;
      case ActionType.hug:
      case ActionType.carry:
        leftHand = Offset(cx + 34, shoulderY + armLen * 0.45);
        rightHand = Offset(cx + 42, shoulderY + armLen * 0.75);
        break;
      case ActionType.clap:
      case ActionType.celebrate:
      case ActionType.dance:
        leftHand = Offset(cx - 36, shoulderY - armLen * 0.7 + sin(t * 3) * 8);
        rightHand = Offset(cx + 36, shoulderY - armLen * 0.7 - sin(t * 3) * 8);
        break;
      case ActionType.open:
      case ActionType.close:
      case ActionType.push:
      case ActionType.point:
        leftHand = Offset(cx - 30, shoulderY + armLen * 0.8);
        rightHand = Offset(cx + 46, shoulderY + 12);
        break;
      case ActionType.read:
      case ActionType.write:
      case ActionType.learn:
        leftHand = Offset(cx - 18, shoulderY + armLen * 0.75);
        rightHand = Offset(cx + 20, shoulderY + armLen * 0.75 + sin(t * 3) * 3);
        break;
      case ActionType.shower:
        leftHand = Offset(cx - 20, headC.dy - headR * 0.6 + sin(t * 3) * 6);
        rightHand = Offset(cx + 20, headC.dy - headR * 0.6 - sin(t * 3) * 6);
        break;
      case ActionType.dress:
        leftHand = Offset(cx - 38, shoulderY - 8 + sin(t * 2) * 10);
        rightHand = Offset(cx + 38, shoulderY - 8 - sin(t * 2) * 10);
        break;
      case ActionType.kick:
      case ActionType.throwBall:
        leftHand = Offset(cx - 38, shoulderY + armLen * 0.5);
        rightHand = Offset(cx + 42, shoulderY - armLen * 0.4);
        break;
      case ActionType.pray:
        leftHand = Offset(cx - 8, shoulderY + armLen * 0.62);
        rightHand = Offset(cx + 8, shoulderY + armLen * 0.62);
        break;
      case ActionType.hide:
        leftHand = Offset(cx - 12, headC.dy);
        rightHand = Offset(cx + 12, headC.dy);
        break;
      default:
        leftHand = Offset(cx - 34 + swing * 14, shoulderY + armLen);
        rightHand = Offset(cx + 34 - swing * 14, shoulderY + armLen);
    }
    canvas.drawLine(Offset(cx - 20, shoulderY + 8), leftHand, limb);
    canvas.drawLine(Offset(cx + 20, shoulderY + 8), rightHand, limb);
    canvas.drawCircle(leftHand, 7, skin);
    canvas.drawCircle(rightHand, 7, skin);

    // الراس والشعر
    canvas.drawCircle(headC, headR, skin);
    final hairColor = _old ? Colors.grey.shade300 : const Color(0xFF2B2118);
    if (outfit.contains('حجاب') || outfit.contains('توب') || outfit.contains('عباية')) {
      canvas.drawArc(
          Rect.fromCircle(center: headC, radius: headR + 5), 3.14, 3.14, true,
          Paint()..color = _clothes);
      canvas.drawRect(
          Rect.fromLTWH(headC.dx - headR - 5, headC.dy - 2, 12, headR * 1.7),
          Paint()..color = _clothes);
      canvas.drawRect(
          Rect.fromLTWH(headC.dx + headR - 7, headC.dy - 2, 12, headR * 1.7),
          Paint()..color = _clothes);
    } else if (_female) {
      canvas.drawArc(Rect.fromCircle(center: headC, radius: headR + 2), 3.14,
          3.14, true, Paint()..color = hairColor);
      canvas.drawRect(
          Rect.fromLTWH(headC.dx - headR - 2, headC.dy - 4, 13, headR * 2.1),
          Paint()..color = hairColor);
      canvas.drawRect(
          Rect.fromLTWH(headC.dx + headR - 11, headC.dy - 4, 13, headR * 2.1),
          Paint()..color = hairColor);
    } else {
      canvas.drawArc(Rect.fromCircle(center: headC, radius: headR), 3.3, 2.8,
          true, Paint()..color = hairColor);
    }
    if (_old && !_female) {
      canvas.drawArc(
          Rect.fromCircle(center: Offset(headC.dx, headC.dy + 6), radius: headR * 0.92),
          0.3,
          2.5,
          false,
          Paint()
            ..color = Colors.grey.shade300
            ..strokeWidth = 9
            ..style = PaintingStyle.stroke);
    }
    if (outfit.contains('طباخ')) {
      canvas.drawRect(
          Rect.fromLTWH(headC.dx - headR * 0.8, headC.dy - headR - 20, headR * 1.6, 24),
          Paint()..color = Colors.white);
      canvas.drawCircle(Offset(headC.dx, headC.dy - headR - 20), headR * 0.75,
          Paint()..color = Colors.white);
    }
    if (outfit.contains('شرطي') || outfit.contains('طيار') || outfit.contains('مزارع')) {
      canvas.drawArc(Rect.fromCircle(center: headC, radius: headR + 2), 3.14,
          3.14, true, Paint()..color = _clothes);
      canvas.drawRect(
          Rect.fromLTWH(headC.dx, headC.dy - headR * 0.35, headR + 14, 7),
          Paint()..color = _clothes);
    }
    if (outfit.contains('ملكي')) {
      final crown = Path()
        ..moveTo(headC.dx - 18, headC.dy - headR + 4)
        ..lineTo(headC.dx - 18, headC.dy - headR - 16)
        ..lineTo(headC.dx - 6, headC.dy - headR - 4)
        ..lineTo(headC.dx, headC.dy - headR - 20)
        ..lineTo(headC.dx + 8, headC.dy - headR - 4)
        ..lineTo(headC.dx + 18, headC.dy - headR - 16)
        ..lineTo(headC.dx + 18, headC.dy - headR + 4)
        ..close();
      canvas.drawPath(crown, Paint()..color = const Color(0xFFFFD93B));
    }

    _face(canvas, headC, headR);
  }

  void _face(Canvas canvas, Offset c, double r, {bool sleeping = false}) {
    final eye = Paint()..color = Colors.black87;
    final closed = sleeping || emotion == 'نعسان' || action == ActionType.sleep;
    if (closed) {
      final p = Paint()
        ..color = Colors.black87
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke;
      canvas.drawArc(
          Rect.fromCenter(center: Offset(c.dx - r * 0.36, c.dy), width: 13, height: 9),
          0.2, 2.7, false, p);
      canvas.drawArc(
          Rect.fromCenter(center: Offset(c.dx + r * 0.36, c.dy), width: 13, height: 9),
          0.2, 2.7, false, p);
    } else {
      final big = emotion == 'متفاجئ' || emotion == 'خايف';
      canvas.drawCircle(Offset(c.dx - r * 0.36, c.dy - 2), big ? 4.6 : 3.4, eye);
      canvas.drawCircle(Offset(c.dx + r * 0.36, c.dy - 2), big ? 4.6 : 3.4, eye);
    }
    // حواجب
    final brow = Paint()
      ..color = Colors.black87
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    if (emotion == 'غضبان') {
      canvas.drawLine(Offset(c.dx - r * 0.55, c.dy - r * 0.38),
          Offset(c.dx - r * 0.18, c.dy - r * 0.22), brow);
      canvas.drawLine(Offset(c.dx + r * 0.55, c.dy - r * 0.38),
          Offset(c.dx + r * 0.18, c.dy - r * 0.22), brow);
    } else if (emotion == 'زعلان' || emotion == 'قلقان') {
      canvas.drawLine(Offset(c.dx - r * 0.55, c.dy - r * 0.22),
          Offset(c.dx - r * 0.18, c.dy - r * 0.38), brow);
      canvas.drawLine(Offset(c.dx + r * 0.55, c.dy - r * 0.22),
          Offset(c.dx + r * 0.18, c.dy - r * 0.38), brow);
    }
    // خدود
    if (emotion == 'خجلان' || emotion == 'فرحان' || emotion == 'عاشق') {
      final blush = Paint()..color = const Color(0xFFFF9AA2).withValues(alpha: 0.8);
      canvas.drawCircle(Offset(c.dx - r * 0.58, c.dy + r * 0.28), 6, blush);
      canvas.drawCircle(Offset(c.dx + r * 0.58, c.dy + r * 0.28), 6, blush);
    }
    // خشم
    final mouth = Paint()
      ..color = const Color(0xFF8C4A32)
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final talking = action == ActionType.talk ||
        action == ActionType.teach ||
        action == ActionType.sing ||
        action == ActionType.phone ||
        action == ActionType.laugh;
    if (talking) {
      final open = 5 + sin(phase * pi * 8).abs() * 6;
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(c.dx, c.dy + r * 0.42), width: 15, height: open * 1.6),
          Paint()..color = const Color(0xFF7A2E2E));
    } else if (emotion == 'زعلان' || emotion == 'غضبان' || action == ActionType.cry) {
      canvas.drawArc(
          Rect.fromCenter(
              center: Offset(c.dx, c.dy + r * 0.62), width: 24, height: 18),
          3.5, 2.4, false, mouth);
      if (action == ActionType.cry) {
        final tear = Paint()..color = const Color(0xFF5BC0EB);
        canvas.drawCircle(Offset(c.dx - r * 0.4, c.dy + r * 0.3), 3.6, tear);
        canvas.drawCircle(Offset(c.dx + r * 0.4, c.dy + r * 0.42), 3.6, tear);
      }
    } else if (emotion == 'متفاجئ') {
      canvas.drawCircle(Offset(c.dx, c.dy + r * 0.45), 6,
          Paint()..color = const Color(0xFF7A2E2E));
    } else {
      canvas.drawArc(
          Rect.fromCenter(
              center: Offset(c.dx, c.dy + r * 0.28), width: 26, height: 20),
          0.3, 2.5, false, mouth);
    }
  }

  @override
  bool shouldRepaint(_PuppetPainter old) =>
      old.character != character ||
      old.action != action ||
      old.phase != phase ||
      old.outfit != outfit ||
      old.emotion != emotion;
}
