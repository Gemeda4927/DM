abstract interface class FavoritesRepository {
  Future<Set<int>> getSavedIds();
  Future<void> setSavedIds(Set<int> ids);
}
