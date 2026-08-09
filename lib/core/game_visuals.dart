import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Shared 3D-style visuals for in-game UI and Flame canvas rendering.
class GameVisuals {
  GameVisuals._();

  static Color _lighten(Color c, [double t = 0.28]) => Color.lerp(c, Colors.white, t)!;
  static Color _darken(Color c, [double t = 0.28]) => Color.lerp(c, Colors.black, t)!;

  static BoxDecoration raisedBox({
    required Color color,
    double radius = 14,
    double depth = 5,
    bool pressed = false,
    Border? border,
    bool lite = false,
  }) {
    if (lite) {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: border ?? Border.all(color: _darken(color, 0.12).withValues(alpha: 0.35)),
        color: pressed ? _darken(color, 0.06) : color,
      );
    }
    final top = _lighten(color, 0.32);
    final mid = color;
    final bottom = _darken(color, 0.22);
    final d = pressed ? depth * 0.35 : depth;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: border,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: pressed ? [mid, bottom] : [top, mid, bottom],
        stops: pressed ? const [0, 1] : const [0, 0.55, 1],
      ),
      boxShadow: pressed
          ? null
          : [
              BoxShadow(color: _darken(color, 0.35).withValues(alpha: 0.3), blurRadius: 4, offset: Offset(0, d * 0.6)),
            ],
    );
  }

  // Cached paints for Flame render loops — never allocate per frame.
  static final shadowPaint = Paint()..color = const Color(0x33000000);
  static final foodPaint = Paint()..color = const Color(0xFFFB7185);
  static final snakeHeadPaint = Paint()..color = const Color(0xFF6366F1);
  static final snakeBodyPaint = Paint()..color = const Color(0xFF818CF8);
  static final pipePaint = Paint()..color = const Color(0xFF22C55E);
  static final birdPaint = Paint()..color = const Color(0xFFFBBF24);
  static final paddlePaint = Paint()..color = const Color(0xFF818CF8);
  static final ballPaint = Paint()..color = Colors.white;
  static final groundPaint = Paint()..color = const Color(0xFF86EFAC);
  static final groundLinePaint = Paint()
    ..color = const Color(0xFF4ADE80)
    ..strokeWidth = 2;
  static final dinoPaint = Paint()..color = const Color(0xFF44403C);
  static final obstaclePaint = Paint()..color = const Color(0xFF78716C);

  static void drawFastRRect(Canvas canvas, RRect rrect, Paint paint, {double lift = 2}) {
    if (lift > 0) {
      canvas.drawRRect(rrect.shift(Offset(0, lift)), shadowPaint);
    }
    canvas.drawRRect(rrect, paint);
  }

  static void drawFastCircle(Canvas canvas, Offset center, double radius, Paint paint, {double lift = 2}) {
    if (lift > 0) {
      canvas.drawCircle(center + Offset(0, lift), radius, shadowPaint);
    }
    canvas.drawCircle(center, radius, paint);
  }

  static BoxDecoration insetWell({double radius = 16, Color? color}) {
    final base = color ?? TgColors.board;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_darken(base, 0.15), base, _lighten(base, 0.08)],
      ),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 4), spreadRadius: -2),
        BoxShadow(color: Colors.white.withValues(alpha: 0.06), blurRadius: 1, offset: const Offset(-1, -1)),
      ],
    );
  }

  static void drawRaisedRRect(Canvas canvas, RRect rrect, Color color, {double depth = 4, bool pressed = false}) {
    final d = pressed ? depth * 0.4 : depth;
    final rect = rrect.outerRect;
    final shifted = rrect.shift(Offset(0, d));
    canvas.drawRRect(shifted, Paint()..color = _darken(color, 0.35).withValues(alpha: 0.35));

    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_lighten(color), color, _darken(color)],
        ).createShader(rect),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(rect.left + 2, rect.top + 2, rect.width - 4, math.max(4, rect.height * 0.38)),
        Radius.circular(rrect.tlRadiusX * 0.55),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.2),
    );
  }

  static void drawSphere(Canvas canvas, Offset center, double radius, Color color, {bool pressed = false}) {
    final r = radius * (pressed ? 0.9 : 1);
    final c = pressed ? center + const Offset(0, 2) : center;
    canvas.drawCircle(
      c + Offset(0, radius * 0.18),
      r,
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 1.05,
          colors: [_lighten(color, 0.5), color, _darken(color, 0.3)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(c + Offset(-r * 0.28, -r * 0.32), r * 0.17, Paint()..color = Colors.white.withValues(alpha: 0.65));
  }

  static void drawSky(Canvas canvas, Size size, {Color top = const Color(0xFFBAE6FD), Color bottom = const Color(0xFFE0F2FE)}) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  static void drawGround(Canvas canvas, double y, double width, {Color grass = const Color(0xFF86EFAC), Color dirt = const Color(0xFFCBD5E1)}) {
    canvas.drawRect(
      Rect.fromLTWH(0, y, width, 999),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [grass, dirt],
        ).createShader(Rect.fromLTWH(0, y, width, 48)),
    );
    canvas.drawLine(Offset(0, y), Offset(width, y), Paint()..color = _darken(grass, 0.2)..strokeWidth = 2);
  }
}

class TgRaisedTile extends StatelessWidget {
  final Color color;
  final Widget? child;
  final double radius;
  final bool pressed;
  final VoidCallback? onTap;

  const TgRaisedTile({
    super.key,
    required this.color,
    this.child,
    this.radius = 12,
    this.pressed = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      decoration: GameVisuals.raisedBox(color: color, radius: radius, pressed: pressed, lite: true),
      alignment: Alignment.center,
      child: child,
    );
    if (onTap == null) return tile;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: tile);
  }
}

class TgFlipCard extends StatelessWidget {
  final bool showFront;
  final Color backColor;
  final Color frontColor;
  final Widget front;
  final Widget back;
  final double radius;
  final VoidCallback? onTap;

  const TgFlipCard({
    super.key,
    required this.showFront,
    required this.backColor,
    required this.frontColor,
    required this.front,
    required this.back,
    this.radius = 14,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: showFront ? 0.0 : 1.0),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        builder: (context, value, _) {
          final angle = value * math.pi;
          final isBack = angle >= math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: isBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _face(back, backColor),
                  )
                : _face(front, frontColor),
          );
        },
      ),
    );
  }

  Widget _face(Widget child, Color color) {
    return Container(
      decoration: GameVisuals.raisedBox(color: color, radius: radius, lite: true),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class Tg3dButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const Tg3dButton({super.key, required this.icon, required this.onTap, this.color = TgColors.accentDeep});

  @override
  State<Tg3dButton> createState() => _Tg3dButtonState();
}

class _Tg3dButtonState extends State<Tg3dButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        width: 52,
        height: 52,
        decoration: GameVisuals.raisedBox(color: widget.color, radius: 14, pressed: _pressed, depth: 5),
        alignment: Alignment.center,
        child: Icon(widget.icon, color: Colors.white, size: 28),
      ),
    );
  }
}
