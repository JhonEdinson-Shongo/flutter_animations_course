import 'package:designs_2/models/favorites_model.dart';
import 'package:designs_2/src/themes/app_theme.dart';
import 'package:designs_2/src/widgets/heart_flight.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Botón circular blanco usado sobre las ilustraciones.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final Widget icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: IconButton(tooltip: tooltip, onPressed: onPressed, icon: icon),
    );
  }
}

/// Corazón que alterna el favorito con un pequeño rebote de escala.
/// Con [flyToTab], al guardar lanza un corazón hacia la pestaña Favoritos.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.destinationId,
    this.flyToTab = false,
  });

  final String destinationId;
  final bool flyToTab;

  void _toggle(BuildContext context) {
    final model = context.read<FavoritesModel>();
    final adding = !model.isFavorite(destinationId);
    model.toggle(destinationId);
    if (!adding || !flyToTab) return;
    final scope = ShellScope.maybeOf(context);
    if (scope != null) launchHeartFlight(context, scope);
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite =
        context.watch<FavoritesModel>().isFavorite(destinationId);
    return RoundIconButton(
      tooltip: isFavorite ? 'Quitar de favoritos' : 'Guardar en favoritos',
      onPressed: () => _toggle(context),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.elasticOut),
          child: child,
        ),
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(isFavorite),
          color: isFavorite ? AppTheme.coral : AppTheme.ink,
        ),
      ),
    );
  }
}
