import 'dart:math' as math;

import 'package:designs_2/models/destination.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Capa de partículas animadas (gaviotas, pétalos, nieve, viento, arena).
///
/// Usa un [Ticker] que solo actualiza un [ValueNotifier] con el tiempo
/// transcurrido; el painter escucha ese notifier para repintarse sin
/// reconstruir widgets. Respeta "reducir movimiento" del sistema.
class WeatherLayer extends StatefulWidget {
  const WeatherLayer(
      {super.key, required this.kind, this.shootingStars = false});

  final WeatherKind kind;
  final bool shootingStars;

  @override
  State<WeatherLayer> createState() => _WeatherLayerState();
}

class _WeatherLayerState extends State<WeatherLayer>
    with SingleTickerProviderStateMixin {
  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(
    (elapsed) =>
        _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion && _ticker.isActive) {
      _ticker.stop();
    } else if (!reduceMotion && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: WeatherPainter(
          kind: widget.kind,
          time: _time,
          shootingStars: widget.shootingStars,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _Particle {
  const _Particle(this.x, this.y, this.speed, this.size, this.phase);

  /// Valores normalizados (0..1) salvo [phase], en radianes.
  final double x;
  final double y;
  final double speed;
  final double size;
  final double phase;
}

/// Cada partícula es una función del tiempo: no hay estado que actualizar
/// por frame, solo se calcula su posición con `t`.
class WeatherPainter extends CustomPainter {
  WeatherPainter({
    required this.kind,
    required this.time,
    this.shootingStars = false,
  }) : super(repaint: time);

  final WeatherKind kind;
  final ValueListenable<double> time;
  final bool shootingStars;

  static final Map<WeatherKind, List<_Particle>> _cache = {};

  static List<_Particle> _particlesFor(WeatherKind kind) {
    return _cache.putIfAbsent(kind, () {
      final count = switch (kind) {
        WeatherKind.birds => 6,
        WeatherKind.petals => 26,
        WeatherKind.snow => 70,
        WeatherKind.wind => 14,
        WeatherKind.sand => 60,
      };
      final random = math.Random(kind.index * 97 + 13);
      return [
        for (var i = 0; i < count; i++)
          _Particle(
            random.nextDouble(),
            random.nextDouble(),
            random.nextDouble(),
            random.nextDouble(),
            random.nextDouble() * math.pi * 2,
          ),
      ];
    });
  }

  static double _wrap(double v) => v - v.floorToDouble();

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final scale = (size.shortestSide / 320).clamp(0.5, 1.6);
    final particles = _particlesFor(kind);
    switch (kind) {
      case WeatherKind.snow:
        _paintSnow(canvas, size, t, scale, particles);
      case WeatherKind.petals:
        _paintPetals(canvas, size, t, scale, particles);
      case WeatherKind.birds:
        _paintBirds(canvas, size, t, scale, particles);
      case WeatherKind.wind:
        _paintWind(canvas, size, t, particles);
      case WeatherKind.sand:
        _paintSand(canvas, size, t, scale, particles);
    }
    if (shootingStars) _paintShootingStar(canvas, size, t);
  }

  void _paintSnow(
      Canvas canvas, Size size, double t, double scale, List<_Particle> ps) {
    final paint = Paint();
    for (final p in ps) {
      final y = _wrap(p.y + t * (0.04 + 0.06 * p.speed));
      final x = _wrap(
          p.x + t * 0.005 + math.sin(t * (0.6 + p.speed) + p.phase) * 0.02);
      paint.color = Colors.white.withValues(alpha: 0.55 + 0.35 * p.size);
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        (0.8 + p.size * 2.2) * scale,
        paint,
      );
    }
  }

  void _paintPetals(
      Canvas canvas, Size size, double t, double scale, List<_Particle> ps) {
    final paint = Paint()
      ..color = const Color(0xFFFFC8D8).withValues(alpha: 0.9);
    for (final p in ps) {
      final y = _wrap(p.y + t * (0.035 + 0.04 * p.speed));
      final x = _wrap(p.x + t * 0.03 + math.sin(t * 1.2 + p.phase) * 0.04);
      final s = (5 + p.size * 5) * scale;
      canvas
        ..save()
        ..translate(x * size.width, y * size.height)
        ..rotate(t * (1 + 2 * p.speed) + p.phase)
        // El escalado en X con coseno simula que el pétalo gira en 3D.
        ..scale(math.cos(t * 2 + p.phase), 1)
        ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: s, height: s * 0.6),
            paint)
        ..restore();
    }
  }

  void _paintBirds(
      Canvas canvas, Size size, double t, double scale, List<_Particle> ps) {
    final paint = Paint()
      ..color = const Color(0xFF2B2D42).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * scale
      ..strokeCap = StrokeCap.round;
    for (final p in ps) {
      final x =
          (_wrap(p.x + t * (0.025 + 0.02 * p.speed)) * 1.3 - 0.15) * size.width;
      final y = (0.12 + p.y * 0.28) * size.height +
          math.sin(t * 1.3 + p.phase) * size.height * 0.015;
      final s = (6 + p.size * 6) * scale;
      final flap = math.sin(t * (7 + 3 * p.speed) + p.phase);
      final wingY = y - s * 0.35 * flap - s * 0.1;
      final path = Path()
        ..moveTo(x - s, wingY)
        ..quadraticBezierTo(x - s * 0.45, y - s * 0.45, x, y)
        ..quadraticBezierTo(x + s * 0.45, y - s * 0.45, x + s, wingY);
      canvas.drawPath(path, paint);
    }
  }

  void _paintWind(Canvas canvas, Size size, double t, List<_Particle> ps) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (final p in ps) {
      final x =
          (_wrap(p.x + t * (0.18 + 0.22 * p.speed)) * 1.5 - 0.25) * size.width;
      final y = (0.15 + p.y * 0.6) * size.height;
      final length = (0.06 + 0.1 * p.size) * size.width;
      final wobble = math.sin(t * 3 + p.phase) * 3;
      paint.color = Colors.white.withValues(alpha: 0.18 + 0.25 * p.size);
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + length / 2, y + wobble, x + length, y),
        paint,
      );
    }
  }

  void _paintSand(
      Canvas canvas, Size size, double t, double scale, List<_Particle> ps) {
    final paint = Paint()
      ..color = const Color(0xFFFFE3B3).withValues(alpha: 0.75);
    for (final p in ps) {
      final x =
          (_wrap(p.x + t * (0.10 + 0.25 * p.speed)) * 1.2 - 0.1) * size.width;
      final y = (0.58 + p.y * 0.42) * size.height +
          math.sin(t * 2.5 + p.phase) * size.height * 0.012;
      canvas.drawCircle(Offset(x, y), (0.6 + p.size * 1.4) * scale, paint);
    }
  }

  /// Una estrella fugaz cada 7 s, en tres posiciones que se alternan.
  void _paintShootingStar(Canvas canvas, Size size, double t) {
    const cycle = 7.0;
    final local = t % cycle;
    if (local > 0.9) return;
    final k = local / 0.9;
    final variant = (t ~/ cycle) % 3;
    final start =
        Offset(size.width * (0.1 + 0.15 * variant), size.height * 0.06);
    final direction = Offset(size.width * 0.5, size.height * 0.2);
    final head = start + direction * k;
    final tail = start + direction * math.max(0, k - 0.25);
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 1 - k),
        ]).createShader(Rect.fromPoints(tail, head)),
    );
  }

  @override
  bool shouldRepaint(WeatherPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.time != time ||
      oldDelegate.shootingStars != shootingStars;
}
