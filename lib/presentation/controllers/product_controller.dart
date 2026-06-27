import 'package:get/get.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/product_usecases.dart';

enum ProductLoadState { initial, loading, success, error }

class ProductController extends GetxController {
  final GetAllProductsUseCase getAllProductsUseCase;
  final SearchProductsUseCase searchProductsUseCase;
  final GetCategoriesUseCase getCategoriesUseCase;

  ProductController({
    required this.getAllProductsUseCase,
    required this.searchProductsUseCase,
    required this.getCategoriesUseCase,
  });


  final _loadState = ProductLoadState.initial.obs;
  ProductLoadState get loadState => _loadState.value;

  final _errorMessage = ''.obs;
  String get errorMessage => _errorMessage.value;


  final _allProducts = <Product>[];


  final filteredProducts = <Product>[].obs;
  final categories = <String>[].obs;

  final selectedCategory = ''.obs;
  final selectedTag = ''.obs;
  final maxPrice = 0.0.obs;


  final _isSearchActive = false.obs;


  List<String> get availableTags {
    final tags = <String>{};
    for (final p in _allProducts) {
      for (final t in p.tags) {
        tags.add(t.toLowerCase().trim());
      }
    }
    final sorted = tags.toList()..sort();
    return sorted;
  }

  double get maxProductPrice {
    if (_allProducts.isEmpty) return 2000;
    return _allProducts.map((p) => p.price).reduce((a, b) => a > b ? a : b);
  }

  bool get hasActiveFilter =>
      selectedCategory.value.isNotEmpty ||
      selectedTag.value.isNotEmpty ||
      maxPrice.value > 0;

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }


  Future<void> fetchAll({bool forceRefresh = false}) async {
    if (_loadState.value == ProductLoadState.loading) return;
    _loadState.value = ProductLoadState.loading;
    _errorMessage.value = '';

    try {

      final results = await Future.wait([
        getAllProductsUseCase(),
        getCategoriesUseCase(),
      ]);

      _allProducts
        ..clear()
        ..addAll(results[0] as List<Product>);

      categories.assignAll(results[1] as List<String>);

      _loadState.value = ProductLoadState.success;
      applyFilters();
    } catch (e) {
      _loadState.value = ProductLoadState.error;
      _errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    }
  }


  void searchProducts(String query) {
    if (query.trim().isEmpty) {
      _isSearchActive.value = false;
      applyFilters();
      return;
    }

    _isSearchActive.value = true;
    final q = query.toLowerCase().trim();

    final localResults = _allProducts
        .where((p) =>
            p.title.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q) ||
            p.tags.any((t) => t.toLowerCase().contains(q)))
        .toList();

    filteredProducts.assignAll(localResults);
  }



  void applyFilters() {
    _isSearchActive.value = false;
    var result = _allProducts.toList();

    if (selectedCategory.value.isNotEmpty) {
      final cat = selectedCategory.value.toLowerCase().trim();
      result = result.where((p) => p.category.toLowerCase().trim() == cat).toList();
    }

    if (selectedTag.value.isNotEmpty) {
      final tag = selectedTag.value.toLowerCase().trim();
      result = result
          .where((p) => p.tags.map((t) => t.toLowerCase().trim()).contains(tag))
          .toList();
    }

    if (maxPrice.value > 0) {
      result = result.where((p) => p.price <= maxPrice.value).toList();
    }

    filteredProducts.assignAll(result);
  }

  void setCategoryFilter(String category) {
    selectedCategory.value = category;
    applyFilters();
  }

  void setTagFilter(String tag) {
    selectedTag.value = tag;
    applyFilters();
  }

  void setPriceFilter(double price) {
    maxPrice.value = price;
    applyFilters();
  }

  void clearFilters() {
    selectedCategory.value = '';
    selectedTag.value = '';
    maxPrice.value = 0.0;
    applyFilters();
  }
}
