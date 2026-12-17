import 'package:flutter/foundation.dart';

import '../../domain/entities/delivery.dart';
import '../../domain/entities/gift_wrap.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/usecases/place_order.dart';

class CheckoutController extends ChangeNotifier {
  CheckoutController(this._placeOrder);

  final PlaceOrder _placeOrder;

  String city = Delivery.defaultCity;
  PaymentMethod paymentMethod = PaymentMethod.cashOnDelivery;
  bool giftWrap = false;
  bool isSubmitting = false;
  String? error;

  double get giftWrapFee => giftWrap ? GiftWrap.fee : 0;

  void setGiftWrap(bool value) {
    giftWrap = value;
    notifyListeners();
  }

  void setCity(String value) {
    city = value;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod value) {
    paymentMethod = value;
    notifyListeners();
  }

  /// Returns the created order, or `null` if it failed (see [error]).
  Future<Order?> submit(OrderRequest request) async {
    isSubmitting = true;
    error = null;
    notifyListeners();

    final result = await _placeOrder(request);
    final order = result.when<Order?>(
      ok: (o) => o,
      err: (f) {
        error = f.message;
        return null;
      },
    );

    isSubmitting = false;
    notifyListeners();
    return order;
  }
}
