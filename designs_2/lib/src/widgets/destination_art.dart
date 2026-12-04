import 'package:designs_2/models/destination.dart';
import 'package:designs_2/src/widgets/landscape_painter.dart';
import 'package:designs_2/src/widgets/weather.dart';
import 'package:flutter/material.dart';

const BorderRadius kCardRadius = BorderRadius.all(Radius.circular(28));
const BorderRadius kDetailRadius =
    BorderRadius.vertical(bottom: Radius.circular(36));

String artHeroTag(Destination destination) => 'art-${destination.id}';

/// Ilustración del destino recortada con bordes redondeados y, si
/// [animated] es true, con su capa de clima.
class DestinationArt extends StatelessWidget {
  const DestinationArt({
    super.key,
    required this.destination,
    this.parallax = 0,
    this.borderRadius = BorderRadius.zero,
    this.animated = false,
  });

  final Destination destination;
  final double parallax;
  final BorderRadius borderRadius;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
              painter: LandscapePainter(destination, parallax: parallax)),
          if (animated)
            WeatherLayer(
              kind: destination.weather,
              shootingStars: destination.kind == LandscapeKind.aurora,
            ),
        ],
      ),
    );
  }
}

/// Durante el vuelo del Hero interpola el radio de los bordes entre la
/// tarjeta del carrusel y la cabecera del detalle. Al volver (pop) la
/// animación corre de 1 a 0, así que la misma interpolación sirve en ambos
/// sentidos.
Widget artFlightShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final hero = toHeroContext.widget as Hero;
  final art = hero.child as DestinationArt;
  return AnimatedBuilder(
    animation: animation,
    builder: (context, child) => DestinationArt(
      destination: art.destination,
      borderRadius:
          BorderRadius.lerp(kCardRadius, kDetailRadius, animation.value)!,
    ),
  );
}
