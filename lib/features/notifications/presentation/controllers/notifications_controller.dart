import 'package:flutter/foundation.dart';

import '../../../../core/utils/currency.dart';
import '../../../orders/domain/entities/order.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

enum NotificationFilter {
  all('All'),
  orders('Orders'),
  deals('Deals'),
  newIn('New in'),
  delivery('Delivery');

  const NotificationFilter(this.label);

  final String label;

  bool matches(AppNotification n) => switch (this) {
    NotificationFilter.all => true,
    NotificationFilter.orders => n.type == NotificationType.order,
    NotificationFilter.deals =>
      n.type == NotificationType.promo || n.type == NotificationType.priceDrop,
    NotificationFilter.newIn => n.type == NotificationType.newArrival,
    NotificationFilter.delivery => n.type == NotificationType.delivery,
  };
}

/// App-wide notifications (singleton so the bell badge stays in sync).
class NotificationsController extends ChangeNotifier {
  NotificationsController(this._repository);

  final NotificationRepository _repository;

  List<AppNotification> items = const [];
  NotificationFilter filter = NotificationFilter.all;

  int get unreadCount => items.where((n) => !n.isRead).length;

  List<AppNotification> get _visible => items.where(filter.matches).toList();
  List<AppNotification> get unread => _visible.where((n) => !n.isRead).toList();
  List<AppNotification> get earlier => _visible.where((n) => n.isRead).toList();

  int countFor(NotificationFilter f) => items.where(f.matches).length;

  void setFilter(NotificationFilter value) {
    filter = value;
    notifyListeners();
  }

  Future<void> load() async {
    items = await _repository.getAll();
    notifyListeners();
  }

  Future<void> markRead(String id) async {
    await _repository.markRead(id);
    await load();
  }

  Future<void> markAllRead() async {
    await _repository.markAllRead();
    await load();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    await load();
  }

  Future<void> restore(AppNotification notification) async {
    await _repository.add(notification);
    items = await _repository.getAll();
    items = [...items]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  Future<void> orderPlaced(Order order) async {
    final first = order.request.items.isEmpty
        ? null
        : order.request.items.first.product.imageUrl;
    await _repository.add(
      AppNotification(
        id: 'order-${order.id}',
        type: NotificationType.order,
        title: 'Order ${order.id} received',
        body:
            '${order.itemCount} item(s) · ${formatEtb(order.total)}. '
            'We will call you to confirm delivery to ${order.request.city}.',
        createdAt: DateTime.now(),
        route: '/orders',
        imageUrl: first,
        actionLabel: 'Track order',
      ),
    );
    await load();
  }
}
