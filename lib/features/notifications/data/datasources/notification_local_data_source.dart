import '../../domain/entities/app_notification.dart';

/// In-app notifications kept in memory, seeded with shop announcements.
///
/// For real push notifications, connect Firebase Cloud Messaging and feed
/// incoming messages into this data source.
abstract interface class NotificationLocalDataSource {
  Future<List<AppNotification>> getAll();
  Future<void> add(AppNotification notification);
  Future<void> update(AppNotification notification);
}

class NotificationLocalDataSourceImpl implements NotificationLocalDataSource {
  NotificationLocalDataSourceImpl() {
    final now = DateTime.now();
    _items.addAll([
      AppNotification(
        id: 'seed-1',
        type: NotificationType.promo,
        title: 'Holiday Glow sale is live',
        body: 'Up to 20% off wigs and bundles, plus free styling at our Bole shop.',
        createdAt: now.subtract(const Duration(hours: 2)),
        route: '/product/2',
      ),
      AppNotification(
        id: 'seed-2',
        type: NotificationType.newArrival,
        title: 'New: Coffee & Honey Moisturizer',
        body:
            'Made with Ethiopian coffee and Tigray white honey. Now ETB 1,250.',
        createdAt: now.subtract(const Duration(hours: 9)),
        route: '/product/18',
      ),
      AppNotification(
        id: 'seed-3',
        type: NotificationType.delivery,
        title: 'Free delivery in Addis Ababa',
        body: 'Orders over ETB 10,000 ship free, same day or next day.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        isRead: true,
      ),
      AppNotification(
        id: 'seed-4',
        type: NotificationType.promo,
        title: 'Braids restocked',
        body: 'Pre-stretched braiding hair is back in stock from ETB 650.',
        createdAt: now.subtract(const Duration(days: 3)),
        isRead: true,
        route: '/product/5',
      ),
    ]);
  }

  final List<AppNotification> _items = [];

  @override
  Future<List<AppNotification>> getAll() async => List.unmodifiable(_items);

  @override
  Future<void> add(AppNotification notification) async =>
      _items.insert(0, notification);

  @override
  Future<void> update(AppNotification notification) async {
    final i = _items.indexWhere((n) => n.id == notification.id);
    if (i != -1) _items[i] = notification;
  }
}
