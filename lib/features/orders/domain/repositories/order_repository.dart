import '../../../../core/result/result.dart';
import '../entities/order.dart';

abstract interface class OrderRepository {
  Future<Result<Order>> placeOrder(OrderRequest request);
  Future<Result<List<Order>>> getOrders();
}
