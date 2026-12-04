import 'package:designs_2/models/destination.dart';
import 'package:designs_2/models/favorites_model.dart';
import 'package:designs_2/src/pages/destination_page.dart';
import 'package:designs_2/src/themes/app_theme.dart';
import 'package:designs_2/src/widgets/destination_art.dart';
import 'package:designs_2/src/widgets/heart_flight.dart';
import 'package:designs_2/src/widgets/round_buttons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Lista de favoritos con [AnimatedList]: cada destino entra o sale con
/// animación cuando cambia el [FavoritesModel], venga el cambio de donde
/// venga (carrusel, detalle o esta misma lista).
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  static const _insertDuration = Duration(milliseconds: 450);
  static const _removeDuration = Duration(milliseconds: 350);

  final _listKey = GlobalKey<AnimatedListState>();
  FavoritesModel? _model;
  List<String> _items = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final model = context.read<FavoritesModel>();
    if (model != _model) {
      _model?.removeListener(_sync);
      _model = model..addListener(_sync);
      _items = List.of(model.ids);
    }
  }

  @override
  void dispose() {
    _model?.removeListener(_sync);
    super.dispose();
  }

  /// Compara la lista mostrada con el modelo y anima las diferencias.
  void _sync() {
    final ids = _model!.ids;
    final list = _listKey.currentState;
    for (var i = _items.length - 1; i >= 0; i--) {
      if (ids.contains(_items[i])) continue;
      final removed = _items.removeAt(i);
      list?.removeItem(
        i,
        (context, animation) => _FavoriteTile(
          destination: _byId(removed),
          animation: animation,
          interactive: false,
        ),
        duration: _removeDuration,
      );
    }
    for (final id in ids) {
      if (_items.contains(id)) continue;
      _items.add(id);
      list?.insertItem(_items.length - 1, duration: _insertDuration);
    }
    setState(() {});
  }

  static Destination _byId(String id) =>
      destinations.firstWhere((d) => d.id == id);

  @override
  Widget build(BuildContext context) {
    final count = _items.length;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Favoritos',
                    style:
                        TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    count == 1
                        ? '1 destino guardado'
                        : '$count destinos guardados',
                    key: ValueKey(count),
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                // La lista siempre está montada para que la última salida
                // también se anime; el estado vacío aparece encima.
                AnimatedList(
                  key: _listKey,
                  initialItemCount: _items.length,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemBuilder: (context, index, animation) => _FavoriteTile(
                    destination: _byId(_items[index]),
                    animation: animation,
                  ),
                ),
                IgnorePointer(
                  ignoring: count > 0,
                  child: AnimatedOpacity(
                    opacity: count == 0 ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: const _EmptyState(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({
    required this.destination,
    required this.animation,
    this.interactive = true,
  });

  final Destination destination;
  final Animation<double> animation;

  /// Falso mientras la fila sale: sin Hero ni botones.
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final curved =
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    final art = DestinationArt(
      destination: destination,
      borderRadius: const BorderRadius.all(Radius.circular(18)),
    );
    final thumbnail = SizedBox(
      width: 84,
      height: 84,
      child: interactive
          ? Hero(
              tag: artHeroTag(destination),
              flightShuttleBuilder: artFlightShuttle,
              child: art,
            )
          : art,
    );

    return SizeTransition(
      sizeFactor: curved,
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0.25, 0), end: Offset.zero)
              .animate(curved),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: interactive
                    ? () => Navigator.pushNamed(
                          context,
                          DestinationPage.routeName,
                          arguments: destination,
                        )
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      thumbnail,
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              destination.country.toUpperCase(),
                              style: TextStyle(
                                color: destination.accent,
                                fontSize: 11,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              destination.name,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              destination.tagline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: AppTheme.muted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      if (interactive)
                        FavoriteButton(destinationId: destination.id),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppTheme.coral.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite_border,
                  size: 44, color: AppTheme.coral),
            ),
            const SizedBox(height: 20),
            const Text(
              'Aún no guardas destinos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Toca el corazón de una tarjeta y míralo volar hasta aquí.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.ink),
              onPressed: () => ShellScope.maybeOf(context)?.selectTab(0),
              icon: const Icon(Icons.explore_outlined),
              label: const Text('Explorar destinos'),
            ),
          ],
        ),
      ),
    );
  }
}
