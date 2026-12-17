import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._local);

  final ProductLocalDataSource _local;

  @override
  Future<Result<List<Product>>> getProducts() async {
    try {
      return Ok(await _local.getProducts());
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<Product>> getProduct(int id) async {
    try {
      final all = await _local.getProducts();
      final match = all.where((p) => p.id == id);
      if (match.isEmpty) return const Err(ServerFailure('Product not found'));
      return Ok(match.first);
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    }
  }
}
