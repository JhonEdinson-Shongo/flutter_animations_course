import 'package:designs_2/models/destination.dart';
import 'package:designs_2/src/pages/destination_page.dart';
import 'package:designs_2/src/themes/app_theme.dart';
import 'package:designs_2/src/widgets/destination_art.dart';
import 'package:designs_2/src/widgets/round_buttons.dart';
import 'package:flutter/material.dart';

/// Home: carrusel de destinos con perspectiva 3D y parallax por capas.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  static const routeName = 'Home';

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _controller = PageController(viewportFraction: 0.78);
  int _current = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Página actual con decimales (p. ej. 1.4 mientras se desliza).
  double get _page =>
      _controller.hasClients && _controller.position.haveDimensions
          ? _controller.page!
          : _current.toDouble();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Header(),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: destinations.length,
                onPageChanged: (index) => setState(() => _current = index),
                itemBuilder: (context, index) => AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => _DestinationCard(
                    destination: destinations[index],
                    delta: (_page - index).clamp(-1.0, 1.0),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
                child:
                    _PageDots(count: destinations.length, current: _current)),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  destinations[_current].tagline,
                  key: ValueKey(_current),
                  style: const TextStyle(fontSize: 16, color: AppTheme.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Hola, viajero',
                  style: TextStyle(color: AppTheme.muted, fontSize: 15),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.place, color: AppTheme.coral, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Desde BOG',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            '¿A dónde vamos?',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.destination, required this.delta});

  final Destination destination;

  /// Distancia de esta tarjeta al centro del carrusel (-1..1).
  final double delta;

  @override
  Widget build(BuildContext context) {
    final scale = 1 - delta.abs() * 0.08;
    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateY(-delta * 0.45)
      ..multiply(Matrix4.diagonal3Values(scale, scale, 1));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Transform(
        alignment: Alignment.center,
        transform: transform,
        child: GestureDetector(
          onTap: () => Navigator.pushNamed(
            context,
            DestinationPage.routeName,
            arguments: destination,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: kCardRadius,
              boxShadow: [
                BoxShadow(
                  color: destination.near.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: artHeroTag(destination),
                  flightShuttleBuilder: artFlightShuttle,
                  child: DestinationArt(
                    destination: destination,
                    parallax: delta,
                    borderRadius: kCardRadius,
                    animated: true,
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: kCardRadius,
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.center,
                      colors: [Color(0x99000000), Color(0x00000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 28,
                  // El texto se desplaza un poco más rápido que la tarjeta.
                  child: Transform.translate(
                    offset: Offset(delta * -60, 0),
                    child: _CardCaption(destination: destination),
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: FavoriteButton(
                      destinationId: destination.id, flyToTab: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardCaption extends StatelessWidget {
  const _CardCaption({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    const info = TextStyle(
        color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          destination.country.toUpperCase(),
          style: const TextStyle(
              color: Colors.white70, letterSpacing: 2, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          destination.name,
          style: const TextStyle(
              color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(Icons.thermostat, color: Colors.white, size: 16),
            Text(destination.temperature, style: info),
            const SizedBox(width: 14),
            const Icon(Icons.flight, color: Colors.white, size: 16),
            const SizedBox(width: 2),
            Text(destination.flightTime, style: info),
          ],
        ),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == current ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == current
                  ? AppTheme.coral
                  : AppTheme.ink.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
