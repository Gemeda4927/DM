import 'dart:math';

import '../../domain/entities/order.dart';

/// Stores orders in memory for now.
///
/// Replace with a remote data source that POSTs to your API with Dio
/// (e.g. `POST /orders`) when the backend is ready.
abstract interface class OrderLocalDataSource {
  Future<Order> save(OrderRequest request);
  Future<List<Order>> getAll();
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  final List<Order> _orders = [];
  final Random _random = Random();

  @override
  Future<Order> save(OrderRequest request) async {
    // Simulate a network round trip.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final order = Order(
      id: 'DM-${100000 + _random.nextInt(900000)}',
      request: request,
      createdAt: DateTime.now(),
    );
    _orders.insert(0, order);
    return order;
  }

  @override
  Future<List<Order>> getAll() async => List.unmodifiable(_orders);
}
