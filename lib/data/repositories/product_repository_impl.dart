import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/remote_product_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final RemoteProductDataSource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Product>> getAllProducts() => remoteDataSource.getAllProducts();

  @override
  Future<List<Product>> searchProducts(String query) =>
      remoteDataSource.searchProducts(query);

  @override
  Future<List<String>> getCategories() => remoteDataSource.getCategories();
}
