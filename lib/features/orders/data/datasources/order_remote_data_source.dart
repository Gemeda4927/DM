import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/order.dart';

/// Places orders with the DM Beauty API.
abstract interface class OrderRemoteDataSource {
  Future<Order> place(OrderRequest request);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  const OrderRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<Order> place(OrderRequest request) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.orders,
        data: {
          'items': [
            for (final item in request.items)
              {'productId': item.product.id, 'quantity': item.quantity},
          ],
          'customerName': request.customerName,
          'phone': request.phone,
          'city': request.city,
          'address': request.address,
          if (request.note?.trim().isNotEmpty ?? false) 'note': request.note,
          'paymentMethod': request.paymentMethod.name,
          'giftWrap': request.giftWrap,
          if (request.giftWrap && (request.giftMessage?.isNotEmpty ?? false))
            'giftMessage': request.giftMessage,
        },
      );
      final body = res.data!;
      return Order(
        // The readable number (e.g. DM-12) is what customers see and quote.
        id: body['number'] as String,
        request: request,
        createdAt: DateTime.parse(body['createdAt'] as String).toLocal(),
        status: OrderStatus.values.byName(body['status'] as String),
      );
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
