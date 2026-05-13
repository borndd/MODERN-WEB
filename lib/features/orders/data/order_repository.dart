import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/dio_client.dart';
import '../../cart/application/cart_controller.dart';
import 'models/order.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.read(dioProvider));
});

class OrderRepository {
  final Dio dio;
  OrderRepository(this.dio);

  Future<List<OrderSummary>> list({String? status}) async {
    final response = await dio.get('/orders', queryParameters: {
      if (status != null && status.isNotEmpty) 'status': status,
      'per_page': 50,
    });
    final data = response.data['data'] as List<dynamic>;
    return data
        .map((e) => OrderSummary.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<OrderDetail> show(int id) async {
    final response = await dio.get('/orders/$id');
    return OrderDetail.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<int> place({required List<CartLine> lines, String? comment}) async {
    final response = await dio.post('/orders', data: {
      'items': [
        for (final l in lines)
          {'product_id': l.product.id, 'quantity': l.quantity},
      ],
      if (comment != null && comment.isNotEmpty) 'comment': comment,
    });
    return response.data['id'] as int;
  }
}

final ordersListProvider = FutureProvider<List<OrderSummary>>((ref) async {
  final repo = ref.read(orderRepositoryProvider);
  return repo.list();
});

final orderDetailProvider =
    FutureProvider.family<OrderDetail, int>((ref, id) async {
  return ref.read(orderRepositoryProvider).show(id);
});
