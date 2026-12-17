import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_local_data_source.dart';

class OrderRepositoryImpl implements OrderRepository {
  const OrderRepositoryImpl(this._local);

  final OrderLocalDataSource _local;

  @override
  Future<Result<Order>> placeOrder(OrderRequest request) async {
    try {
      return Ok(await _local.save(request));
    } catch (e) {
      return Err(UnexpectedFailure('Could not place your order: $e'));
    }
  }

  @override
  Future<Result<List<Order>>> getOrders() async {
    try {
      return Ok(await _local.getAll());
    } catch (e) {
      return Err(UnexpectedFailure('Could not load orders: $e'));
    }
  }
}
