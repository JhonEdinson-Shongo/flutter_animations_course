import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Recorte de un pase de abordar: rectángulo redondeado con dos muescas
/// semicirculares a los lados, a la altura de la línea perforada.
class TicketClipper extends CustomClipper<Path> {
  const TicketClipper({
    this.notchFraction = 0.7,
    this.notchRadius = 14,
    this.cornerRadius = 24,
  });

  final double notchFraction;
  final double notchRadius;
  final double cornerRadius;

  @override
  Path getClip(Size size) {
    final y = size.height * notchFraction;
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, Radius.circular(cornerRadius)));
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: notchRadius))
      ..addOval(
          Rect.fromCircle(center: Offset(size.width, y), radius: notchRadius));
    return Path.combine(PathOperation.difference, body, notches);
  }

  @override
  bool shouldReclip(TicketClipper oldClipper) =>
      oldClipper.notchFraction != notchFraction ||
      oldClipper.notchRadius != notchRadius ||
      oldClipper.cornerRadius != cornerRadius;
}

/// Línea horizontal discontinua centrada verticalmente.
class DashedLinePainter extends CustomPainter {
  const DashedLinePainter({required this.color, this.dash = 6, this.gap = 5});

  final Color color;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    for (double x = 0; x < size.width; x += dash + gap) {
      canvas.drawLine(
          Offset(x, y), Offset(math.min(x + dash, size.width), y), paint);
    }
  }

  @override
  bool shouldRepaint(DashedLinePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap;
}

/// Código de barras decorativo: barras pseudoaleatorias a partir de [seed],
/// siempre iguales para el mismo pase.
class BarcodePainter extends CustomPainter {
  const BarcodePainter({required this.seed, required this.color});

  final int seed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final paint = Paint()..color = color;
    var x = 0.0;
    while (x < size.width) {
      final width = 1.0 + random.nextInt(3);
      if (random.nextDouble() > 0.35) {
        canvas.drawRect(Rect.fromLTWH(x, 0, width, size.height), paint);
      }
      x += width + 1.5;
    }
  }

  @override
  bool shouldRepaint(BarcodePainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.color != color;
}
