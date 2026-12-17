import 'package:flutter/foundation.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_category.dart';
import '../../domain/usecases/get_products.dart';

class ProductsController extends ChangeNotifier {
  ProductsController(this._getProducts);

  final GetProducts _getProducts;

  bool isLoading = false;
  String? error;
  List<Product> _all = const [];

  /// `null` means "All".
  ProductCategory? category;
  String query = '';

  List<Product> get products {
    final q = query.trim().toLowerCase();
    return _all.where((p) {
      final inCategory = category == null || p.category == category;
      final matches =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q);
      return inCategory && matches;
    }).toList();
  }

  List<Product> get all => _all;

  List<Product> get deals => _all.where((p) => p.onSale).toList();

  /// Most popular right now: ranked by reviews weighted by rating.
  List<Product> get trending {
    final ranked = [..._all]
      ..sort((a, b) => (b.reviews * b.rating).compareTo(a.reviews * a.rating));
    return ranked.take(6).toList();
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    final result = await _getProducts(const NoParams());
    result.when(ok: (data) => _all = data, err: (f) => error = f.message);

    isLoading = false;
    notifyListeners();
  }

  void selectCategory(ProductCategory? value) {
    category = value;
    notifyListeners();
  }

  void search(String value) {
    query = value;
    notifyListeners();
  }
}
