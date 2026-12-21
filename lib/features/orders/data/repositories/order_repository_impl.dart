import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_local_data_source.dart';
import '../datasources/order_remote_data_source.dart';

class OrderRepositoryImpl implements OrderRepository {
  const OrderRepositoryImpl(this._remote, this._local);

  final OrderRemoteDataSource _remote;
  final OrderLocalDataSource _local;

  @override
  Future<Result<Order>> placeOrder(OrderRequest request) async {
    try {
      final order = await _remote.place(request);
      await _local.save(order);
      return Ok(order);
    } on NetworkException {
      return const Err(
        NetworkFailure("Can't reach the shop. Check your connection."),
      );
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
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
