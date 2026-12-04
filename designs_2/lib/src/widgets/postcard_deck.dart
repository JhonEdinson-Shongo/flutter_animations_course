import 'package:designs_2/models/destination.dart';
import 'package:designs_2/src/themes/app_theme.dart';
import 'package:designs_2/src/widgets/landscape_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Pila de postales: la de arriba se arrastra en horizontal. Si se suelta
/// lejos o con velocidad, sale volando y pasa al fondo; si no, vuelve con un
/// resorte. Las de abajo avanzan a medida que se arrastra la de arriba.
class PostcardDeck extends StatefulWidget {
  const PostcardDeck(
      {super.key, required this.destination, this.cardHeight = 230});

  final Destination destination;
  final double cardHeight;

  @override
  State<PostcardDeck> createState() => _PostcardDeckState();
}

class _PostcardDeckState extends State<PostcardDeck>
    with SingleTickerProviderStateMixin {
  static const _spring =
      SpringDescription(mass: 1, stiffness: 260, damping: 18);

  /// Distintos desplazamientos del paisaje para que cada postal tenga una
  /// composición diferente con el mismo painter.
  static const _compositions = [-0.9, -0.3, 0.35, 0.9];

  /// Desplazamiento horizontal de la postal de arriba.
  late final AnimationController _dx =
      AnimationController.unbounded(vsync: this)
        ..addListener(() => setState(() {}));

  late List<int> _order = [
    for (var i = 0; i < widget.destination.postcards.length; i++) i
  ];
  double _width = 300;

  double get _threshold => _width * 0.35;

  @override
  void dispose() {
    _dx.dispose();
    super.dispose();
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final dx = _dx.value;
    if (dx.abs() > _threshold || velocity.abs() > 900) {
      final direction = dx.abs() > 1 ? dx.sign : velocity.sign;
      _dx
          .animateTo(
        direction * _width * 1.4,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      )
          .then((_) {
        if (!mounted) return;
        setState(() => _order = [..._order.skip(1), _order.first]);
        _dx.value = 0;
      });
    } else {
      _dx.animateWith(SpringSimulation(_spring, dx, 0, velocity));
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        final cardWidth = constraints.maxWidth * 0.86;
        final progress = (_dx.value.abs() / _threshold).clamp(0.0, 1.0);
        return SizedBox(
          height: widget.cardHeight + 40,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // De la más profunda a la de arriba (la última se pinta encima).
              for (var depth = _order.length - 1; depth >= 0; depth--)
                _buildCard(depth, cardWidth, progress),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard(int depth, double cardWidth, double progress) {
    final index = _order[depth];
    final card = _Postcard(
      key: ValueKey(index),
      destination: widget.destination,
      index: index,
      composition: _compositions[index % _compositions.length],
      width: cardWidth,
      height: widget.cardHeight,
    );

    if (depth == 0) {
      return Positioned(
        top: 0,
        child: GestureDetector(
          onHorizontalDragStart: (_) => _dx.stop(),
          onHorizontalDragUpdate: (details) => _dx.value += details.delta.dx,
          onHorizontalDragEnd: _onDragEnd,
          child: Transform.translate(
            offset: Offset(_dx.value, 0),
            child:
                Transform.rotate(angle: _dx.value / _width * 0.35, child: card),
          ),
        ),
      );
    }

    // Las de abajo suben un puesto en proporción al arrastre.
    final position = depth - progress;
    return Positioned(
      top: position * 12,
      child: Transform.rotate(
        angle: (index.isOdd ? -1 : 1) * 0.035 * position,
        child: Transform.scale(
          scale: 1 - position * 0.05,
          alignment: Alignment.topCenter,
          child: card,
        ),
      ),
    );
  }
}

class _Postcard extends StatelessWidget {
  const _Postcard({
    super.key,
    required this.destination,
    required this.index,
    required this.composition,
    required this.width,
    required this.height,
  });

  final Destination destination;
  final int index;
  final double composition;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(
              color: Color(0x22000000), blurRadius: 14, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: CustomPaint(
                    painter:
                        LandscapePainter(destination, parallax: composition),
                  ),
                ),
                Positioned(
                    top: 8, right: 8, child: _Stamp(color: destination.accent)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  destination.postcards[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontStyle: FontStyle.italic, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${index + 1}/${destination.postcards.length}',
                style: const TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.08,
      child: Container(
        width: 32,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Icon(Icons.flight, size: 18, color: color),
      ),
    );
  }
}
