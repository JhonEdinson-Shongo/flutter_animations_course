import 'dart:math' as math;
import 'dart:ui';

import 'package:designs_2/src/pages/home_shell.dart';
import 'package:designs_2/src/themes/app_theme.dart';
import 'package:designs_2/src/widgets/staggered_entrance.dart';
import 'package:flutter/material.dart';

/// Entrada: un avión dibuja una estela punteada (PathMetrics) y luego
/// aparece el logo letra por letra. Tocar la pantalla la salta.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  static const routeName = 'splash';

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const _trailSize = Size(300, 190);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _goHome();
    })
    ..forward();

  late final PathMetric _trail = splashTrail(_trailSize).computeMetrics().first;

  /// El logo usa la segunda mitad de la animación.
  late final Animation<double> _logo = _controller.drive(
    CurveTween(curve: const Interval(0.5, 1)),
  );

  bool _left = false;

  void _goHome() {
    if (_left) return;
    _left = true;
    Navigator.pushReplacementNamed(context, HomeShell.routeName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const title = 'Shongo';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _goHome,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.fromSize(
                size: _trailSize,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => _buildTrail(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < title.length; i++)
                    StaggeredEntrance(
                      animation: _logo,
                      index: i,
                      step: 0.08,
                      span: 0.45,
                      child: Text(
                        title[i],
                        style: const TextStyle(
                            fontSize: 44, fontWeight: FontWeight.w900),
                      ),
                    ),
                ],
              ),
              StaggeredEntrance(
                animation: _logo,
                index: 6,
                step: 0.08,
                span: 0.45,
                child: const Text(
                  'TRAVEL',
                  style: TextStyle(
                    letterSpacing: 10,
                    color: AppTheme.coral,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrail() {
    final progress = Curves.easeInOutCubic.transform(
      const Interval(0, 0.6).transform(_controller.value),
    );
    final tangent = _trail.getTangentForOffset(_trail.length * progress);
    // El avión se desvanece al salir por la esquina.
    final planeOpacity = ((1 - progress) / 0.12).clamp(0.0, 1.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _TrailPainter(_trail, progress)),
        ),
        if (tangent != null && planeOpacity > 0)
          Positioned(
            left: tangent.position.dx - 18,
            top: tangent.position.dy - 18,
            child: Opacity(
              opacity: planeOpacity,
              child: Transform.rotate(
                angle: math.atan2(tangent.vector.dy, tangent.vector.dx) +
                    math.pi / 2,
                child: const Icon(Icons.flight, size: 36, color: AppTheme.ink),
              ),
            ),
          ),
      ],
    );
  }
}

/// Estela con un rizo en el medio, de abajo a la izquierda hacia arriba a la
/// derecha.
Path splashTrail(Size size) {
  final w = size.width;
  final h = size.height;
  return Path()
    ..moveTo(w * 0.02, h * 0.88)
    ..cubicTo(w * 0.28, h * 0.88, w * 0.32, h * 0.22, w * 0.55, h * 0.30)
    ..cubicTo(w * 0.74, h * 0.37, w * 0.68, h * 0.80, w * 0.50, h * 0.74)
    ..cubicTo(w * 0.33, h * 0.68, w * 0.50, h * 0.18, w * 0.98, h * 0.10);
}

class _TrailPainter extends CustomPainter {
  _TrailPainter(this.trail, this.progress);

  final PathMetric trail;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.coral
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final end = trail.length * progress;
    for (double d = 0; d < end; d += 12) {
      canvas.drawPath(trail.extractPath(d, math.min(d + 6, end)), paint);
    }
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.trail != trail;
}
