import 'package:flutter/foundation.dart';

import '../../../products/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';

/// App-wide shopping cart (registered as a singleton).
class CartController extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList(growable: false);
  bool get isEmpty => _items.isEmpty;
  int get count => _items.values.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => _items.values.fold(0, (sum, i) => sum + i.total);

  int quantityOf(Product product) => _items[product.id]?.quantity ?? 0;

  void add(Product product, {int quantity = 1}) {
    final current = _items[product.id];
    final next = (current?.quantity ?? 0) + quantity;
    _items[product.id] = CartItem(
      product: product,
      quantity: next.clamp(1, product.stock),
    );
    notifyListeners();
  }

  void setQuantity(Product product, int quantity) {
    if (quantity <= 0) return remove(product);
    final current = _items[product.id];
    if (current == null) return;
    _items[product.id] = current.copyWith(
      quantity: quantity.clamp(1, product.stock),
    );
    notifyListeners();
  }

  void remove(Product product) {
    if (_items.remove(product.id) != null) notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
