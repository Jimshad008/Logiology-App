import 'package:dio/dio.dart';
import '../models/product_model.dart';

abstract class RemoteProductDataSource {
  Future<List<ProductModel>> getAllProducts();
  Future<List<ProductModel>> searchProducts(String query);
  Future<List<String>> getCategories();
}

class RemoteProductDataSourceImpl implements RemoteProductDataSource {
  final Dio dio;
  final String baseUrl = 'https://dummyjson.com/products';

  RemoteProductDataSourceImpl({required this.dio});

  @override
  Future<List<ProductModel>> getAllProducts() async {
    const pageSize = 100;
    final allProducts = <ProductModel>[];
    int skip = 0;

    while (true) {
      try {
        final response = await dio.get(
          baseUrl,
          queryParameters: {'limit': pageSize, 'skip': skip},
        );
        final jsonList = (response.data['products'] as List)
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList();

        allProducts.addAll(jsonList);

        if (jsonList.length < pageSize) break;
        skip += pageSize;
      } on DioException catch (e) {
        throw _mapDioError(e);
      }
    }
    return allProducts;
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final response = await dio.get(
        '$baseUrl/search',
        queryParameters: {'q': query, 'limit': 200},
      );
      return (response.data['products'] as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      final response = await dio.get('$baseUrl/categories');
      final list = response.data as List;
      if (list.isEmpty) return [];
      if (list.first is String) {
        return list.cast<String>();
      }
      return list.map((e) => (e['slug'] ?? e['name']).toString()).toList();
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Exception _mapDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return Exception('Connection timed out. Please check your internet.');
    }
    if (e.type == DioExceptionType.connectionError) {
      return Exception('No internet connection. Please try again.');
    }
    final status = e.response?.statusCode;
    if (status == 404) return Exception('Resource not found.');
    if (status != null && status >= 500) {
      return Exception('Server error ($status). Please try again later.');
    }
    return Exception(e.message ?? 'Unknown network error.');
  }
}
