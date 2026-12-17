import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';

class PlaceOrder implements UseCase<Order, OrderRequest> {
  const PlaceOrder(this._repository);

  final OrderRepository _repository;

  @override
  Future<Result<Order>> call(OrderRequest request) async {
    if (request.items.isEmpty) {
      return const Err(UnexpectedFailure('Your cart is empty'));
    }
    return _repository.placeOrder(request);
  }
}
