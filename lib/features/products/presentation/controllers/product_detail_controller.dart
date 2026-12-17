import 'package:flutter/foundation.dart';

import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product.dart';

class ProductDetailController extends ChangeNotifier {
  ProductDetailController(this._getProduct);

  final GetProduct _getProduct;

  bool isLoading = false;
  String? error;
  Product? product;
  int quantity = 1;

  Future<void> load(int id) async {
    isLoading = true;
    error = null;
    notifyListeners();

    final result = await _getProduct(id);
    result.when(ok: (data) => product = data, err: (f) => error = f.message);

    isLoading = false;
    notifyListeners();
  }

  void setQuantity(int value) {
    quantity = value;
    notifyListeners();
  }
}
