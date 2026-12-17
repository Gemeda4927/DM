import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProducts implements UseCase<List<Product>, NoParams> {
  const GetProducts(this._repository);

  final ProductRepository _repository;

  @override
  Future<Result<List<Product>>> call(NoParams params) =>
      _repository.getProducts();
}
