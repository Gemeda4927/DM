import 'package:flutter/foundation.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/order.dart';
import '../../domain/usecases/get_orders.dart';

/// Order history (singleton so the Orders tab refreshes after checkout).
class OrdersController extends ChangeNotifier {
  OrdersController(this._getOrders);

  final GetOrders _getOrders;

  bool isLoading = false;
  String? error;
  List<Order> orders = const [];

  Order? byId(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    final result = await _getOrders(const NoParams());
    result.when(ok: (data) => orders = data, err: (f) => error = f.message);

    isLoading = false;
    notifyListeners();
  }
}
