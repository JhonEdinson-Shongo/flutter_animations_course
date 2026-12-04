import 'package:designs_2/src/themes/app_theme.dart';
import 'package:flutter/material.dart';

/// Datos que el shell (tab bar) comparte con las pestañas.
class ShellScope extends InheritedWidget {
  const ShellScope({
    super.key,
    required this.favoritesTabKey,
    required this.heartLanded,
    required this.selectTab,
    required super.child,
  });

  /// Ícono de la pestaña Favoritos: destino del corazón que vuela.
  final GlobalKey favoritesTabKey;

  /// Se incrementa cada vez que un corazón llega a la pestaña.
  final ValueNotifier<int> heartLanded;

  final ValueChanged<int> selectTab;

  static ShellScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>();

  @override
  bool updateShouldNotify(ShellScope oldWidget) =>
      favoritesTabKey != oldWidget.favoritesTabKey ||
      heartLanded != oldWidget.heartLanded;
}

/// Lanza un corazón desde [source] hasta la pestaña Favoritos, dibujado en
/// el [Overlay] raíz para que pueda cruzar por encima de toda la pantalla.
void launchHeartFlight(BuildContext source, ShellScope scope) {
  final from = source.findRenderObject();
  final to = scope.favoritesTabKey.currentContext?.findRenderObject();
  if (from is! RenderBox ||
      to is! RenderBox ||
      !from.attached ||
      !to.attached) {
    return;
  }

  final start = from.localToGlobal(from.size.center(Offset.zero));
  final end = to.localToGlobal(to.size.center(Offset.zero));

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _FlyingHeart(
      start: start,
      end: end,
      onLanded: () {
        entry.remove();
        scope.heartLanded.value++;
      },
    ),
  );
  Overlay.of(source, rootOverlay: true).insert(entry);
}

class _FlyingHeart extends StatefulWidget {
  const _FlyingHeart(
      {required this.start, required this.end, required this.onLanded});

  final Offset start;
  final Offset end;
  final VoidCallback onLanded;

  @override
  State<_FlyingHeart> createState() => _FlyingHeartState();
}

class _FlyingHeartState extends State<_FlyingHeart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  )
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onLanded();
    })
    ..forward();

  /// Escala: crece al despegar y se encoge al llegar.
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.6), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.6, end: 0.6), weight: 70),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Curva cuadrática de Bézier: sube un poco y cae hacia la pestaña.
  Offset _positionAt(double t) {
    final control = Offset(
      (widget.start.dx + widget.end.dx) / 2 + 80,
      widget.start.dy - 90,
    );
    final u = 1 - t;
    return widget.start * (u * u) +
        control * (2 * u * t) +
        widget.end * (t * t);
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInCubic.transform(_controller.value);
          final position = _positionAt(t);
          return Stack(
            children: [
              Positioned(
                left: position.dx - 14,
                top: position.dy - 14,
                child: Opacity(
                  opacity: _controller.value < 0.85
                      ? 1
                      : (1 - _controller.value) / 0.15,
                  child: Transform.scale(scale: _scale.value, child: child),
                ),
              ),
            ],
          );
        },
        child: const Icon(Icons.favorite, color: AppTheme.coral, size: 28),
      ),
    );
  }
}
