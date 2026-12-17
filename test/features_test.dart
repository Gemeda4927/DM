import 'package:dm/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:dm/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:dm/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:dm/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:dm/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryFavorites implements FavoritesRepository {
  Set<int> stored = {};

  @override
  Future<Set<int>> getSavedIds() async => {...stored};

  @override
  Future<void> setSavedIds(Set<int> ids) async => stored = {...ids};
}

void main() {
  test('FavoritesController toggles and persists ids', () async {
    final repo = _MemoryFavorites()..stored = {3};
    final favorites = FavoritesController(repo);
    await favorites.load();
    expect(favorites.isSaved(3), isTrue);

    expect(favorites.toggle(5), isTrue);
    expect(favorites.toggle(3), isFalse);
    await Future<void>.delayed(Duration.zero);

    expect(favorites.ids, {5});
    expect(repo.stored, {5});
  });

  test('NotificationsController tracks unread and marks all read', () async {
    final controller = NotificationsController(
      NotificationRepositoryImpl(NotificationLocalDataSourceImpl()),
    );
    await controller.load();
    expect(controller.items, isNotEmpty);
    expect(controller.unreadCount, greaterThan(0));

    await controller.markAllRead();
    expect(controller.unreadCount, 0);
  });
}
