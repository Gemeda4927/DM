import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remote);

  final ProductRemoteDataSource _remote;

  @override
  Future<Result<List<Product>>> getProducts() => _guard(_remote.getProducts);

  @override
  Future<Result<Product>> getProduct(int id) =>
      _guard(() => _remote.getProduct(id));

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on NetworkException {
      return const Err(
        NetworkFailure("Can't reach the shop. Check your connection."),
      );
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Err(UnexpectedFailure('Could not load products: $e'));
    }
  }
}
