import 'dart:math';

import 'package:flutter/material.dart';

class SceneCanvas extends StatelessWidget {
  final String scene;
  final String timeOfDay;
  final String weather;
  final String crowd;
  final double phase;

  const SceneCanvas({
    super.key,
    required this.scene,
    this.timeOfDay = 'نهار',
    this.weather = 'صافي',
    this.crowd = 'بدون',
    this.phase = 0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScenePainter(scene, timeOfDay, weather, crowd, phase),
      size: Size.infinite,
    );
  }
}

class _ScenePainter extends CustomPainter {
  final String scene;
  final String time;
  final String weather;
  final String crowd;
  final double phase;
  _ScenePainter(this.scene, this.time, this.weather, this.crowd, this.phase);

  bool get _night => time == 'ليل' || time == 'نص الليل';
  bool get _sunset => time == 'غروب' || time == 'فجر';

  bool _has(List<String> words) => words.any(scene.contains);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.72;

    // السما
    final skyTop = _night
        ? const Color(0xFF0B1026)
        : _sunset
            ? const Color(0xFF7E3A6B)
            : const Color(0xFF3E9BE9);
    final skyBottom = _night
        ? const Color(0xFF1D2A52)
        : _sunset
            ? const Color(0xFFFF9A56)
            : const Color(0xFFBFE7FF);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [skyTop, skyBottom],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    if (_has(['فضاء', 'قمر', 'كوكب', 'محطة فضاء'])) {
      _space(canvas, size);
      return;
    }
    if (_has(['غرفة', 'صالة', 'مطبخ', 'حمام', 'فصل', 'مكتب', 'عيادة', 'قاعة', 'بدروم', 'بيت', 'شقة'])) {
      _indoor(canvas, size);
      _weatherFx(canvas, size);
      return;
    }

    // شمس أو قمر ونجوم وغيوم
    if (_night) {
      _stars(canvas, size);
      canvas.drawCircle(Offset(w * 0.82, h * 0.16), 22,
          Paint()..color = const Color(0xFFF5F0D8));
      canvas.drawCircle(Offset(w * 0.82 + 10, h * 0.16 - 6), 18,
          Paint()..color = skyTop);
    } else {
      canvas.drawCircle(
        Offset(w * (_sunset ? 0.5 : 0.84), h * (_sunset ? 0.55 : 0.16)),
        _sunset ? 34 : 26,
        Paint()..color = const Color(0xFFFFD93B),
      );
    }
    if (weather != 'صافي' || !_night) _clouds(canvas, size);

    // الأرض حسب المشهد
    var ground = const Color(0xFF58A65C);
    if (_has(['صحراء', 'واحة', 'شاطئ', 'جزيرة'])) ground = const Color(0xFFE8C87E);
    if (_has(['تلج'])) ground = const Color(0xFFF4F8FF);
    if (_has(['شارع', 'طريق', 'مدينة', 'ميدان', 'كبري', 'موقف', 'محطة'])) {
      ground = const Color(0xFF8A8F98);
    }
    if (_has(['بحر', 'نهر', 'بحيرة', 'شلال', 'تحت المية', 'مسبح', 'ميناء'])) {
      ground = const Color(0xFF1E7FB8);
    }
    canvas.drawRect(Rect.fromLTWH(0, horizon, w, h - horizon),
        Paint()..color = ground);

    // عناصر المشهد
    if (_has(['مدينة', 'حي', 'شارع', 'ميدان', 'مول', 'شركة', 'فندق', 'بنك', 'مستشفى', 'جامعة'])) {
      _buildings(canvas, size, horizon);
    }
    if (_has(['قرية', 'بيت', 'حوش', 'كوخ', 'مدرسة', 'دكان', 'بقالة', 'مخبز', 'حلاق', 'جامع', 'كنيسة'])) {
      _houses(canvas, size, horizon);
    }
    if (_has(['سوق', 'مول'])) _market(canvas, size, horizon);
    if (_has(['غابة', 'حديقة', 'مزرعة', 'حقل', 'وادي', 'جزيرة'])) {
      _trees(canvas, size, horizon, dense: scene.contains('غابة'));
    }
    if (_has(['جبل', 'وادي', 'قلعة', 'كهف'])) _mountains(canvas, size, horizon);
    if (_has(['صحراء', 'واحة'])) _desert(canvas, size, horizon);
    if (_has(['بحر', 'شاطئ', 'نهر', 'بحيرة', 'ميناء', 'جزيرة', 'تحت المية'])) {
      _water(canvas, size, horizon);
    }
    if (_has(['شارع', 'طريق', 'كبري', 'مدينة', 'حي'])) {
      _road(canvas, size, horizon);
    }
    if (_has(['مطار', 'طيارة'])) _airport(canvas, size, horizon);
    if (_has(['استاد', 'ملعب'])) _stadium(canvas, size, horizon);
    if (_has(['قلعة', 'قصر'])) _castle(canvas, size, horizon);
    if (_has(['حوش'])) _gate(canvas, size, horizon);

    _crowd(canvas, size, horizon);
    _weatherFx(canvas, size);
  }

  void _stars(Canvas c, Size s) {
    final rnd = Random(7);
    final p = Paint()..color = Colors.white;
    for (var i = 0; i < 70; i++) {
      c.drawCircle(
          Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height * 0.55),
          rnd.nextDouble() * 1.6 + 0.5,
          p);
    }
  }

  void _clouds(Canvas c, Size s) {
    final p = Paint()
      ..color = (_night ? Colors.white24 : Colors.white).withValues(alpha: 0.9);
    for (var i = 0; i < 4; i++) {
      final x = (i * 0.27 + 0.08) * s.width + phase * 12;
      final y = s.height * (0.10 + (i % 2) * 0.07);
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 90, height: 30), p);
      c.drawOval(
          Rect.fromCenter(center: Offset(x + 28, y - 10), width: 60, height: 34), p);
    }
  }

  void _buildings(Canvas c, Size s, double horizon) {
    final rnd = Random(3);
    var x = 0.0;
    while (x < s.width) {
      final bw = 46 + rnd.nextDouble() * 50;
      final bh = s.height * (0.28 + rnd.nextDouble() * 0.34);
      final color = [
        const Color(0xFF5B7DA6),
        const Color(0xFF7A6FA0),
        const Color(0xFF4E7A72),
        const Color(0xFF9A7B5B),
      ][rnd.nextInt(4)];
      c.drawRect(Rect.fromLTWH(x, horizon - bh, bw, bh), Paint()..color = color);
      final win = Paint()
        ..color = _night ? const Color(0xFFFFE28A) : const Color(0xFFD6EEFF);
      for (var wy = horizon - bh + 10; wy < horizon - 14; wy += 20) {
        for (var wx = x + 8; wx < x + bw - 10; wx += 18) {
          if (rnd.nextBool()) c.drawRect(Rect.fromLTWH(wx, wy, 10, 12), win);
        }
      }
      x += bw + 6;
    }
  }

  void _houses(Canvas c, Size s, double horizon) {
    for (var i = 0; i < 3; i++) {
      final x = s.width * (0.06 + i * 0.34);
      final bw = s.width * 0.24;
      final bh = s.height * 0.30;
      c.drawRect(Rect.fromLTWH(x, horizon - bh, bw, bh),
          Paint()..color = const Color(0xFFF2D8A7));
      final roof = Path()
        ..moveTo(x - 8, horizon - bh)
        ..lineTo(x + bw / 2, horizon - bh - 34)
        ..lineTo(x + bw + 8, horizon - bh)
        ..close();
      c.drawPath(roof, Paint()..color = const Color(0xFFB5523C));
      c.drawRect(Rect.fromLTWH(x + bw * 0.4, horizon - 52, 30, 52),
          Paint()..color = const Color(0xFF6B4226));
      c.drawRect(Rect.fromLTWH(x + 14, horizon - bh + 22, 30, 30),
          Paint()..color = _night ? const Color(0xFFFFE28A) : const Color(0xFFBFE7FF));
    }
  }

  void _market(Canvas c, Size s, double horizon) {
    for (var i = 0; i < 4; i++) {
      final x = s.width * (0.04 + i * 0.25);
      c.drawRect(Rect.fromLTWH(x, horizon - 44, 76, 44),
          Paint()..color = const Color(0xFF8A5A33));
      final awning = Path()
        ..moveTo(x - 8, horizon - 44)
        ..lineTo(x + 84, horizon - 44)
        ..lineTo(x + 70, horizon - 72)
        ..lineTo(x + 6, horizon - 72)
        ..close();
      c.drawPath(
          awning,
          Paint()
            ..color = [
              const Color(0xFFE4572E),
              const Color(0xFF2E9E6B),
              const Color(0xFF3E7CB1),
              const Color(0xFFF2B134),
            ][i]);
      for (var j = 0; j < 5; j++) {
        c.drawCircle(Offset(x + 12 + j * 14, horizon - 48), 6,
            Paint()..color = [Colors.red, Colors.orange, Colors.green][j % 3]);
      }
    }
  }

  void _trees(Canvas c, Size s, double horizon, {bool dense = false}) {
    final count = dense ? 9 : 5;
    for (var i = 0; i < count; i++) {
      final x = s.width * (0.05 + i * (0.9 / count));
      final th = s.height * (0.20 + (i % 3) * 0.05);
      c.drawRect(Rect.fromLTWH(x - 4, horizon - th * 0.45, 8, th * 0.45),
          Paint()..color = const Color(0xFF6B4226));
      c.drawCircle(Offset(x, horizon - th * 0.72), th * 0.34,
          Paint()..color = const Color(0xFF2E7D46));
      c.drawCircle(Offset(x - th * 0.22, horizon - th * 0.55), th * 0.24,
          Paint()..color = const Color(0xFF3E9E5C));
      c.drawCircle(Offset(x + th * 0.22, horizon - th * 0.55), th * 0.24,
          Paint()..color = const Color(0xFF359354));
    }
  }

  void _mountains(Canvas c, Size s, double horizon) {
    for (var i = 0; i < 3; i++) {
      final x = s.width * (0.1 + i * 0.36);
      final peak = horizon - s.height * (0.42 + (i % 2) * 0.12);
      final path = Path()
        ..moveTo(x - 110, horizon)
        ..lineTo(x, peak)
        ..lineTo(x + 110, horizon)
        ..close();
      c.drawPath(path, Paint()..color = const Color(0xFF6E7B8B));
      final snow = Path()
        ..moveTo(x - 26, peak + 44)
        ..lineTo(x, peak)
        ..lineTo(x + 26, peak + 44)
        ..lineTo(x + 8, peak + 34)
        ..lineTo(x - 8, peak + 40)
        ..close();
      c.drawPath(snow, Paint()..color = Colors.white);
    }
  }

  void _desert(Canvas c, Size s, double horizon) {
    final dune = Paint()..color = const Color(0xFFDDB36A);
    c.drawOval(
        Rect.fromCenter(
            center: Offset(s.width * 0.22, horizon + 26), width: 340, height: 90),
        dune);
    c.drawOval(
        Rect.fromCenter(
            center: Offset(s.width * 0.82, horizon + 34), width: 380, height: 100),
        Paint()..color = const Color(0xFFE8C87E));
    // نخلة
    final x = s.width * 0.78;
    c.drawRect(Rect.fromLTWH(x - 4, horizon - 86, 8, 86),
        Paint()..color = const Color(0xFF8A5A33));
    final leaf = Paint()
      ..color = const Color(0xFF2E9E5C)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    for (var i = -2; i <= 2; i++) {
      c.drawArc(
          Rect.fromCenter(center: Offset(x + i * 18, horizon - 92), width: 70, height: 44),
          3.4,
          2.2,
          false,
          leaf);
    }
  }

  void _water(Canvas c, Size s, double horizon) {
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    for (var row = 0; row < 3; row++) {
      for (var i = 0; i < 6; i++) {
        final x = s.width * (0.08 + i * 0.16) + (row.isEven ? phase * 14 : -phase * 14);
        final y = horizon + 18 + row * 22;
        c.drawArc(Rect.fromCenter(center: Offset(x, y), width: 52, height: 18),
            0.2, 2.6, false, wave);
      }
    }
    if (scene.contains('تحت المية')) {
      final rnd = Random(5);
      for (var i = 0; i < 26; i++) {
        c.drawCircle(
            Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height),
            2 + rnd.nextDouble() * 5,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.35)
              ..style = PaintingStyle.stroke);
      }
    }
  }

  void _road(Canvas c, Size s, double horizon) {
    final roadTop = horizon + 8;
    c.drawRect(Rect.fromLTWH(0, roadTop, s.width, s.height - roadTop),
        Paint()..color = const Color(0xFF3C4048));
    // خطوط الطريق
    final line = Paint()..color = const Color(0xFFFFD93B);
    for (var x = -40.0; x < s.width; x += 64) {
      c.drawRect(
          Rect.fromLTWH(x + phase * 64, roadTop + (s.height - roadTop) / 2 - 2, 36, 4),
          line);
    }
    // عربات ماشية في الاتجاهين
    _car(c, Offset((phase * 1.3 % 1.2 - 0.1) * s.width, roadTop + 16),
        const Color(0xFFE4572E), 1);
    _car(c, Offset((0.9 - phase * 1.1 % 1.2) * s.width, s.height - 34),
        const Color(0xFF3E7CB1), -1);
    _car(c, Offset((phase * 0.9 + 0.45) % 1.2 * s.width - 40, roadTop + 14),
        const Color(0xFFF2B134), 1);
  }

  void _car(Canvas c, Offset pos, Color color, int dir) {
    c.save();
    c.translate(pos.dx, pos.dy);
    c.scale(dir.toDouble(), 1);
    c.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-34, -16, 68, 20),
            const Radius.circular(7)),
        Paint()..color = color);
    c.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-20, -30, 40, 18),
            const Radius.circular(7)),
        Paint()..color = color);
    c.drawRect(const Rect.fromLTWH(-16, -27, 32, 12),
        Paint()..color = const Color(0xFFBFE7FF));
    final wheel = Paint()..color = Colors.black;
    c.drawCircle(const Offset(-20, 5), 8, wheel);
    c.drawCircle(const Offset(20, 5), 8, wheel);
    c.restore();
  }

  void _airport(Canvas c, Size s, double horizon) {
    c.drawRect(Rect.fromLTWH(0, horizon + 10, s.width, s.height - horizon),
        Paint()..color = const Color(0xFF555B66));
    final x = s.width * (0.15 + phase * 0.6);
    final y = s.height * 0.30;
    final body = Paint()..color = Colors.white;
    c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 150, height: 30), body);
    final wing = Path()
      ..moveTo(x - 6, y)
      ..lineTo(x - 44, y + 40)
      ..lineTo(x - 14, y + 40)
      ..lineTo(x + 16, y + 4)
      ..close();
    c.drawPath(wing, Paint()..color = const Color(0xFF3E7CB1));
    final tail = Path()
      ..moveTo(x - 68, y - 6)
      ..lineTo(x - 92, y - 38)
      ..lineTo(x - 66, y - 38)
      ..lineTo(x - 48, y - 8)
      ..close();
    c.drawPath(tail, Paint()..color = const Color(0xFFE4572E));
  }

  void _stadium(Canvas c, Size s, double horizon) {
    c.drawRect(Rect.fromLTWH(0, horizon - s.height * 0.34, s.width, s.height * 0.34),
        Paint()..color = const Color(0xFF44506B));
    final rnd = Random(9);
    for (var i = 0; i < 260; i++) {
      c.drawCircle(
          Offset(rnd.nextDouble() * s.width,
              horizon - s.height * 0.34 + rnd.nextDouble() * s.height * 0.30),
          3,
          Paint()
            ..color = [Colors.red, Colors.white, Colors.yellow, Colors.blue]
                [rnd.nextInt(4)]);
    }
    c.drawRect(Rect.fromLTWH(0, horizon, s.width, s.height - horizon),
        Paint()..color = const Color(0xFF2E9E5C));
    c.drawLine(Offset(s.width / 2, horizon), Offset(s.width / 2, s.height),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 3);
  }

  void _castle(Canvas c, Size s, double horizon) {
    final x = s.width * 0.32;
    final bw = s.width * 0.36;
    final bh = s.height * 0.44;
    final stone = Paint()..color = const Color(0xFF9AA3B2);
    c.drawRect(Rect.fromLTWH(x, horizon - bh, bw, bh), stone);
    c.drawRect(Rect.fromLTWH(x - 34, horizon - bh - 30, 54, bh + 30), stone);
    c.drawRect(Rect.fromLTWH(x + bw - 20, horizon - bh - 30, 54, bh + 30), stone);
    for (var i = 0; i < 6; i++) {
      c.drawRect(Rect.fromLTWH(x + i * bw / 6, horizon - bh - 16, 18, 16), stone);
    }
    c.drawArc(
        Rect.fromLTWH(x + bw / 2 - 26, horizon - 74, 52, 74), 3.14, 3.14, true,
        Paint()..color = const Color(0xFF4A3423));
    c.drawRect(Rect.fromLTWH(x + bw / 2 - 26, horizon - 40, 52, 40),
        Paint()..color = const Color(0xFF4A3423));
    // علم
    c.drawLine(Offset(x + bw / 2, horizon - bh - 16),
        Offset(x + bw / 2, horizon - bh - 58),
        Paint()
          ..color = Colors.black
          ..strokeWidth = 3);
    final flag = Path()
      ..moveTo(x + bw / 2, horizon - bh - 58)
      ..lineTo(x + bw / 2 + 34, horizon - bh - 48)
      ..lineTo(x + bw / 2, horizon - bh - 38)
      ..close();
    c.drawPath(flag, Paint()..color = const Color(0xFFE4572E));
  }

  void _gate(Canvas c, Size s, double horizon) {
    final x = s.width * 0.72;
    final p = Paint()
      ..color = const Color(0xFF5B7DA6)
      ..strokeWidth = 5;
    c.drawRect(Rect.fromLTWH(x, horizon - 96, 10, 96),
        Paint()..color = const Color(0xFF8A5A33));
    c.drawRect(Rect.fromLTWH(x + 86, horizon - 96, 10, 96),
        Paint()..color = const Color(0xFF8A5A33));
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(x + 12 + i * 18, horizon - 88),
          Offset(x + 12 + i * 18, horizon - 6), p);
    }
    c.drawLine(Offset(x + 6, horizon - 88), Offset(x + 92, horizon - 88), p);
    c.drawLine(Offset(x + 6, horizon - 14), Offset(x + 92, horizon - 14), p);
  }

  void _indoor(Canvas c, Size s) {
    final horizon = s.height * 0.78;
    c.drawRect(Rect.fromLTWH(0, 0, s.width, horizon),
        Paint()..color = _night ? const Color(0xFF3A3F5C) : const Color(0xFFF3E3C2));
    c.drawRect(Rect.fromLTWH(0, horizon, s.width, s.height - horizon),
        Paint()..color = const Color(0xFFB07B4F));
    // شباك
    final wx = s.width * 0.68;
    c.drawRect(Rect.fromLTWH(wx, s.height * 0.12, 110, 110),
        Paint()..color = _night ? const Color(0xFF16204A) : const Color(0xFFBFE7FF));
    final frame = Paint()
      ..color = const Color(0xFF8A5A33)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    c.drawRect(Rect.fromLTWH(wx, s.height * 0.12, 110, 110), frame);
    c.drawLine(Offset(wx + 55, s.height * 0.12),
        Offset(wx + 55, s.height * 0.12 + 110), frame);
    if (_night) {
      c.drawCircle(Offset(wx + 78, s.height * 0.12 + 30), 13,
          Paint()..color = const Color(0xFFF5F0D8));
    } else {
      c.drawCircle(Offset(wx + 78, s.height * 0.12 + 30), 15,
          Paint()..color = const Color(0xFFFFD93B));
    }
    // صورة على الحيطة
    c.drawRect(Rect.fromLTWH(s.width * 0.08, s.height * 0.14, 84, 64),
        Paint()..color = const Color(0xFF7FB069));
    c.drawCircle(Offset(s.width * 0.08 + 62, s.height * 0.14 + 18), 10,
        Paint()..color = const Color(0xFFFFD93B));
    c.drawRect(Rect.fromLTWH(s.width * 0.08, s.height * 0.14, 84, 64), frame);
    // كنبة
    final sofaY = horizon - 54;
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(s.width * 0.06, sofaY, 170, 54),
            const Radius.circular(14)),
        Paint()..color = const Color(0xFF7A4E7E));
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(s.width * 0.06, sofaY - 34, 170, 44),
            const Radius.circular(14)),
        Paint()..color = const Color(0xFF8E5EA3));
    if (scene.contains('مطبخ')) {
      c.drawRect(Rect.fromLTWH(s.width * 0.62, horizon - 70, 150, 70),
          Paint()..color = const Color(0xFFD9DEE6));
      c.drawCircle(Offset(s.width * 0.62 + 38, horizon - 78), 16,
          Paint()..color = Colors.black54);
      c.drawCircle(Offset(s.width * 0.62 + 104, horizon - 78), 16,
          Paint()..color = Colors.black54);
    }
    if (scene.contains('فصل')) {
      c.drawRect(Rect.fromLTWH(s.width * 0.34, s.height * 0.10, 190, 104),
          Paint()..color = const Color(0xFF245C40));
      c.drawRect(Rect.fromLTWH(s.width * 0.34, s.height * 0.10, 190, 104), frame);
    }
    if (scene.contains('حمام')) {
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(s.width * 0.55, horizon - 52, 190, 52),
              const Radius.circular(24)),
          Paint()..color = Colors.white);
      for (var i = 0; i < 8; i++) {
        c.drawCircle(
            Offset(s.width * 0.58 + i * 22, horizon - 58 - (i % 3) * 8), 9,
            Paint()..color = Colors.white.withValues(alpha: 0.85));
      }
    }
  }

  void _space(Canvas c, Size s) {
    c.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
        Paint()..color = const Color(0xFF050816));
    _stars(c, s);
    c.drawCircle(Offset(s.width * 0.78, s.height * 0.30), 52,
        Paint()..color = const Color(0xFF3E7CB1));
    c.drawCircle(Offset(s.width * 0.76, s.height * 0.27), 20,
        Paint()..color = const Color(0xFF2E9E5C));
    c.drawCircle(Offset(s.width * 0.84, s.height * 0.36), 14,
        Paint()..color = const Color(0xFF2E9E5C));
    c.drawCircle(Offset(s.width * 0.18, s.height * 0.72), 64,
        Paint()..color = const Color(0xFFC9CED6));
    final crater = Paint()..color = const Color(0xFFA8AFBA);
    c.drawCircle(Offset(s.width * 0.15, s.height * 0.68), 12, crater);
    c.drawCircle(Offset(s.width * 0.22, s.height * 0.78), 9, crater);
    c.drawCircle(Offset(s.width * 0.12, s.height * 0.80), 7, crater);
  }

  void _crowd(Canvas c, Size s, double horizon) {
    if (crowd == 'بدون') return;
    final rnd = Random(11);
    final count = crowd.contains('طلاب') || crowd.contains('جمهور') ? 14 : 8;
    for (var i = 0; i < count; i++) {
      final x = s.width * (0.04 + i * (0.92 / count)) + rnd.nextDouble() * 10;
      final y = horizon + 26 + (i % 2) * 16;
      final color = [
        const Color(0xFFE4572E),
        const Color(0xFF3E7CB1),
        const Color(0xFF2E9E6B),
        const Color(0xFFF2B134),
        const Color(0xFF8E5EA3),
      ][i % 5];
      c.drawCircle(Offset(x, y - 26), 8, Paint()..color = const Color(0xFFF2C79B));
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 8, y - 18, 16, 30), const Radius.circular(7)),
          Paint()..color = color);
    }
  }

  void _weatherFx(Canvas c, Size s) {
    final rnd = Random(21);
    if (weather == 'مطر' || weather == 'رعد وبرق') {
      final p = Paint()
        ..color = const Color(0xFF7FC4FF).withValues(alpha: 0.8)
        ..strokeWidth = 2;
      for (var i = 0; i < 70; i++) {
        final x = rnd.nextDouble() * s.width;
        final y = (rnd.nextDouble() + phase) % 1 * s.height;
        c.drawLine(Offset(x, y), Offset(x - 5, y + 16), p);
      }
      if (weather == 'رعد وبرق' && phase > 0.45 && phase < 0.55) {
        final bolt = Path()
          ..moveTo(s.width * 0.62, 0)
          ..lineTo(s.width * 0.55, s.height * 0.34)
          ..lineTo(s.width * 0.62, s.height * 0.34)
          ..lineTo(s.width * 0.52, s.height * 0.62)
          ..lineTo(s.width * 0.70, s.height * 0.28)
          ..lineTo(s.width * 0.62, s.height * 0.28)
          ..close();
        c.drawPath(bolt, Paint()..color = const Color(0xFFFFE93B));
      }
    }
    if (weather == 'تلج') {
      final p = Paint()..color = Colors.white;
      for (var i = 0; i < 80; i++) {
        final x = (rnd.nextDouble() + phase * 0.05) % 1 * s.width;
        final y = (rnd.nextDouble() + phase * 0.6) % 1 * s.height;
        c.drawCircle(Offset(x, y), 2 + rnd.nextDouble() * 3, p);
      }
    }
    if (weather == 'قوس قزح') {
      final colors = [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple];
      for (var i = 0; i < colors.length; i++) {
        c.drawArc(
            Rect.fromCenter(
                center: Offset(s.width / 2, s.height * 0.74),
                width: s.width * (0.92 - i * 0.045),
                height: s.height * (1.25 - i * 0.07)),
            3.14,
            3.14,
            false,
            Paint()
              ..color = colors[i].withValues(alpha: 0.75)
              ..strokeWidth = 11
              ..style = PaintingStyle.stroke);
      }
    }
    if (weather == 'ضباب') {
      c.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
          Paint()..color = Colors.white.withValues(alpha: 0.38));
    }
    if (weather == 'عاصفة رملية') {
      c.drawRect(Rect.fromLTWH(0, 0, s.width, s.height),
          Paint()..color = const Color(0xFFD9A45B).withValues(alpha: 0.35));
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.scene != scene ||
      old.time != time ||
      old.weather != weather ||
      old.crowd != crowd ||
      old.phase != phase;
}
