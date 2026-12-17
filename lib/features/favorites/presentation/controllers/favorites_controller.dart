import 'package:flutter/foundation.dart';

import '../../domain/repositories/favorites_repository.dart';

/// Saved (favourite) products, shared app-wide.
class FavoritesController extends ChangeNotifier {
  FavoritesController(this._repository);

  final FavoritesRepository _repository;
  Set<int> _ids = {};

  Set<int> get ids => Set.unmodifiable(_ids);
  int get count => _ids.length;
  bool isSaved(int productId) => _ids.contains(productId);

  Future<void> load() async {
    _ids = await _repository.getSavedIds();
    notifyListeners();
  }

  /// Returns `true` if the product is now saved.
  bool toggle(int productId) {
    final saved = _ids.add(productId) || !_ids.remove(productId);
    notifyListeners();
    _repository.setSavedIds(_ids);
    return saved;
  }
}
