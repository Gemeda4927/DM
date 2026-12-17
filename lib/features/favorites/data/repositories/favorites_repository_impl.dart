import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_data_source.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl(this._local);

  final FavoritesLocalDataSource _local;

  @override
  Future<Set<int>> getSavedIds() async {
    try {
      return await _local.load();
    } catch (_) {
      return <int>{};
    }
  }

  @override
  Future<void> setSavedIds(Set<int> ids) async {
    try {
      await _local.save(ids);
    } catch (_) {
      // Saving is best-effort; the in-memory state stays correct.
    }
  }
}
