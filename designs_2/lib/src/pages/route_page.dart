import 'dart:math' as math;

import 'package:designs_2/models/destination.dart';
import 'package:designs_2/src/themes/app_theme.dart';
import 'package:designs_2/src/widgets/route_map.dart';
import 'package:flutter/material.dart';

/// La ruta se dibuja progresivamente con `PathMetric.extractPath` y un avión
/// la recorre orientado según la tangente del camino.
class RoutePage extends StatefulWidget {
  const RoutePage({super.key, required this.destination});

  static const routeName = 'route';

  final Destination destination;

  @override
  State<RoutePage> createState() => _RoutePageState();
}

class _RoutePageState extends State<RoutePage> with TickerProviderStateMixin {
  static const double _mapAspectRatio = 4 / 3;

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 1500 * widget.destination.stops.length),
  )..forward();

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  /// Las fracciones de cada parada no cambian al escalar el mapa, así que se
  /// calculan una vez con un tamaño de referencia de la misma proporción.
  late final List<double> _stopFractions = RouteGeometry(
    _normalizedPoints,
    const Size(400, 400 / _mapAspectRatio),
  ).stopFractions;

  List<Offset> get _normalizedPoints =>
      [for (final s in widget.destination.stops) s.point];

  double get _t => Curves.easeInOutCubic.transform(_progress.value);

  @override
  void dispose() {
    _progress.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.destination;
    return Scaffold(
      appBar: AppBar(title: Text('Ruta a ${d.name}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: AspectRatio(
              aspectRatio: _mapAspectRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final geometry =
                        RouteGeometry(_normalizedPoints, constraints.biggest);
                    return AnimatedBuilder(
                      animation: Listenable.merge([_progress, _pulse]),
                      builder: (context, _) =>
                          _buildMap(geometry, constraints.biggest),
                    );
                  },
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _progress,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Repetir',
                    icon: const Icon(Icons.replay),
                    onPressed: () => _progress.forward(from: 0),
                  ),
                  Expanded(
                    child: Slider(
                      value: _progress.value,
                      activeColor: d.accent,
                      onChanged: (value) {
                        _progress.stop();
                        _progress.value = value;
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: _progress,
              builder: (context, _) => ListView.builder(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
                itemCount: d.stops.length,
                itemBuilder: (context, i) => _TimelineTile(
                  stop: d.stops[i],
                  role: i == 0
                      ? 'Origen'
                      : i == d.stops.length - 1
                          ? 'Destino'
                          : 'Escala',
                  reached: _stopFractions[i] <= _t + 0.001,
                  isLast: i == d.stops.length - 1,
                  color: d.accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(RouteGeometry geometry, Size size) {
    final d = widget.destination;
    final t = _t;
    final tangent = geometry.tangentAt(t);
    // "Aterrizaje": en el último 8 % el avión se encoge y desaparece para no
    // tapar el punto de destino.
    final landing = ((1 - t) / 0.08).clamp(0.0, 1.0);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: RouteMapPainter(
              geometry: geometry,
              progress: t,
              pulse: _pulse.value,
              color: d.accent,
            ),
          ),
        ),
        for (var i = 0; i < d.stops.length; i++)
          _StopLabel(
            code: d.stops[i].code,
            point: geometry.points[i],
            mapWidth: size.width,
          ),
        if (tangent != null && landing > 0)
          Positioned(
            left: tangent.position.dx - 16,
            top: tangent.position.dy - 16,
            child: Opacity(
              opacity: landing,
              child: Transform.scale(
                scale: 0.5 + 0.5 * landing,
                child: Transform.rotate(
                  // El ícono apunta hacia arriba: se suman 90° a la dirección.
                  angle: RouteGeometry.headingOf(tangent) + math.pi / 2,
                  child:
                      const Icon(Icons.flight, size: 32, color: AppTheme.ink),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StopLabel extends StatelessWidget {
  const _StopLabel(
      {required this.code, required this.point, required this.mapWidth});

  final String code;
  final Offset point;
  final double mapWidth;

  @override
  Widget build(BuildContext context) {
    // Cerca del borde derecho la etiqueta se coloca a la izquierda del punto.
    final alignLeft = point.dx > mapWidth * 0.75;
    return Positioned(
      top: point.dy - 30,
      left: alignLeft ? null : point.dx + 10,
      right: alignLeft ? mapWidth - point.dx + 10 : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(code,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.stop,
    required this.role,
    required this.reached,
    required this.isLast,
    required this.color,
  });

  final RouteStop stop;
  final String role;
  final bool reached;
  final bool isLast;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: reached ? color : Colors.white,
                  border: Border.all(
                      color: reached ? color : AppTheme.muted, width: 2),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: reached
                      ? const Icon(Icons.check,
                          size: 14, color: Colors.white, key: ValueKey(true))
                      : const SizedBox(key: ValueKey(false)),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppTheme.muted.withValues(alpha: 0.3),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stop.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16)),
                  Text(stop.code,
                      style: const TextStyle(color: AppTheme.muted)),
                ],
              ),
            ),
          ),
          Text(role,
              style: TextStyle(
                  color: reached ? color : AppTheme.muted,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
