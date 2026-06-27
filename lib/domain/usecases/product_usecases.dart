import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetAllProductsUseCase {
  final ProductRepository repository;
  GetAllProductsUseCase(this.repository);
  Future<List<Product>> call() => repository.getAllProducts();
}

class SearchProductsUseCase {
  final ProductRepository repository;
  SearchProductsUseCase(this.repository);
  Future<List<Product>> call(String query) => repository.searchProducts(query);
}

class GetCategoriesUseCase {
  final ProductRepository repository;
  GetCategoriesUseCase(this.repository);
  Future<List<String>> call() => repository.getCategories();
}
