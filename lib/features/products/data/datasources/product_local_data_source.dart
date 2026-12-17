import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/error/exceptions.dart';
import '../models/product_model.dart';

/// Reads the product catalog bundled in `assets/data/products.json`.
///
/// When a backend is ready, add a `ProductRemoteDataSource` that calls the
/// API with Dio and switch the binding in `core/di/injection.dart`.
abstract interface class ProductLocalDataSource {
  Future<List<ProductModel>> getProducts();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  ProductLocalDataSourceImpl({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static const _path = 'assets/data/products.json';

  final AssetBundle _bundle;
  List<ProductModel>? _cache;

  @override
  Future<List<ProductModel>> getProducts() async {
    if (_cache != null) return _cache!;
    try {
      final raw = await _bundle.loadString(_path);
      final list = jsonDecode(raw) as List<dynamic>;
      return _cache = list
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException('Could not load products: $e');
    }
  }
}
