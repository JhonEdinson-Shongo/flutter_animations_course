import 'package:designs_2/models/favorites_model.dart';
import 'package:designs_2/src/pages/departures_page.dart';
import 'package:designs_2/src/pages/explore_page.dart';
import 'package:designs_2/src/pages/favorites_page.dart';
import 'package:designs_2/src/widgets/animated_tab_bar.dart';
import 'package:designs_2/src/widgets/heart_flight.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Contenedor con la barra inferior: Explorar, Favoritos y Salidas.
///
/// Las pestañas viven en un [IndexedStack] para conservar su estado. Las
/// ocultas se envuelven en `TickerMode(enabled: false)` (no gastan
/// animaciones) y `HeroMode(enabled: false)` (no compiten por los tags de
/// los Hero con la pestaña visible).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialIndex = 0});

  static const routeName = 'Home';

  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _favorites = 1;
  static const _departures = 2;

  static const _items = [
    TabBarItem(icon: Icons.explore_outlined, label: 'Explorar'),
    TabBarItem(icon: Icons.favorite_border, label: 'Favoritos'),
    TabBarItem(icon: Icons.flight_takeoff, label: 'Salidas'),
  ];

  final _favoritesIconKey = GlobalKey(debugLabel: 'favoritesTab');
  final _heartLanded = ValueNotifier<int>(0);
  late int _index = widget.initialIndex;

  void _select(int index) => setState(() => _index = index);

  @override
  void dispose() {
    _heartLanded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ExplorePage(),
      const FavoritesPage(),
      DeparturesPage(active: _index == _departures),
    ];
    return ShellScope(
      favoritesTabKey: _favoritesIconKey,
      heartLanded: _heartLanded,
      selectTab: _select,
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < pages.length; i++)
              TickerMode(
                enabled: i == _index,
                child: HeroMode(enabled: i == _index, child: pages[i]),
              ),
          ],
        ),
        bottomNavigationBar: AnimatedTabBar(
          items: _items,
          index: _index,
          onSelect: _select,
          favoritesIndex: _favorites,
          favoritesCount: context.watch<FavoritesModel>().count,
          favoritesIconKey: _favoritesIconKey,
          heartLanded: _heartLanded,
        ),
      ),
    );
  }
}
