import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/dio_client.dart';
import 'models/product.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.read(dioProvider));
});

class ProductRepository {
  final Dio dio;
  ProductRepository(this.dio);

  Future<List<Product>> list({String? search, int? categoryId, int perPage = 50}) async {
    final response = await dio.get('/products', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (categoryId != null) 'category_id': categoryId,
      'per_page': perPage,
    });

    final data = response.data['data'] as List<dynamic>;
    return data
        .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

final productsListProvider =
    FutureProvider.family<List<Product>, String>((ref, search) async {
  final repo = ref.read(productRepositoryProvider);
  return repo.list(search: search);
});

final allProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.read(productRepositoryProvider);
  return repo.list(perPage: 200);
});
