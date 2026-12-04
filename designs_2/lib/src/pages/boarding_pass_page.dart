import 'dart:math' as math;

import 'package:designs_2/models/destination.dart';
import 'package:designs_2/src/themes/app_theme.dart';
import 'package:designs_2/src/widgets/ticket.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Argumentos de la ruta del boarding pass.
class BoardingPassArgs {
  const BoardingPassArgs(this.destination,
      {this.seat = '14A', this.printIn = false});

  final Destination destination;
  final String seat;

  /// Si el pase debe "imprimirse" saliendo de la ranura al abrir la página.
  final bool printIn;
}

/// Pase de abordar: primero sale de una ranura como si se imprimiera; luego
/// se puede arrastrar, se inclina en 3D y al soltarlo vuelve al centro con
/// una simulación de resorte que conserva la velocidad del gesto.
class BoardingPassPage extends StatefulWidget {
  const BoardingPassPage({
    super.key,
    required this.destination,
    this.seat = '14A',
    this.printIn = false,
  });

  static const routeName = 'boarding-pass';

  final Destination destination;
  final String seat;
  final bool printIn;

  @override
  State<BoardingPassPage> createState() => _BoardingPassPageState();
}

class _BoardingPassPageState extends State<BoardingPassPage>
    with TickerProviderStateMixin {
  /// Poco amortiguado a propósito para que rebote un par de veces.
  static const _spring =
      SpringDescription(mass: 1, stiffness: 220, damping: 12);

  late final AnimationController _controller =
      AnimationController.unbounded(vsync: this)
        ..addListener(() {
          setState(() => _drag =
              Offset.lerp(_releasedAt, Offset.zero, _controller.value)!);
        });

  late final AnimationController _print = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
    value: widget.printIn ? 0 : 1,
  );

  Offset _drag = Offset.zero;
  Offset _releasedAt = Offset.zero;

  bool get _printing => _print.value < 1;

  @override
  void initState() {
    super.initState();
    if (widget.printIn) {
      // Pequeña pausa antes de "imprimir", para que se note la ranura vacía.
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) _print.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _print.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) => _controller.stop();

  void _onPanUpdate(DragUpdateDetails details) {
    if (_printing) return;
    setState(() => _drag += details.delta);
  }

  void _onPanEnd(DragEndDetails details) {
    if (_printing) return;
    _releasedAt = _drag;
    final distanceSquared = _drag.distanceSquared;
    final v = details.velocity.pixelsPerSecond;
    // La simulación va de 0 (donde se soltó) a 1 (centro). La velocidad
    // inicial es la componente del gesto hacia el centro, en "fracción del
    // recorrido por segundo".
    final unitVelocity = distanceSquared == 0
        ? 0.0
        : -(v.dx * _drag.dx + v.dy * _drag.dy) / distanceSquared;
    _controller.animateWith(SpringSimulation(_spring, 0, 1, unitVelocity));
  }

  @override
  Widget build(BuildContext context) {
    final tiltX = (-_drag.dy / 400).clamp(-0.45, 0.45);
    final tiltY = (_drag.dx / 400).clamp(-0.45, 0.45);
    final ticketWidth = _BoardingPass.widthFor(context);

    final ticket = GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Transform.translate(
        offset: _drag,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(tiltX)
            ..rotateY(tiltY),
          child:
              _BoardingPass(destination: widget.destination, seat: widget.seat),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Boarding pass')),
      body: Column(
        children: [
          const SizedBox(height: 8),
          // Ranura de la "impresora".
          Container(
            width: ticketWidth + 28,
            height: 14,
            decoration: BoxDecoration(
              color: AppTheme.ink,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: _print,
              builder: (context, child) {
                final p = Curves.easeOutCubic.transform(_print.value);
                // Vibración leve mientras "imprime".
                final shake =
                    _printing ? math.sin(_print.value * 90) * 0.8 : 0.0;
                return ClipRect(
                  clipBehavior: _printing ? Clip.hardEdge : Clip.none,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Transform.translate(
                      offset:
                          Offset(shake, -(1 - p) * (_BoardingPass.height + 20)),
                      child: child,
                    ),
                  ),
                );
              },
              child: ticket,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
            child: AnimatedBuilder(
              animation: _print,
              builder: (context, _) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _printing
                      ? 'Imprimiendo tu pase…'
                      : 'Arrastra el pase y suéltalo: vuelve con física de resorte.',
                  key: ValueKey(_printing),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.muted),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardingPass extends StatelessWidget {
  const _BoardingPass({required this.destination, required this.seat});

  final Destination destination;
  final String seat;

  static const double height = 480;
  static const double _notchFraction = 0.7;

  static double widthFor(BuildContext context) =>
      (MediaQuery.sizeOf(context).width - 48).clamp(260.0, 340.0);

  @override
  Widget build(BuildContext context) {
    final d = destination;
    final width = widthFor(context);
    final flightNumber = d.flightNumber;

    return SizedBox(
      width: width,
      height: height,
      child: PhysicalShape(
        clipper: const TicketClipper(notchFraction: _notchFraction),
        color: Colors.white,
        elevation: 12,
        shadowColor: d.near.withValues(alpha: 0.5),
        child: Column(
          children: [
            SizedBox(
              height: height * _notchFraction,
              child: Column(
                children: [
                  Container(
                    height: 64,
                    color: d.accent,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        const Icon(Icons.flight_takeoff, color: Colors.white),
                        const SizedBox(width: 10),
                        const Text(
                          'SHONGO AIR',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                          ),
                        ),
                        const Spacer(),
                        Text(flightNumber,
                            style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: Row(
                      children: [
                        _Airport(stop: d.origin, alignEnd: false),
                        Expanded(
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomPaint(
                                  size: Size(double.infinity, 2),
                                  painter:
                                      DashedLinePainter(color: AppTheme.muted),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: RotatedBox(
                                  quarterTurns: 1,
                                  child: Icon(Icons.flight, color: d.accent),
                                ),
                              ),
                              const Expanded(
                                child: CustomPaint(
                                  size: Size(double.infinity, 2),
                                  painter:
                                      DashedLinePainter(color: AppTheme.muted),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _Airport(stop: d.arrival, alignEnd: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const _Info(
                                label: 'Pasajero', value: 'SHONGO TRAVELER'),
                            _Info(
                                label: 'Asiento', value: seat, alignEnd: true),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _Info(label: 'Salida', value: d.departure),
                            _Info(label: 'Puerta', value: d.gate),
                            _Info(
                                label: 'Duración',
                                value: d.flightTime,
                                alignEnd: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 22),
              child: CustomPaint(
                size: Size(double.infinity, 2),
                painter: DashedLinePainter(color: Color(0xFFCFD5DC)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 16),
                child: Column(
                  children: [
                    Expanded(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter:
                            BarcodePainter(seed: d.seed, color: AppTheme.ink),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${flightNumber.replaceAll(' ', '')} · ${d.origin.code} → ${d.arrival.code}',
                      style: const TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.5,
                        color: AppTheme.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Airport extends StatelessWidget {
  const _Airport({required this.stop, required this.alignEnd});

  final RouteStop stop;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(stop.code,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
        Text(stop.name,
            style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(
      {required this.label, required this.value, this.alignEnd = false});

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
