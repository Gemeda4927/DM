import '../../domain/entities/order.dart';

/// Keeps the orders placed in this session, newest first.
///
/// The API cannot list orders until customers sign in, so the order history
/// lives on the device for now.
abstract interface class OrderLocalDataSource {
  Future<void> save(Order order);
  Future<List<Order>> getAll();
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  final List<Order> _orders = [];

  @override
  Future<void> save(Order order) async => _orders.insert(0, order);

  @override
  Future<List<Order>> getAll() async => List.unmodifiable(_orders);
}
