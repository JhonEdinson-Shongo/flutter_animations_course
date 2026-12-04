import 'package:designs_2/models/destination.dart';
import 'package:designs_2/src/pages/seats_page.dart';
import 'package:designs_2/src/pages/route_page.dart';
import 'package:designs_2/src/themes/app_theme.dart';
import 'package:designs_2/src/widgets/destination_art.dart';
import 'package:designs_2/src/widgets/flip_card.dart';
import 'package:designs_2/src/widgets/postcard_deck.dart';
import 'package:designs_2/src/widgets/round_buttons.dart';
import 'package:designs_2/src/widgets/staggered_entrance.dart';
import 'package:flutter/material.dart';

/// Detalle: la ilustración llega con Hero, el texto entra escalonado y los
/// datos rápidos están en una tarjeta que gira.
class DestinationPage extends StatefulWidget {
  const DestinationPage({super.key, required this.destination});

  static const routeName = 'destination';

  final Destination destination;

  @override
  State<DestinationPage> createState() => _DestinationPageState();
}

class _DestinationPageState extends State<DestinationPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.destination;
    final height = MediaQuery.sizeOf(context).height;

    Widget entrance(int index, Widget child) =>
        StaggeredEntrance(animation: _entrance, index: index, child: child);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: height * 0.42,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: artHeroTag(d),
                    flightShuttleBuilder: artFlightShuttle,
                    child: DestinationArt(
                        destination: d,
                        borderRadius: kDetailRadius,
                        animated: true),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Row(
                          children: [
                            RoundIconButton(
                              tooltip: 'Volver',
                              icon: const Icon(Icons.arrow_back,
                                  color: AppTheme.ink),
                              onPressed: () => Navigator.pop(context),
                            ),
                            const Spacer(),
                            FavoriteButton(destinationId: d.id),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  entrance(
                    0,
                    Text(
                      d.country.toUpperCase(),
                      style: TextStyle(
                        color: d.accent,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  entrance(
                    1,
                    Text(
                      d.name,
                      style: const TextStyle(
                          fontSize: 34, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 6),
                  entrance(
                    2,
                    Text(
                      d.tagline,
                      style:
                          const TextStyle(fontSize: 16, color: AppTheme.muted),
                    ),
                  ),
                  const SizedBox(height: 24),
                  entrance(
                    3,
                    FlipCard(
                      front: _FactsFront(destination: d),
                      back: _FactsBack(destination: d),
                    ),
                  ),
                  const SizedBox(height: 8),
                  entrance(
                    3,
                    const Center(
                      child: Text(
                        'Toca la tarjeta para girarla',
                        style: TextStyle(color: AppTheme.muted, fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  entrance(
                    4,
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.ink,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            onPressed: () => Navigator.pushNamed(
                              context,
                              RoutePage.routeName,
                              arguments: d,
                            ),
                            icon: const Icon(Icons.route),
                            label: const Text('Ver ruta'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.ink,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            onPressed: () => Navigator.pushNamed(
                              context,
                              SeatsPage.routeName,
                              arguments: d,
                            ),
                            icon: const Icon(Icons.event_seat_outlined),
                            label: const Text('Elegir asiento'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  entrance(
                    5,
                    const Row(
                      children: [
                        Text('Postales',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        Spacer(),
                        Text(
                          'Desliza ← →',
                          style: TextStyle(color: AppTheme.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  entrance(5, PostcardDeck(destination: d)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactsFront extends StatelessWidget {
  const _FactsFront({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          _Fact(
              icon: Icons.thermostat,
              label: 'Clima',
              value: destination.temperature,
              color: destination.accent),
          _Fact(
              icon: Icons.flight_takeoff,
              label: 'Vuelo',
              value: destination.flightTime,
              color: destination.accent),
          _Fact(
              icon: Icons.calendar_month,
              label: 'Temporada',
              value: destination.bestSeason,
              color: destination.accent),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 10),
          Text(label,
              style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _FactsBack extends StatelessWidget {
  const _FactsBack({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.ink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Por qué ir',
            style: TextStyle(
                color: destination.accent,
                fontWeight: FontWeight.w800,
                fontSize: 16),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              destination.description,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
