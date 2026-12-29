import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/story_action.dart';
import 'image_puppet.dart';

class SceneCanvas extends StatelessWidget {
  final StoryAction action;
  final double phase;

  const SceneCanvas({super.key, required this.action, required this.phase});

  @override
  Widget build(BuildContext context) {
    final people = <String>[action.character, ...action.others];
    final focusName = action.focus.isEmpty ? action.character : action.focus;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            final zoom = action.camera.contains('قريبة') ? 1.25 : 1.0;
            final pan = action.camera.contains('بتتحرك')
                ? math.sin(phase * math.pi * 2) * w * 0.015
                : 0.0;

            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _NaturalBackground(
                      scene: action.scene,
                      time: action.timeOfDay,
                      weather: action.weather,
                      phase: phase,
                    ),
                  ),
                ),
                if (action.crowd != 'بدون')
                  Positioned(
                    left: w * 0.03,
                    right: w * 0.03,
                    bottom: h * 0.19,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (i) {
                        final bob =
                            math.sin((phase + i * 0.17) * math.pi * 4) * 3;
                        return Transform.translate(
                          offset: Offset(0, bob),
                          child: Icon(Icons.person,
                              size: h * 0.12,
                              color: Colors.black.withOpacity(0.25)),
                        );
                      }),
                    ),
                  ),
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
                              padding: EdgeInsets.only(bottom: h * 0.03),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ImagePuppet(
                                    name: people[i],
                                    action: action,
                                    phase: phase + i * 0.13,
                                    height: h *
                                        (people[i] == focusName ? 0.70 : 0.56),
                                    flip: i.isOdd,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(people[i],
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (action.text.isNotEmpty)
                  Positioned(
                    top: h * 0.03,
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
                                  offset: Offset(0, 3))
                            ],
                          ),
                          child: Text(action.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF222222))),
                        ),
                        CustomPaint(
                            size: const Size(22, 12), painter: _BubbleTail()),
                      ],
                    ),
                  ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20)),
                    child: Text('${action.scene} • ${action.type.label}',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ),
                if (action.effect == 'قلوب')
                  Positioned(
                    top: h * 0.22,
                    right: w * 0.18,
                    child: Icon(Icons.favorite,
                        color: Colors.pinkAccent,
                        size: h *
                            (0.08 + math.sin(phase * 6.28).abs() * 0.03)),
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
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width / 2, size.height)
        ..close(),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NaturalBackground extends CustomPainter {
  final String scene;
  final String time;
  final String weather;
  final double phase;

  _NaturalBackground({
    required this.scene,
    required this.time,
    required this.weather,
    required this.phase,
  });

  bool get indoor => ![
        'شارع', 'طريق', 'مدينة', 'حوش', 'سوق', 'موقف', 'مزرعة', 'نيل',
        'حديقة', 'حارة', 'قرية', 'بحر', 'جبل', 'صحراء'
      ].any(scene.contains);

  Paint _f(Color c) => Paint()..color = c;
  Paint _s(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    if (indoor) {
      _paintIndoor(canvas, size);
    } else {
      _paintOutdoor(canvas, size);
    }
    if (weather.contains('مطر')) {
      for (var i = 0; i < 45; i++) {
        final x = (i * 37.0 + phase * 180) % size.width;
        final y = (i * 53.0 + phase * 260) % size.height;
        canvas.drawLine(Offset(x, y), Offset(x - 5, y + 14),
            _s(Colors.lightBlueAccent.withOpacity(0.75), 2));
      }
    }
    if (weather.contains('غبار')) {
      canvas.drawRect(Offset.zero & size,
          _f(const Color(0xFFD9A441).withOpacity(0.28)));
    }
  }

  void _paintOutdoor(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.72;

    final skyColors = time == 'ليل'
        ? [const Color(0xFF0D1B3E), const Color(0xFF2B3A67)]
        : time == 'غروب'
            ? [
                const Color(0xFF7B4B94),
                const Color(0xFFF2A65A),
                const Color(0xFFFFD9A0)
              ]
            : time == 'عصر'
                ? [const Color(0xFF6EC6E8), const Color(0xFFF7D08A)]
                : [
                    const Color(0xFF4FB3E8),
                    const Color(0xFFBDEBFF),
                    const Color(0xFFF4FBFF)
                  ];
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(Offset.zero & size),
    );

    if (time == 'ليل') {
      for (var i = 0; i < 55; i++) {
        canvas.drawCircle(Offset((i * 61.0) % w, (i * 37.0) % (h * 0.45)),
            1.4, _f(Colors.white.withOpacity(0.85)));
      }
      canvas.drawCircle(Offset(w * 0.86, h * 0.16), h * 0.055,
          _f(const Color(0xFFF4E9C8)));
      canvas.drawCircle(Offset(w * 0.885, h * 0.145), h * 0.048,
          _f(skyColors.first));
    } else {
      final sun = Offset(w * 0.86, time == 'غروب' ? h * 0.48 : h * 0.16);
      canvas.drawCircle(
          sun, h * 0.11, _f(const Color(0xFFFFD93D).withOpacity(0.28)));
      canvas.drawCircle(sun, h * 0.065, _f(const Color(0xFFFFD93D)));
    }

    for (var i = 0; i < 4; i++) {
      final cx = ((i * 0.28 + phase * 0.018) % 1.15 - 0.07) * w;
      final cy = h * (0.10 + i * 0.055);
      final s = h * (0.045 + (i % 2) * 0.018);
      final cloud =
          _f(Colors.white.withOpacity(time == 'ليل' ? 0.18 : 0.92));
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(cx, cy), width: s * 3.4, height: s * 1.25),
          cloud);
      canvas.drawCircle(Offset(cx - s * 0.8, cy - s * 0.25), s * 0.72, cloud);
      canvas.drawCircle(Offset(cx + s * 0.25, cy - s * 0.48), s * 0.9, cloud);
      canvas.drawCircle(Offset(cx + s * 1.0, cy - s * 0.18), s * 0.62, cloud);
    }

    if (time != 'ليل') {
      for (var i = 0; i < 5; i++) {
        final bx = w * (0.18 + i * 0.09) + math.sin(phase * 6.28 + i) * 6;
        final by = h * (0.18 + (i % 3) * 0.045);
        final flap = math.sin(phase * math.pi * 6 + i) * h * 0.012;
        canvas.drawPath(
          Path()
            ..moveTo(bx - h * 0.025, by + flap)
            ..quadraticBezierTo(bx, by - h * 0.018, bx + h * 0.004, by)
            ..quadraticBezierTo(
                bx + h * 0.018, by - h * 0.018, bx + h * 0.038, by + flap),
          _s(const Color(0xFF334155).withOpacity(0.75), 2),
        );
      }
    }

    final hills = Path()..moveTo(0, horizon);
    for (var i = 0; i <= 6; i++) {
      hills.quadraticBezierTo(
        w * (i / 6) + w * 0.06,
        horizon - h * (0.10 + (i % 3) * 0.055),
        w * ((i + 1) / 6),
        horizon,
      );
    }
    hills
      ..lineTo(w, horizon)
      ..close();
    canvas.drawPath(
        hills,
        _f(time == 'ليل'
            ? const Color(0xFF243B4A)
            : const Color(0xFF7FB069).withOpacity(0.75)));

    final isRoad = scene.contains('شارع') ||
        scene.contains('طريق') ||
        scene.contains('مدينة') ||
        scene.contains('موقف');
    final isNile = scene.contains('نيل') || scene.contains('بحر');
    final isDesert = scene.contains('صحراء');

    canvas.drawRect(
      Rect.fromLTWH(0, horizon, w, h - horizon),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isRoad
              ? [const Color(0xFF6B7280), const Color(0xFF3F454D)]
              : isDesert
                  ? [const Color(0xFFE8C47C), const Color(0xFFC99B4A)]
                  : [const Color(0xFF8FCB6B), const Color(0xFF4E944F)],
        ).createShader(Rect.fromLTWH(0, horizon, w, h - horizon)),
    );

    if (isNile) {
      canvas.drawRect(Rect.fromLTWH(0, horizon, w, h * 0.17),
          _f(const Color(0xFF2E86AB)));
      for (var i = 0; i < 18; i++) {
        final x = (i * 47.0 + phase * 55) % w;
        final y = horizon + h * 0.03 + (i % 4) * h * 0.032;
        canvas.drawArc(
            Rect.fromCenter(center: Offset(x, y), width: 34, height: 9),
            0.15 * math.pi,
            0.7 * math.pi,
            false,
            _s(Colors.white.withOpacity(0.65), 2));
      }
      canvas.drawRect(Rect.fromLTWH(0, h * 0.89, w, h * 0.11),
          _f(const Color(0xFFE3C878)));
    }

    if (isRoad) {
      canvas.drawRect(Rect.fromLTWH(0, horizon, w, h * 0.055),
          _f(const Color(0xFFB8BDC4)));
      for (var i = 0; i < 8; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * (i / 8) + 8, h * 0.875, w * 0.065, 6),
              const Radius.circular(3)),
          _f(Colors.white.withOpacity(0.9)),
        );
      }
    }

    if (scene.contains('حارة') ||
        scene.contains('حوش') ||
        scene.contains('قرية') ||
        scene.contains('سوق')) {
      for (var i = 0; i < 4; i++) {
        final x = w * (0.03 + i * 0.25);
        final bw = w * 0.19;
        final bh = h * (0.24 + (i % 2) * 0.06);
        final top = horizon - bh;
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(x, top, bw, bh),
            topLeft: const Radius.circular(8),
            topRight: const Radius.circular(8),
          ),
          _f([
            const Color(0xFFE8C39E),
            const Color(0xFFD9A679),
            const Color(0xFFF2D5A0),
            const Color(0xFFE3B778)
          ][i]),
        );
        canvas.drawRect(Rect.fromLTWH(x - 4, top - 7, bw + 8, 10),
            _f(const Color(0xFF9C6644)));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(
                  x + bw * 0.38, horizon - bh * 0.52, bw * 0.25, bh * 0.52),
              const Radius.circular(5)),
          _f(const Color(0xFF6B4226)),
        );
        canvas.drawRect(
            Rect.fromLTWH(x + bw * 0.12, top + bh * 0.22, bw * 0.20, bh * 0.24),
            _f(time == 'ليل'
                ? const Color(0xFFFFD93D)
                : const Color(0xFF9AD6F5)));
      }
    }

    _palm(canvas, Offset(w * 0.07, horizon + h * 0.03), h * 0.42);
    _palm(canvas, Offset(w * 0.94, horizon + h * 0.03), h * 0.36);
    if (!isRoad) {
      _tree(canvas, Offset(w * 0.20, horizon + h * 0.05), h * 0.30);
      _tree(canvas, Offset(w * 0.82, horizon + h * 0.05), h * 0.26);
    }

    if (!isRoad && !isDesert) {
      for (var i = 0; i < 70; i++) {
        final x = (i * 53.0) % w;
        final y = horizon + h * 0.05 + (i * 29.0) % (h * 0.20);
        canvas.drawLine(Offset(x, y), Offset(x - 3, y - h * 0.025),
            _s(const Color(0xFF2F7D32), 2));
        canvas.drawLine(Offset(x, y), Offset(x + 3, y - h * 0.032),
            _s(const Color(0xFF43A047), 2));
        if (i % 9 == 0) {
          canvas.drawCircle(Offset(x, y - h * 0.035), 3.5,
              _f([Colors.pinkAccent, Colors.amber, Colors.white][i % 3]));
        }
      }
    }
  }

  void _palm(Canvas canvas, Offset base, double height) {
    final top = Offset(base.dx + height * 0.10, base.dy - height);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(
            base.dx + height * 0.02, base.dy - height * 0.55, top.dx, top.dy),
      _s(const Color(0xFF8B5E34), height * 0.045),
    );
    for (var i = 0; i < 8; i++) {
      final a = math.pi * (0.08 + i * 0.12);
      final end = Offset(top.dx + math.cos(a) * height * 0.34,
          top.dy - math.sin(a) * height * 0.20 + height * 0.10);
      canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(
              (top.dx + end.dx) / 2, top.dy - height * 0.16, end.dx, end.dy),
        _s(const Color(0xFF2E8B57), height * 0.022),
      );
    }
    canvas.drawCircle(
        Offset(top.dx - 5, top.dy + 8), 5, _f(const Color(0xFFB7791F)));
    canvas.drawCircle(
        Offset(top.dx + 6, top.dy + 9), 5, _f(const Color(0xFFB7791F)));
  }

  void _tree(Canvas canvas, Offset base, double height) {
    canvas.drawLine(base, Offset(base.dx, base.dy - height * 0.48),
        _s(const Color(0xFF6B4226), height * 0.07));
    final center = Offset(base.dx, base.dy - height * 0.68);
    for (final o in [
      Offset.zero,
      Offset(-height * 0.22, height * 0.10),
      Offset(height * 0.22, height * 0.10),
      Offset(0, -height * 0.20),
    ]) {
      canvas.drawCircle(center + o, height * 0.27,
          _f(const Color(0xFF3E9B4F).withOpacity(0.92)));
    }
    canvas.drawCircle(center + Offset(-height * 0.10, -height * 0.12),
        height * 0.16, _f(const Color(0xFF66BB6A).withOpacity(0.8)));
  }

  void _paintIndoor(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE8C9), Color(0xFFF2C894)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawRect(
        Rect.fromLTWH(0, h * 0.76, w, h * 0.24), _f(const Color(0xFFB07A45)));
    for (var i = 0; i < 9; i++) {
      canvas.drawLine(Offset(w * i / 8, h * 0.76),
          Offset(w * i / 8 - w * 0.05, h), _s(Colors.black12, 2));
    }
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w / 2, h * 0.92),
            width: w * 0.55,
            height: h * 0.13),
        _f(const Color(0xFFB23A6D).withOpacity(0.75)));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w / 2, h * 0.92),
            width: w * 0.42,
            height: h * 0.09),
        _f(const Color(0xFFF4D35E).withOpacity(0.8)));

    final win = Rect.fromLTWH(w * 0.05, h * 0.08, w * 0.24, h * 0.46);
    canvas.drawRRect(RRect.fromRectAndRadius(win, const Radius.circular(10)),
        _f(const Color(0xFF9AD6F5)));
    canvas.drawCircle(
        Offset(win.right - 28, win.top + 30), 17, _f(const Color(0xFFFFD93D)));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(win.left + win.width * 0.42, win.bottom - 18),
            width: win.width * 1.15,
            height: 55),
        _f(const Color(0xFF66BB6A)));
    canvas.drawRRect(RRect.fromRectAndRadius(win, const Radius.circular(10)),
        _s(Colors.white, 7));
    canvas.drawLine(Offset(win.center.dx, win.top),
        Offset(win.center.dx, win.bottom), _s(Colors.white, 5));
    canvas.drawPath(
      Path()
        ..moveTo(win.left - 8, win.top - 6)
        ..lineTo(win.left + win.width * 0.30, win.top - 6)
        ..quadraticBezierTo(win.left + win.width * 0.12, win.center.dy,
            win.left + win.width * 0.28, win.bottom + 12)
        ..lineTo(win.left - 8, win.bottom + 12)
        ..close(),
      _f(const Color(0xFFB23A6D).withOpacity(0.9)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(win.right, win.top + 20)
        ..lineTo(w * 0.62, h * 0.82)
        ..lineTo(w * 0.38, h * 0.86)
        ..lineTo(win.left + 20, win.bottom)
        ..close(),
      _f(const Color(0xFFFFF3B0).withOpacity(0.20)),
    );

    final pic = Rect.fromLTWH(w * 0.76, h * 0.10, w * 0.17, h * 0.27);
    canvas.drawRRect(RRect.fromRectAndRadius(pic, const Radius.circular(6)),
        _f(const Color(0xFFBDEBFF)));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(pic.center.dx, pic.bottom - 12),
            width: pic.width,
            height: 42),
        _f(const Color(0xFF66BB6A)));
    canvas.drawRRect(RRect.fromRectAndRadius(pic, const Radius.circular(6)),
        _s(const Color(0xFF8B5E34), 6));

    _tree(canvas, Offset(w * 0.90, h * 0.80), h * 0.34);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.865, h * 0.80)
        ..lineTo(w * 0.935, h * 0.80)
        ..lineTo(w * 0.92, h * 0.92)
        ..lineTo(w * 0.88, h * 0.92)
        ..close(),
      _f(const Color(0xFFC0392B)),
    );
  }

  @override
  bool shouldRepaint(covariant _NaturalBackground old) =>
      old.phase != phase || old.scene != scene || old.time != time;
}
