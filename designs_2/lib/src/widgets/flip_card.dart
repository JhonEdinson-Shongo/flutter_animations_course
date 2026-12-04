import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Tarjeta que gira 180° sobre el eje Y al tocarla, con perspectiva.
class FlipCard extends StatefulWidget {
  const FlipCard({
    super.key,
    required this.front,
    required this.back,
    this.height = 170,
  });

  final Widget front;
  final Widget back;
  final double height;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _turn = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  void _toggle() {
    final showingBack = _controller.status == AnimationStatus.forward ||
        _controller.status == AnimationStatus.completed;
    showingBack ? _controller.reverse() : _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _turn,
          builder: (context, _) {
            final angle = _turn.value * math.pi;
            final isFront = angle <= math.pi / 2;
            // La cara trasera se pre-rota 180° para que no se lea en espejo.
            final face = isFront
                ? widget.front
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: widget.back,
                  );
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateY(angle),
              child: face,
            );
          },
        ),
      ),
    );
  }
}
