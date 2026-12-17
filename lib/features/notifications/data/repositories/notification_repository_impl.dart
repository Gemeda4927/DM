import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_local_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._local);

  final NotificationLocalDataSource _local;

  @override
  Future<List<AppNotification>> getAll() => _local.getAll();

  @override
  Future<void> add(AppNotification notification) => _local.add(notification);

  @override
  Future<void> markRead(String id) async {
    for (final n in await _local.getAll()) {
      if (n.id == id && !n.isRead) {
        await _local.update(n.copyWith(isRead: true));
      }
    }
  }

  @override
  Future<void> markAllRead() async {
    for (final n in await _local.getAll()) {
      if (!n.isRead) await _local.update(n.copyWith(isRead: true));
    }
  }

  @override
  Future<void> delete(String id) => _local.remove(id);
}
