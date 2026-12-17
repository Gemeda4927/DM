import '../../domain/entities/app_notification.dart';

/// In-app notifications kept in memory, seeded with shop announcements.
///
/// For real push notifications, connect Firebase Cloud Messaging and feed
/// incoming messages into this data source.
abstract interface class NotificationLocalDataSource {
  Future<List<AppNotification>> getAll();
  Future<void> add(AppNotification notification);
  Future<void> update(AppNotification notification);
  Future<void> remove(String id);
}

class NotificationLocalDataSourceImpl implements NotificationLocalDataSource {
  NotificationLocalDataSourceImpl() {
    const img = 'https://images.unsplash.com/photo-';
    const q = '?w=800&q=80&auto=format&fit=crop';
    final now = DateTime.now();
    _items.addAll([
      AppNotification(
        id: 'seed-1',
        type: NotificationType.promo,
        title: 'Holiday Glow sale is live',
        body: 'Up to 20% off wigs and bundles, plus free styling at our Bole shop.',
        createdAt: now.subtract(const Duration(hours: 2)),
        route: '/product/2',
        imageUrl: '${img}1756137842351-08daa88ae187$q',
        actionLabel: 'Shop the sale',
      ),
      AppNotification(
        id: 'seed-2',
        type: NotificationType.priceDrop,
        title: 'Price drop: Pro Ionic Hair Dryer',
        body: 'The dryer on your radar just got cheaper. Limited stock.',
        createdAt: now.subtract(const Duration(hours: 5)),
        route: '/product/9',
        imageUrl: '${img}1522338140262-f46f5913618a$q',
        actionLabel: 'View deal',
        oldPrice: 3800,
        newPrice: 3200,
      ),
      AppNotification(
        id: 'seed-3',
        type: NotificationType.newArrival,
        title: 'New: Coffee & Honey Moisturizer',
        body: 'Made with Ethiopian coffee and Tigray white honey.',
        createdAt: now.subtract(const Duration(hours: 9)),
        route: '/product/18',
        imageUrl: '${img}1763503836825-97f5450d155a$q',
        actionLabel: 'Discover',
      ),
      AppNotification(
        id: 'seed-4',
        type: NotificationType.delivery,
        title: 'Free delivery in Addis Ababa',
        body: 'Orders over ETB 10,000 ship free, same day or next day.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        isRead: true,
      ),
      AppNotification(
        id: 'seed-5',
        type: NotificationType.promo,
        title: 'Braids restocked',
        body: 'Pre-stretched braiding hair is back in stock from ETB 650.',
        createdAt: now.subtract(const Duration(days: 3)),
        isRead: true,
        route: '/product/5',
        imageUrl: '${img}1757866332661-d82bb649dbb8$q',
        actionLabel: 'Shop braids',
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

  @override
  Future<void> remove(String id) async => _items.removeWhere((n) => n.id == id);
}
