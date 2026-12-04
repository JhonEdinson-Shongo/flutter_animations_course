import 'dart:math' as math;

import 'package:designs_2/models/destination.dart';
import 'package:designs_2/src/pages/boarding_pass_page.dart';
import 'package:designs_2/src/themes/app_theme.dart';
import 'package:flutter/material.dart';

/// Mapa de la cabina para elegir asiento. Al confirmar se "imprime" el
/// boarding pass.
class SeatsPage extends StatefulWidget {
  const SeatsPage({super.key, required this.destination});

  static const routeName = 'seats';

  final Destination destination;

  @override
  State<SeatsPage> createState() => _SeatsPageState();
}

class _SeatsPageState extends State<SeatsPage> {
  static const _rows = 14;
  static const _left = ['A', 'B', 'C'];
  static const _right = ['D', 'E', 'F'];

  /// Ocupación pseudoaleatoria pero estable para cada vuelo.
  late final Set<String> _occupied = () {
    final random = math.Random(widget.destination.seed);
    return {
      for (var row = 1; row <= _rows; row++)
        for (final column in [..._left, ..._right])
          if (random.nextDouble() < 0.42) '$row$column',
    };
  }();

  String? _selected;

  static String seatType(String seat) => switch (seat[seat.length - 1]) {
        'A' || 'F' => 'Ventana',
        'C' || 'D' => 'Pasillo',
        _ => 'Centro',
      };

  void _confirm() {
    Navigator.pushNamed(
      context,
      BoardingPassPage.routeName,
      arguments:
          BoardingPassArgs(widget.destination, seat: _selected!, printIn: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.destination;
    return Scaffold(
      appBar: AppBar(title: const Text('Elige tu asiento')),
      body: Column(
        children: [
          Text(
            '${d.origin.code} → ${d.arrival.code} · ${d.flightNumber} · ${d.departure}',
            style: const TextStyle(
                color: AppTheme.muted, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _Legend(accent: d.accent),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 300,
                child: _Fuselage(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                    itemCount: _rows,
                    itemBuilder: (context, i) => _buildRow(i + 1, d.accent),
                  ),
                ),
              ),
            ),
          ),
          _SelectionPanel(
            seat: _selected,
            seatType: _selected == null ? null : seatType(_selected!),
            accent: d.accent,
            onConfirm: _confirm,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(int row, Color accent) {
    Widget seat(String column) {
      final id = '$row$column';
      return _Seat(
        key: ValueKey(
            _occupied.contains(id) ? 'seat-taken-$id' : 'seat-free-$id'),
        label: column,
        occupied: _occupied.contains(id),
        selected: _selected == id,
        accent: accent,
        onTap: () => setState(() => _selected = _selected == id ? null : id),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ..._left.map(seat),
          SizedBox(
            width: 30,
            child: Text(
              '$row',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700),
            ),
          ),
          ..._right.map(seat),
        ],
      ),
    );
  }
}

/// Silueta del avión: nariz redondeada con la cabina y el pasillo de filas.
class _Fuselage extends StatelessWidget {
  const _Fuselage({required this.child});

  final Widget child;

  static const _shape = BorderRadius.vertical(
    top: Radius.elliptical(150, 130),
    bottom: Radius.circular(28),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: _shape,
        boxShadow: [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 10))
        ],
      ),
      child: ClipRRect(
        borderRadius: _shape,
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Icon(Icons.airline_seat_recline_extra, color: AppTheme.muted),
            const Text('Cabina',
                style: TextStyle(color: AppTheme.muted, fontSize: 12)),
            const SizedBox(height: 16),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({
    super.key,
    required this.label,
    required this.occupied,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool occupied;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(3),
      child: GestureDetector(
        onTap: occupied ? null : onTap,
        child: AnimatedScale(
          scale: selected ? 1.15 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 34,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: occupied
                  ? AppTheme.ink.withValues(alpha: 0.1)
                  : selected
                      ? accent
                      : Colors.white,
              border: Border.all(
                color: occupied
                    ? Colors.transparent
                    : selected
                        ? accent
                        : AppTheme.muted.withValues(alpha: 0.4),
                width: 1.5,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
                bottom: Radius.circular(5),
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: occupied
                  ? const Icon(Icons.close,
                      size: 14, color: AppTheme.muted, key: ValueKey('x'))
                  : selected
                      ? const Icon(Icons.check,
                          size: 18, color: Colors.white, key: ValueKey('ok'))
                      : Text(
                          label,
                          key: const ValueKey('free'),
                          style: const TextStyle(
                              color: AppTheme.muted, fontSize: 12),
                        ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    Widget item(Color color, String text, {Color? border}) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
                border: border == null ? null : Border.all(color: border),
              ),
            ),
            const SizedBox(width: 6),
            Text(text, style: const TextStyle(fontSize: 12)),
          ],
        );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        item(Colors.white, 'Disponible', border: AppTheme.muted),
        item(AppTheme.ink.withValues(alpha: 0.1), 'Ocupado'),
        item(accent, 'Tu asiento'),
      ],
    );
  }
}

/// Panel inferior que sube al elegir un asiento.
class _SelectionPanel extends StatelessWidget {
  const _SelectionPanel({
    required this.seat,
    required this.seatType,
    required this.accent,
    required this.onConfirm,
  });

  final String? seat;
  final String? seatType;
  final Color accent;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: seat == null
          ? const SafeArea(
              key: ValueKey('hint'),
              top: false,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Toca un asiento disponible',
                    style: TextStyle(color: AppTheme.muted)),
              ),
            )
          : Container(
              key: const ValueKey('panel'),
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppTheme.ink,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Asiento',
                                style: TextStyle(
                                    color: Colors.white60, fontSize: 12)),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                '$seat · $seatType',
                                key: ValueKey(seat),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 14),
                        ),
                        onPressed: onConfirm,
                        child: const Text('Confirmar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
