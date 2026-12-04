import 'package:flutter/material.dart';

/// Destinos marcados como favoritos (estado compartido con Provider).
/// Conserva el orden en que se agregaron.
class FavoritesModel with ChangeNotifier {
  final Set<String> _ids = {};

  int get count => _ids.length;

  List<String> get ids => List.unmodifiable(_ids);

  bool isFavorite(String id) => _ids.contains(id);

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
  }
}
