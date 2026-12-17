import 'package:flutter/foundation.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_category.dart';
import '../../domain/usecases/get_products.dart';

enum ProductSort {
  popular('Most popular'),
  topRated('Top rated'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  biggestDiscount('Biggest discount');

  const ProductSort(this.label);

  final String label;
}

class ProductsController extends ChangeNotifier {
  ProductsController(this._getProducts);

  final GetProducts _getProducts;

  bool isLoading = false;
  String? error;
  List<Product> _all = const [];

  /// `null` means "All".
  ProductCategory? category;
  String query = '';
  ProductSort sort = ProductSort.popular;

  List<Product> get products {
    final q = query.trim().toLowerCase();
    final list = _all.where((p) {
      final inCategory = category == null || p.category == category;
      final matches =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q);
      return inCategory && matches;
    }).toList();
    switch (sort) {
      case ProductSort.popular:
        list.sort((a, b) => b.reviews.compareTo(a.reviews));
      case ProductSort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case ProductSort.biggestDiscount:
        list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    }
    return list;
  }

  void setSort(ProductSort value) {
    sort = value;
    notifyListeners();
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
