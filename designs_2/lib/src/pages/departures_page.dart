import 'dart:async';

import 'package:designs_2/models/destination.dart';
import 'package:designs_2/src/pages/seats_page.dart';
import 'package:designs_2/src/widgets/split_flap.dart';
import 'package:flutter/material.dart';

enum FlightStatus {
  onTime('A TIEMPO', Color(0xFF34D399)),
  boarding('EMBARCANDO', Color(0xFFFBBF24)),
  closed('CERRADO', Color(0xFF9CA3AF)),
  delayed('RETRASADO', Color(0xFFF87171));

  const FlightStatus(this.label, this.color);

  final String label;
  final Color color;

  FlightStatus get next => switch (this) {
        onTime => boarding,
        boarding => closed,
        closed => onTime,
        delayed => onTime,
      };
}

/// Tablero de salidas con letreros split-flap. Cada vez que la pestaña se
/// abre el tablero se "llena" desde cero; mientras está visible, los estados
/// cambian solos y el reloj sigue la hora real.
class DeparturesPage extends StatefulWidget {
  const DeparturesPage({super.key, required this.active});

  /// Si la pestaña está visible.
  final bool active;

  @override
  State<DeparturesPage> createState() => _DeparturesPageState();
}

class _DeparturesPageState extends State<DeparturesPage> {
  static const _big = FlapStyle(width: 18, height: 28, fontSize: 18);
  static const _small = FlapStyle(width: 13, height: 20, fontSize: 13);
  static const _clock = FlapStyle(
    width: 20,
    height: 30,
    fontSize: 20,
    background: Color(0xFF111827),
  );

  late final List<Destination> _flights = [...destinations]
    ..sort((a, b) => a.departure.compareTo(b.departure));
  late final List<FlightStatus> _status = [
    FlightStatus.boarding,
    FlightStatus.onTime,
    FlightStatus.onTime,
    FlightStatus.delayed,
    FlightStatus.onTime,
  ];

  /// Cambiarla recrea los letreros, que vuelven a girar desde blanco.
  int _generation = 0;
  int _tick = 0;
  DateTime _now = DateTime.now();
  Timer? _statusTimer;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    if (widget.active) _start();
  }

  @override
  void didUpdateWidget(DeparturesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;
    widget.active ? _start() : _stop();
  }

  void _start() {
    _generation++;
    _now = DateTime.now();
    _statusTimer =
        Timer.periodic(const Duration(seconds: 4), (_) => _advanceStatus());
    _clockTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => setState(() => _now = DateTime.now()),
    );
  }

  void _stop() {
    _statusTimer?.cancel();
    _clockTimer?.cancel();
  }

  /// Un vuelo por turno cambia de estado; de vez en cuando uno se retrasa.
  void _advanceStatus() {
    setState(() {
      final row = _tick % _flights.length;
      _status[row] = _tick % 4 == 3 ? FlightStatus.delayed : _status[row].next;
      _tick++;
    });
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  String get _clockText =>
      '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: KeyedSubtree(
        key: ValueKey(_generation),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 4, 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Salidas',
                            style: TextStyle(
                                fontSize: 28, fontWeight: FontWeight.w800)),
                        Text(
                          'Aeropuerto El Dorado · BOG',
                          style: TextStyle(color: Color(0xFF7D8794)),
                        ),
                      ],
                    ),
                  ),
                  SplitFlapText(text: _clockText, length: 5, style: _clock),
                ],
              ),
            ),
            for (var i = 0; i < _flights.length; i++)
              _DepartureRow(
                destination: _flights[i],
                status: _status[i],
                big: _big,
                small: _small,
              ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Toca un vuelo para elegir asiento',
                style: TextStyle(color: Color(0xFF7D8794), fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DepartureRow extends StatelessWidget {
  const _DepartureRow({
    required this.destination,
    required this.status,
    required this.big,
    required this.small,
  });

  final Destination destination;
  final FlightStatus status;
  final FlapStyle big;
  final FlapStyle small;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.pushNamed(
            context,
            SeatsPage.routeName,
            arguments: destination,
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      SplitFlapText(
                          text: destination.departure, length: 5, style: big),
                      const SizedBox(width: 12),
                      SplitFlapText(
                          text: destination.arrival.name,
                          length: 11,
                          style: big),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${destination.flightNumber} · PUERTA ${destination.gate}',
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          color: status.color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    SplitFlapText(text: status.label, length: 10, style: small),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
