import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProduct implements UseCase<Product, int> {
  const GetProduct(this._repository);

  final ProductRepository _repository;

  @override
  Future<Result<Product>> call(int id) => _repository.getProduct(id);
}
