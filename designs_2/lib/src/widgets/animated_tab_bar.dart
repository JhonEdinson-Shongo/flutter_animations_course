import 'package:designs_2/src/themes/app_theme.dart';
import 'package:flutter/material.dart';

class TabBarItem {
  const TabBarItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Barra inferior flotante: el indicador se desliza con rebote hasta la
/// pestaña elegida y la etiqueta solo se muestra en la pestaña activa.
class AnimatedTabBar extends StatelessWidget {
  const AnimatedTabBar({
    super.key,
    required this.items,
    required this.index,
    required this.onSelect,
    required this.favoritesIndex,
    required this.favoritesCount,
    required this.favoritesIconKey,
    required this.heartLanded,
  });

  final List<TabBarItem> items;
  final int index;
  final ValueChanged<int> onSelect;

  /// Pestaña que muestra el contador y recibe los corazones.
  final int favoritesIndex;
  final int favoritesCount;
  final GlobalKey favoritesIconKey;
  final ValueNotifier<int> heartLanded;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            color: AppTheme.ink,
            borderRadius: BorderRadius.circular(33),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 24,
                  offset: Offset(0, 10)),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / items.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutBack,
                    left: index * itemWidth + 6,
                    top: 8,
                    bottom: 8,
                    width: itemWidth - 12,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTheme.coral,
                        borderRadius: BorderRadius.all(Radius.circular(25)),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: _TabButton(
                            item: items[i],
                            selected: i == index,
                            onTap: () => onSelect(i),
                            icon: i == favoritesIndex
                                ? _FavoritesIcon(
                                    key: favoritesIconKey,
                                    icon: items[i].icon,
                                    count: favoritesCount,
                                    selected: i == index,
                                    heartLanded: heartLanded,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final TabBarItem item;
  final bool selected;
  final VoidCallback onTap;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Colors.white54;
    return Semantics(
      key: ValueKey('tab-${item.label}'),
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon ?? Icon(item.icon, color: color, size: 22),
              Flexible(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.fade,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ícono de Favoritos con contador y un rebote cuando llega un corazón.
class _FavoritesIcon extends StatefulWidget {
  const _FavoritesIcon({
    super.key,
    required this.icon,
    required this.count,
    required this.selected,
    required this.heartLanded,
  });

  final IconData icon;
  final int count;
  final bool selected;
  final ValueNotifier<int> heartLanded;

  @override
  State<_FavoritesIcon> createState() => _FavoritesIconState();
}

class _FavoritesIconState extends State<_FavoritesIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.45), weight: 25),
    TweenSequenceItem(
      tween: Tween(begin: 1.45, end: 1.0)
          .chain(CurveTween(curve: Curves.elasticOut)),
      weight: 75,
    ),
  ]).animate(_bounce);

  @override
  void initState() {
    super.initState();
    widget.heartLanded.addListener(_onLanded);
  }

  @override
  void didUpdateWidget(_FavoritesIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.heartLanded != widget.heartLanded) {
      oldWidget.heartLanded.removeListener(_onLanded);
      widget.heartLanded.addListener(_onLanded);
    }
  }

  void _onLanded() => _bounce.forward(from: 0);

  @override
  void dispose() {
    widget.heartLanded.removeListener(_onLanded);
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(widget.icon,
              color: widget.selected ? Colors.white : Colors.white54, size: 22),
          Positioned(
            right: -13,
            top: -10,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(
                    parent: animation, curve: Curves.easeOutBack),
                child: child,
              ),
              child: widget.count == 0
                  ? const SizedBox.shrink()
                  : Container(
                      key: ValueKey(widget.count),
                      constraints: const BoxConstraints(minWidth: 18),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: AppTheme.ink, width: 1.5),
                      ),
                      child: Text(
                        '${widget.count}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
