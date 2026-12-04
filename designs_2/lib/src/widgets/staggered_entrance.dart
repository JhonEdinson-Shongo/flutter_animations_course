import 'package:flutter/material.dart';

/// Entrada escalonada: todos los elementos comparten un mismo
/// [AnimationController] y cada uno ocupa un tramo distinto ([Interval])
/// según su [index].
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
    this.step = 0.12,
    this.span = 0.5,
  });

  final Animation<double> animation;
  final int index;
  final Widget child;
  final double step;
  final double span;

  @override
  Widget build(BuildContext context) {
    final start = (index * step).clamp(0.0, 1.0);
    final end = (start + span).clamp(0.0, 1.0);
    final interval =
        CurveTween(curve: Interval(start, end, curve: Curves.easeOutCubic));

    return FadeTransition(
      opacity: animation.drive(interval),
      child: SlideTransition(
        position: animation.drive(
          Tween(begin: const Offset(0, 0.35), end: Offset.zero).chain(interval),
        ),
        child: child,
      ),
    );
  }
}
