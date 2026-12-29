import 'package:flutter/material.dart';

class SceneCanvas extends StatelessWidget {
  final String scene;
  const SceneCanvas({super.key, required this.scene});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _ScenePainter(scene),
    );
  }
}

class _ScenePainter extends CustomPainter {
  final String scene;
  _ScenePainter(this.scene);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.68;

    final sky = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF7DD3FC), Color(0xFFE0F2FE)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, horizon));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, horizon), sky);

    canvas.drawCircle(Offset(w * 0.85, h * 0.14), 26,
        Paint()..color = const Color(0xFFFDE047));

    final groundColor = scene == 'نيل'
        ? const Color(0xFFD6B25E)
        : const Color(0xFFC89B6A);
    canvas.drawRect(Rect.fromLTWH(0, horizon, w, h - horizon),
        Paint()..color = groundColor);

    switch (scene) {
      case 'دكان':
        _shop(canvas, w, h, horizon);
        break;
      case 'سوق':
        _market(canvas, w, h, horizon);
        break;
      case 'نيل':
        _nile(canvas, w, h, horizon);
        break;
      case 'مكتب':
        _office(canvas, w, h, horizon);
        break;
      case 'مدرسة':
        _school(canvas, w, h, horizon);
        break;
      default:
        _house(canvas, w, h, horizon);
    }
  }

  void _house(Canvas c, double w, double h, double horizon) {
    final wall = Paint()..color = const Color(0xFFFDE68A);
    c.drawRect(Rect.fromLTWH(w * 0.06, horizon - 130, w * 0.42, 130), wall);
    final roof = Path()
      ..moveTo(w * 0.03, horizon - 130)
      ..lineTo(w * 0.27, horizon - 185)
      ..lineTo(w * 0.51, horizon - 130)
      ..close();
    c.drawPath(roof, Paint()..color = const Color(0xFF92400E));
    c.drawRect(Rect.fromLTWH(w * 0.22, horizon - 78, 38, 78),
        Paint()..color = const Color(0xFF78350F));
    c.drawRect(Rect.fromLTWH(w * 0.10, horizon - 105, 34, 34),
        Paint()..color = const Color(0xFF38BDF8));
    _tree(c, w * 0.78, horizon);
    _zeer(c, w * 0.60, horizon + 26);
  }

  void _shop(Canvas c, double w, double h, double horizon) {
    c.drawRect(Rect.fromLTWH(w * 0.08, horizon - 150, w * 0.84, 150),
        Paint()..color = const Color(0xFFFEF3C7));
    for (var i = 0; i < 8; i++) {
      c.drawRect(
        Rect.fromLTWH(w * 0.08 + i * w * 0.105, horizon - 168, w * 0.105, 26),
        Paint()
          ..color = i.isEven
              ? const Color(0xFFDC2626)
              : Colors.white,
      );
    }
    c.drawRect(Rect.fromLTWH(w * 0.16, horizon - 105, w * 0.68, 12),
        Paint()..color = const Color(0xFF92400E));
    final colors = [
      const Color(0xFFEF4444),
      const Color(0xFF22C55E),
      const Color(0xFFF59E0B),
      const Color(0xFF3B82F6),
    ];
    for (var i = 0; i < 10; i++) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.18 + i * w * 0.064, horizon - 132, 18, 27),
          const Radius.circular(3),
        ),
        Paint()..color = colors[i % colors.length],
      );
    }
    c.drawRect(Rect.fromLTWH(w * 0.14, horizon - 52, w * 0.72, 52),
        Paint()..color = const Color(0xFFB45309));
  }

  void _market(Canvas c, double w, double h, double horizon) {
    _stall(c, w * 0.05, horizon, const Color(0xFFDC2626));
    _stall(c, w * 0.38, horizon, const Color(0xFF16A34A));
    _stall(c, w * 0.71, horizon, const Color(0xFF2563EB));
  }

  void _stall(Canvas c, double x, double horizon, Color color) {
    c.drawRect(Rect.fromLTWH(x, horizon - 58, 86, 58),
        Paint()..color = const Color(0xFF92400E));
    final top = Path()
      ..moveTo(x - 8, horizon - 92)
      ..lineTo(x + 43, horizon - 128)
      ..lineTo(x + 94, horizon - 92)
      ..close();
    c.drawPath(top, Paint()..color = color);
    for (var i = 0; i < 5; i++) {
      c.drawCircle(Offset(x + 14 + i * 15, horizon - 66), 8,
          Paint()..color = const Color(0xFFF97316));
    }
  }

  void _nile(Canvas c, double w, double h, double horizon) {
    c.drawRect(Rect.fromLTWH(0, horizon - 46, w, h - horizon + 46),
        Paint()..color = const Color(0xFF0284C7));
    final wave = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var r = 0; r < 3; r++) {
      for (var i = 0; i < 6; i++) {
        c.drawArc(
          Rect.fromLTWH(14 + i * w / 6, horizon - 24 + r * 30, 34, 12),
          0,
          3.14,
          false,
          wave,
        );
      }
    }
    final boat = Path()
      ..moveTo(w * 0.58, horizon + 18)
      ..lineTo(w * 0.90, horizon + 18)
      ..lineTo(w * 0.84, horizon + 42)
      ..lineTo(w * 0.64, horizon + 42)
      ..close();
    c.drawPath(boat, Paint()..color = const Color(0xFF78350F));
    c.drawRect(Rect.fromLTWH(w * 0.72, horizon - 62, 5, 80),
        Paint()..color = const Color(0xFF451A03));
    final sail = Path()
      ..moveTo(w * 0.74, horizon - 60)
      ..lineTo(w * 0.74, horizon + 12)
      ..lineTo(w * 0.88, horizon + 12)
      ..close();
    c.drawPath(sail, Paint()..color = Colors.white);
    _palm(c, w * 0.14, horizon - 30);
  }

  void _office(Canvas c, double w, double h, double horizon) {
    c.drawRect(Rect.fromLTWH(0, 0, w, horizon),
        Paint()..color = const Color(0xFFE7E5E4));
    c.drawRect(Rect.fromLTWH(w * 0.62, 26, w * 0.30, 110),
        Paint()..color = const Color(0xFF7DD3FC));
    c.drawRect(Rect.fromLTWH(w * 0.08, horizon - 62, w * 0.58, 16),
        Paint()..color = const Color(0xFF92400E));
    c.drawRect(Rect.fromLTWH(w * 0.12, horizon - 46, 14, 46),
        Paint()..color = const Color(0xFF78350F));
    c.drawRect(Rect.fromLTWH(w * 0.58, horizon - 46, 14, 46),
        Paint()..color = const Color(0xFF78350F));
    c.drawRect(Rect.fromLTWH(w * 0.28, horizon - 104, 62, 42),
        Paint()..color = const Color(0xFF111827));
    c.drawRect(Rect.fromLTWH(w * 0.28 + 4, horizon - 100, 54, 34),
        Paint()..color = const Color(0xFF38BDF8));
  }

  void _school(Canvas c, double w, double h, double horizon) {
    c.drawRect(Rect.fromLTWH(w * 0.10, horizon - 150, w * 0.80, 150),
        Paint()..color = const Color(0xFFFDE68A));
    c.drawRect(Rect.fromLTWH(w * 0.10, horizon - 172, w * 0.80, 24),
        Paint()..color = const Color(0xFFDC2626));
    for (var i = 0; i < 4; i++) {
      c.drawRect(
          Rect.fromLTWH(w * 0.16 + i * w * 0.19, horizon - 122, 42, 48),
          Paint()..color = const Color(0xFF38BDF8));
    }
    c.drawRect(Rect.fromLTWH(w * 0.45, horizon - 72, 44, 72),
        Paint()..color = const Color(0xFF78350F));
    _tree(c, w * 0.06, horizon + 10);
  }

  void _tree(Canvas c, double x, double ground) {
    c.drawRect(Rect.fromLTWH(x - 6, ground - 78, 12, 78),
        Paint()..color = const Color(0xFF78350F));
    final leaf = Paint()..color = const Color(0xFF16A34A);
    c.drawCircle(Offset(x, ground - 112), 42, leaf);
    c.drawCircle(Offset(x - 34, ground - 88), 30, leaf);
    c.drawCircle(Offset(x + 34, ground - 88), 30, leaf);
  }

  void _palm(Canvas c, double x, double ground) {
    final trunk = Paint()
      ..color = const Color(0xFF92400E)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(x, ground), Offset(x + 18, ground - 118), trunk);
    final leaf = Paint()
      ..color = const Color(0xFF16A34A)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final top = Offset(x + 18, ground - 118);
    for (final dx in [-52.0, -28.0, 0.0, 28.0, 52.0]) {
      c.drawLine(top, Offset(top.dx + dx, top.dy - 22 + dx.abs() * 0.35), leaf);
    }
  }

  void _zeer(Canvas c, double x, double ground) {
    final clay = Paint()..color = const Color(0xFFB45309);
    final body = Path()
      ..moveTo(x - 12, ground - 52)
      ..quadraticBezierTo(x - 30, ground - 26, x - 16, ground)
      ..lineTo(x + 16, ground)
      ..quadraticBezierTo(x + 30, ground - 26, x + 12, ground - 52)
      ..close();
    c.drawPath(body, clay);
    c.drawOval(Rect.fromCenter(
        center: Offset(x, ground - 52), width: 28, height: 10),
        Paint()..color = const Color(0xFF92400E));
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => old.scene != scene;
}
