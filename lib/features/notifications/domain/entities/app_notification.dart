enum NotificationType { order, promo, newArrival, priceDrop, delivery }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.route,
    this.imageUrl,
    this.actionLabel,
    this.oldPrice,
    this.newPrice,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  /// Optional in-app location to open when tapped (e.g. `/product/7`).
  final String? route;

  /// Optional photo shown on the card.
  final String? imageUrl;

  /// Optional button text, e.g. "Shop now".
  final String? actionLabel;

  /// For price-drop alerts (ETB).
  final double? oldPrice;
  final double? newPrice;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    createdAt: createdAt,
    isRead: isRead ?? this.isRead,
    route: route,
    imageUrl: imageUrl,
    actionLabel: actionLabel,
    oldPrice: oldPrice,
    newPrice: newPrice,
  );
}
