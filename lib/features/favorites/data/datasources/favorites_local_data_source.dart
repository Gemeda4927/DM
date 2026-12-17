import 'package:shared_preferences/shared_preferences.dart';

/// Persists saved product ids on the device.
abstract interface class FavoritesLocalDataSource {
  Future<Set<int>> load();
  Future<void> save(Set<int> ids);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  static const _key = 'saved_product_ids';

  @override
  Future<Set<int>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? const [])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
  }

  @override
  Future<void> save(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.map((e) => '$e').toList());
  }
}
