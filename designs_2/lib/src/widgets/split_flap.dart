import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Caracteres en el orden en que giran las paletas. Para llegar a una letra,
/// la paleta pasa por todas las anteriores, como en un tablero real.
const String kFlapCharset = ' 0123456789:ABCDEFGHIJKLMNOPQRSTUVWXYZ-';

const Map<String, String> _accents = {
  'Á': 'A',
  'É': 'E',
  'Í': 'I',
  'Ó': 'O',
  'Ú': 'U',
  'Ü': 'U',
  'Ñ': 'N',
};

/// Convierte [text] a lo que puede mostrar el tablero: mayúsculas, sin
/// tildes y con longitud fija [length].
String toFlapText(String text, int length) {
  final buffer = StringBuffer();
  for (final rune in text.toUpperCase().runes) {
    final char = String.fromCharCode(rune);
    final plain = _accents[char] ?? char;
    buffer.write(kFlapCharset.contains(plain) ? plain : ' ');
  }
  final normalized = buffer.toString();
  return normalized.length >= length
      ? normalized.substring(0, length)
      : normalized.padRight(length);
}

class FlapStyle {
  const FlapStyle({
    required this.width,
    required this.height,
    required this.fontSize,
    this.background = const Color(0xFF1F2937),
    this.foreground = const Color(0xFFFDE68A),
    this.gap = 2,
  });

  final double width;
  final double height;
  final double fontSize;
  final Color background;
  final Color foreground;
  final double gap;
}

/// Texto de tablero de aeropuerto: una [SplitFlapChar] por letra, con un
/// pequeño retraso entre letras para que el giro se vea en cascada.
class SplitFlapText extends StatelessWidget {
  const SplitFlapText({
    super.key,
    required this.text,
    required this.length,
    required this.style,
    this.stagger = const Duration(milliseconds: 25),
  });

  final String text;
  final int length;
  final FlapStyle style;
  final Duration stagger;

  @override
  Widget build(BuildContext context) {
    final chars = toFlapText(text, length);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < chars.length; i++)
            Padding(
              padding:
                  EdgeInsets.only(right: i == chars.length - 1 ? 0 : style.gap),
              child: SplitFlapChar(
                  char: chars[i], style: style, delay: stagger * i),
            ),
        ],
      ),
    );
  }
}

/// Una paleta. Cuando cambia [char], avanza paso a paso por [kFlapCharset]:
/// en cada paso la mitad superior cae (gira sobre su borde inferior) y luego
/// la mitad inferior del nuevo carácter termina de bajar.
class SplitFlapChar extends StatefulWidget {
  const SplitFlapChar({
    super.key,
    required this.char,
    required this.style,
    this.delay = Duration.zero,
  });

  final String char;
  final FlapStyle style;
  final Duration delay;

  @override
  State<SplitFlapChar> createState() => _SplitFlapCharState();
}

class _SplitFlapCharState extends State<SplitFlapChar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 55),
  );

  /// Siempre arranca en blanco: al aparecer, el tablero "se llena".
  String _shown = ' ';
  String? _next;
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _scheduleStep(widget.delay);
  }

  @override
  void didUpdateWidget(SplitFlapChar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.char != widget.char && _next == null) {
      _scheduleStep(widget.delay);
    }
  }

  void _scheduleStep(Duration delay) {
    _delay?.cancel();
    _delay = Timer(delay, _step);
  }

  void _step() {
    if (!mounted || _shown == widget.char) return;
    final index = kFlapCharset.indexOf(_shown);
    setState(() => _next = kFlapCharset[(index + 1) % kFlapCharset.length]);
    _flip.forward(from: 0).then((_) {
      if (!mounted) return;
      setState(() {
        _shown = _next!;
        _next = null;
      });
      _step();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _flip.dispose();
    super.dispose();
  }

  Widget _tile(String char) {
    final s = widget.style;
    return Container(
      width: s.width,
      height: s.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: s.background,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        char,
        style: TextStyle(
          color: s.foreground,
          fontSize: s.fontSize,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }

  Widget _half(String char, {required bool top}) {
    return ClipRect(
      child: Align(
        alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
        heightFactor: 0.5,
        child: _tile(char),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flip,
      builder: (context, _) {
        final t = _flip.value;
        final next = _next;
        final flipping = next != null;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                _half(next ?? _shown, top: true),
                if (flipping && t < 0.5)
                  Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.006)
                      ..rotateX(-t * math.pi),
                    child: _half(_shown, top: true),
                  ),
              ],
            ),
            SizedBox(height: widget.style.height * 0.03),
            Stack(
              children: [
                _half(_shown, top: false),
                if (flipping && t >= 0.5)
                  Transform(
                    alignment: Alignment.topCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.006)
                      ..rotateX((1 - t) * math.pi),
                    child: _half(next, top: false),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
