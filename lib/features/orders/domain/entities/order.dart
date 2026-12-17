import '../../../cart/domain/entities/cart_item.dart';
import 'gift_wrap.dart';
import 'payment_method.dart';

enum OrderStatus {
  pending('Awaiting confirmation'),
  confirmed('Confirmed'),
  delivered('Delivered');

  const OrderStatus(this.label);

  final String label;
}

/// What the customer submits at checkout.
class OrderRequest {
  const OrderRequest({
    required this.items,
    required this.customerName,
    required this.phone,
    required this.city,
    required this.address,
    required this.paymentMethod,
    required this.deliveryFee,
    this.note,
    this.giftWrap = false,
    this.giftMessage,
  });

  final List<CartItem> items;
  final String customerName;
  final String phone;
  final String city;
  final String address;
  final String? note;
  final PaymentMethod paymentMethod;
  final double deliveryFee;
  final bool giftWrap;
  final String? giftMessage;

  double get subtotal => items.fold(0, (sum, i) => sum + i.total);
  double get giftWrapFee => giftWrap ? GiftWrap.fee : 0;
  double get total => subtotal + deliveryFee + giftWrapFee;
}

class Order {
  const Order({
    required this.id,
    required this.request,
    required this.createdAt,
    this.status = OrderStatus.pending,
  });

  final String id;
  final OrderRequest request;
  final DateTime createdAt;
  final OrderStatus status;

  double get total => request.total;
  int get itemCount => request.items.fold(0, (sum, i) => sum + i.quantity);
}
