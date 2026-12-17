import 'package:flutter/foundation.dart';

import '../../../../core/utils/currency.dart';
import '../../../orders/domain/entities/order.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

/// App-wide notifications (singleton so the bell badge stays in sync).
class NotificationsController extends ChangeNotifier {
  NotificationsController(this._repository);

  final NotificationRepository _repository;

  List<AppNotification> items = const [];

  int get unreadCount => items.where((n) => !n.isRead).length;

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

  Future<void> orderPlaced(Order order) async {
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
      ),
    );
    await load();
  }
}
