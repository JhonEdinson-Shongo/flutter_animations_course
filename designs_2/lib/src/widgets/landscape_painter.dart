import 'dart:math' as math;

import 'package:designs_2/models/destination.dart';
import 'package:flutter/material.dart';

/// Paisaje ilustrado por capas (cielo, sol/luna, montañas lejanas y cercanas).
///
/// [parallax] va de -1 a 1 (distancia de la tarjeta al centro del carrusel).
/// Cada capa se desplaza con un factor distinto: las capas lejanas se mueven
/// más en sentido contrario, así en pantalla parecen moverse más lento y se
/// percibe profundidad.
class LandscapePainter extends CustomPainter {
  LandscapePainter(this.destination, {this.parallax = 0});

  final Destination destination;
  final double parallax;

  static const double _sunFactor = 0.32;
  static const double _farFactor = 0.22;
  static const double _nearFactor = 0.08;

  double _shift(Size size, double factor) => parallax * size.width * factor;

  @override
  void paint(Canvas canvas, Size size) {
    final d = destination;
    final rect = Offset.zero & size;
    final h = size.height;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: d.sky,
        ).createShader(rect),
    );

    if (d.kind == LandscapeKind.aurora) {
      _paintStars(canvas, size);
      _paintAurora(canvas, size);
    }
    _paintSun(canvas, size);

    final farShift = _shift(size, _farFactor);
    final nearShift = _shift(size, _nearFactor);

    switch (d.kind) {
      case LandscapeKind.coast:
        canvas.drawPath(
          _ridge(size,
              baseY: h * 0.72,
              amp: h * 0.14,
              freq: 1.3,
              phase: 0.6,
              shift: farShift),
          Paint()..color = d.far,
        );
        _paintSea(canvas, size, nearShift);
      case LandscapeKind.hills:
        canvas.drawPath(
          _ridge(size,
              baseY: h * 0.66,
              amp: h * 0.22,
              freq: 1.1,
              phase: 0.2,
              shift: farShift),
          Paint()..color = d.far,
        );
        canvas.drawPath(
          _ridge(size,
              baseY: h * 0.88,
              amp: h * 0.18,
              freq: 1.8,
              phase: 0.7,
              shift: nearShift),
          Paint()..color = d.near,
        );
      case LandscapeKind.aurora:
      case LandscapeKind.peaks:
        final far = _ridge(size,
            baseY: h * 0.74,
            amp: h * 0.32,
            freq: 2.2,
            phase: 0.25,
            shift: farShift,
            sharp: true);
        canvas.drawPath(far, Paint()..color = d.far);
        _paintSnowCaps(canvas, size, far, h * 0.74 - h * 0.32 * 0.62);
        canvas.drawPath(
          _ridge(size,
              baseY: h * 0.94,
              amp: h * 0.24,
              freq: 1.5,
              phase: 0.6,
              shift: nearShift,
              sharp: true),
          Paint()..color = d.near,
        );
      case LandscapeKind.dunes:
        canvas.drawPath(
          _ridge(size,
              baseY: h * 0.74,
              amp: h * 0.12,
              freq: 0.9,
              phase: 0.1,
              shift: farShift),
          Paint()..color = d.far,
        );
        final near = _ridge(size,
            baseY: h * 0.92,
            amp: h * 0.20,
            freq: 1.2,
            phase: 0.55,
            shift: nearShift);
        canvas.drawPath(
          near,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.lerp(d.near, Colors.white, 0.25)!, d.near],
            ).createShader(rect),
        );
    }
  }

  /// Silueta de una cordillera. Con [sharp] usa una onda triangular (picos
  /// afilados); si no, una senoidal (colinas suaves). Se dibuja más ancha que
  /// el lienzo para que el desplazamiento de parallax no deje huecos.
  Path _ridge(
    Size size, {
    required double baseY,
    required double amp,
    required double freq,
    required double phase,
    required double shift,
    bool sharp = false,
  }) {
    final w = size.width;
    final path = Path()..moveTo(-w * 0.4, size.height);
    const steps = 80;
    for (var i = 0; i <= steps; i++) {
      final x = -w * 0.4 + w * 1.8 * i / steps;
      final t = (x - shift) / w * freq + phase;
      final double k;
      if (sharp) {
        final frac = t - t.floorToDouble();
        k = (1 - (2 * frac - 1).abs()) * (0.75 + 0.25 * math.sin(t * 2.3));
      } else {
        k = 0.5 + 0.5 * math.sin(t * 2 * math.pi);
      }
      path.lineTo(x, baseY - amp * k);
    }
    path
      ..lineTo(w * 1.4, size.height)
      ..close();
    return path;
  }

  void _paintSun(Canvas canvas, Size size) {
    final isNight = destination.kind == LandscapeKind.aurora;
    final center = Offset(
      size.width * 0.70 + _shift(size, _sunFactor),
      size.height * (isNight ? 0.20 : 0.30),
    );
    final radius = size.shortestSide * (isNight ? 0.06 : 0.10);
    canvas.drawCircle(
      center,
      radius * 3,
      Paint()
        ..shader = RadialGradient(colors: [
          destination.sun.withValues(alpha: 0.45),
          destination.sun.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: center, radius: radius * 3)),
    );
    canvas.drawCircle(center, radius, Paint()..color = destination.sun);
  }

  void _paintStars(Canvas canvas, Size size) {
    final random = math.Random(7);
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.8);
    final shift = _shift(size, _sunFactor);
    for (var i = 0; i < 50; i++) {
      final x =
          random.nextDouble() * size.width * 1.6 - size.width * 0.3 + shift;
      final y = random.nextDouble() * size.height * 0.55;
      canvas.drawCircle(Offset(x, y), random.nextDouble() * 1.4 + 0.3, paint);
    }
  }

  void _paintAurora(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shift = _shift(size, _farFactor);
    for (var band = 0; band < 3; band++) {
      final path = Path();
      for (var i = 0; i <= 40; i++) {
        final x = -w * 0.4 + w * 1.8 * i / 40;
        final y = h * (0.22 + band * 0.07) +
            math.sin((x - shift) / w * 3 + band * 1.3) * h * 0.06;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = destination.accent.withValues(alpha: 0.35 - band * 0.08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * 0.10
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }
  }

  void _paintSea(Canvas canvas, Size size, double shift) {
    final w = size.width;
    final h = size.height;
    final seaRect = Rect.fromLTRB(-w * 0.4, h * 0.72, w * 1.4, h);
    canvas.drawRect(
      seaRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            destination.near,
            Color.lerp(destination.near, Colors.black, 0.35)!
          ],
        ).createShader(seaRect),
    );
    // Reflejo del sol sobre el agua.
    final sunX = w * 0.70 + _shift(size, _sunFactor);
    final shine = Paint()
      ..color = destination.sun.withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final y = h * (0.76 + i * 0.045);
      final half = w * (0.12 - i * 0.018);
      canvas.drawLine(Offset(sunX - half + shift * 0.2, y),
          Offset(sunX + half + shift * 0.2, y), shine);
    }
  }

  void _paintSnowCaps(Canvas canvas, Size size, Path ridge, double snowLine) {
    canvas.save();
    canvas.clipPath(ridge);
    canvas.drawRect(
      Rect.fromLTRB(-size.width, 0, size.width * 2, snowLine),
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(LandscapePainter oldDelegate) =>
      oldDelegate.parallax != parallax ||
      oldDelegate.destination != destination;
}
