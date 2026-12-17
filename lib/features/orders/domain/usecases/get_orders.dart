import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';

class GetOrders implements UseCase<List<Order>, NoParams> {
  const GetOrders(this._repository);

  final OrderRepository _repository;

  @override
  Future<Result<List<Order>>> call(NoParams params) => _repository.getOrders();
}
