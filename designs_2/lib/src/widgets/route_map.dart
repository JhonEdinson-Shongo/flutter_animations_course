import 'dart:math' as math;
import 'dart:ui';

import 'package:designs_2/src/themes/app_theme.dart';
import 'package:flutter/material.dart';

/// Geometría de la ruta: une las paradas con arcos (curvas cuadráticas) y
/// guarda en qué fracción del recorrido total cae cada parada.
class RouteGeometry {
  factory RouteGeometry(List<Offset> normalizedPoints, Size size) {
    final points = [
      for (final p in normalizedPoints)
        Offset(p.dx * size.width, p.dy * size.height),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    final distances = <double>[0];
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      final direction = b - a;
      final normal = Offset(-direction.dy, direction.dx) / direction.distance;
      final bend = (i.isOdd ? 1 : -1) * direction.distance * 0.22;
      final control = (a + b) / 2 + normal * bend;
      path.quadraticBezierTo(control.dx, control.dy, b.dx, b.dy);
      distances.add(_lengthOf(path));
    }
    final metric = path.computeMetrics().first;
    return RouteGeometry._(
      points: points,
      metric: metric,
      stopFractions: [for (final d in distances) d / metric.length],
    );
  }

  RouteGeometry._({
    required this.points,
    required this.metric,
    required this.stopFractions,
  });

  final List<Offset> points;
  final PathMetric metric;

  /// Fracción (0..1) del recorrido en la que se alcanza cada parada.
  final List<double> stopFractions;

  double get length => metric.length;

  static double _lengthOf(Path path) =>
      path.computeMetrics().fold(0.0, (sum, m) => sum + m.length);

  /// Tramo de la ruta recorrido hasta [t] (0..1).
  Path partial(double t) => metric.extractPath(0, length * t.clamp(0.0, 1.0));

  /// Posición y dirección en el punto [t] de la ruta.
  Tangent? tangentAt(double t) =>
      metric.getTangentForOffset(length * t.clamp(0.0, 1.0));

  /// Ángulo (en sentido horario, coordenadas de pantalla) de la dirección de
  /// avance; sirve para orientar el avión.
  static double headingOf(Tangent tangent) =>
      math.atan2(tangent.vector.dy, tangent.vector.dx);
}

/// Mapa ilustrado (no geográfico) con la ruta punteada, el tramo recorrido
/// y las paradas que laten al ser alcanzadas.
class RouteMapPainter extends CustomPainter {
  RouteMapPainter({
    required this.geometry,
    required this.progress,
    required this.pulse,
    required this.color,
  });

  final RouteGeometry geometry;
  final double progress;
  final double pulse;
  final Color color;

  static const _ocean = Color(0xFFDCEBF2);
  static const _land = Color(0xFFF3EAD8);
  static const _coast = Color(0xFFE2D1B3);

  /// Islas decorativas: (x, y, radio) normalizados.
  static const _islands = [
    (0.20, 0.30, 0.22),
    (0.72, 0.22, 0.18),
    (0.48, 0.72, 0.26),
    (0.88, 0.78, 0.14),
    (0.08, 0.86, 0.12),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _ocean);
    _paintGrid(canvas, size);
    for (var i = 0; i < _islands.length; i++) {
      final (x, y, r) = _islands[i];
      final island = _blob(
          Offset(x * size.width, y * size.height), r * size.shortestSide, i);
      canvas.drawPath(island, Paint()..color = _land);
      canvas.drawPath(
        island,
        Paint()
          ..color = _coast
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // Ruta completa punteada (lo que falta por recorrer).
    final dashed = Paint()
      ..color = AppTheme.ink.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (double d = 0; d < geometry.length; d += 14) {
      canvas.drawPath(
          geometry.metric.extractPath(d, math.min(d + 7, geometry.length)),
          dashed);
    }

    // Tramo recorrido.
    canvas.drawPath(
      geometry.partial(progress),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < geometry.points.length; i++) {
      final point = geometry.points[i];
      final reached = geometry.stopFractions[i] <= progress + 0.001;
      if (reached) {
        canvas.drawCircle(
          point,
          8 + 16 * pulse,
          Paint()..color = color.withValues(alpha: 0.45 * (1 - pulse)),
        );
      }
      canvas.drawCircle(point, 9, Paint()..color = Colors.white);
      canvas.drawCircle(
        point,
        6,
        Paint()..color = reached ? color : AppTheme.ink.withValues(alpha: 0.3),
      );
    }
  }

  void _paintGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (var i = 1; i < 8; i++) {
      final x = size.width * i / 8;
      final y = size.height * i / 8;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  /// Forma orgánica cerrada: puntos alrededor de [center] con radio variable,
  /// unidos con curvas suaves pasando por los puntos medios.
  Path _blob(Offset center, double radius, int seed) {
    const count = 10;
    final points = [
      for (var k = 0; k < count; k++)
        () {
          final angle = 2 * math.pi * k / count;
          final r = radius * (0.72 + 0.28 * math.sin(angle * 3 + seed * 1.7));
          return center + Offset(math.cos(angle), math.sin(angle)) * r;
        }(),
    ];
    Offset mid(int i) => (points[i % count] + points[(i + 1) % count]) / 2;
    final path = Path()..moveTo(mid(0).dx, mid(0).dy);
    for (var i = 1; i <= count; i++) {
      final p = points[i % count];
      final m = mid(i);
      path.quadraticBezierTo(p.dx, p.dy, m.dx, m.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(RouteMapPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.pulse != pulse ||
      oldDelegate.geometry != geometry ||
      oldDelegate.color != color;
}
