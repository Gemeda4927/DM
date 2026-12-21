import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/product_model.dart';

/// Loads the catalog from the DM Beauty API.
abstract interface class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProduct(int id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final res = await _dio.get<List<dynamic>>(ApiEndpoints.products);
      return res.data!
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  @override
  Future<ProductModel> getProduct(int id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.product(id),
      );
      return ProductModel.fromJson(res.data!);
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
