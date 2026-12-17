import 'package:dm/core/result/result.dart';
import 'package:dm/core/utils/currency.dart';
import 'package:dm/features/cart/presentation/controllers/cart_controller.dart';
import 'package:dm/features/cart/domain/entities/cart_item.dart';
import 'package:dm/features/orders/domain/entities/delivery.dart';
import 'package:dm/features/orders/domain/entities/gift_wrap.dart';
import 'package:dm/features/orders/domain/entities/order.dart';
import 'package:dm/features/orders/domain/entities/payment_method.dart';
import 'package:dm/features/products/domain/entities/product.dart';
import 'package:dm/features/products/domain/entities/product_category.dart';
import 'package:dm/features/products/domain/repositories/product_repository.dart';
import 'package:dm/features/products/domain/usecases/get_products.dart';
import 'package:dm/features/products/presentation/controllers/products_controller.dart';
import 'package:flutter_test/flutter_test.dart';

Product _product(
  int id, {
  double price = 1000,
  ProductCategory category = ProductCategory.hair,
  String name = 'Wig',
  int stock = 5,
}) => Product(
  id: id,
  name: name,
  brand: 'Brand',
  category: category,
  price: price,
  rating: 4.5,
  reviews: 10,
  stock: stock,
  imageUrl: 'https://example.com/$id.jpg',
  description: '',
  details: const [],
);

class _FakeRepo implements ProductRepository {
  _FakeRepo(this.products);

  final List<Product> products;

  @override
  Future<Result<List<Product>>> getProducts() async => Ok(products);

  @override
  Future<Result<Product>> getProduct(int id) async =>
      Ok(products.firstWhere((p) => p.id == id));
}

void main() {
  group('formatEtb', () {
    test('adds thousands separators', () {
      expect(formatEtb(450), 'ETB 450');
      expect(formatEtb(15500), 'ETB 15,500');
      expect(formatEtb(1234567), 'ETB 1,234,567');
    });
  });

  group('CartController', () {
    test('adds, merges and totals items', () {
      final cart = CartController();
      final a = _product(1, price: 650);
      final b = _product(2, price: 1200);

      cart.add(a);
      cart.add(a, quantity: 2);
      cart.add(b);

      expect(cart.count, 4);
      expect(cart.subtotal, 650 * 3 + 1200);
    });

    test('never exceeds stock and removes at zero', () {
      final cart = CartController();
      final p = _product(1, stock: 2);

      cart.add(p, quantity: 10);
      expect(cart.quantityOf(p), 2);

      cart.setQuantity(p, 0);
      expect(cart.isEmpty, isTrue);
    });
  });

  group('Gift wrap', () {
    OrderRequest request({required bool giftWrap}) => OrderRequest(
      items: [CartItem(product: _product(1, price: 2000), quantity: 2)],
      customerName: 'Hana',
      phone: '0911223344',
      city: 'Addis Ababa',
      address: 'Bole',
      paymentMethod: PaymentMethod.cashOnDelivery,
      deliveryFee: 150,
      giftWrap: giftWrap,
    );

    test('adds the gift wrap fee to the order total', () {
      expect(request(giftWrap: false).total, 4000 + 150);
      expect(request(giftWrap: true).total, 4000 + 150 + GiftWrap.fee);
    });
  });

  group('Delivery', () {
    test('Addis is cheaper than regions and free over threshold', () {
      expect(Delivery.feeFor('Addis Ababa', 2000), Delivery.addisFee);
      expect(Delivery.feeFor('Hawassa', 2000), Delivery.regionalFee);
      expect(Delivery.feeFor('Hawassa', 12000), 0);
    });
  });

  group('ProductsController', () {
    test('filters by category and search', () async {
      final controller = ProductsController(
        GetProducts(
          _FakeRepo([
            _product(1, name: 'Lace Wig'),
            _product(2, name: 'Red Lipstick', category: ProductCategory.makeup),
            _product(3, name: 'Braid Hair', category: ProductCategory.braids),
          ]),
        ),
      );
      await controller.load();
      expect(controller.products, hasLength(3));

      controller.selectCategory(ProductCategory.makeup);
      expect(controller.products.single.id, 2);

      controller
        ..selectCategory(null)
        ..search('wig');
      expect(controller.products.single.id, 1);
    });
  });
}
