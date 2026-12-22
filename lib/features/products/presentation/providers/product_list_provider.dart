import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/get_products_by_category.dart';
import '../../domain/usecases/search_products.dart';

class ProductListProvider extends ChangeNotifier {
  ProductListProvider({
    required GetProducts getProducts,
    required SearchProducts searchProducts,
    required GetCategories getCategories,
    required GetProductsByCategory getProductsByCategory,
  })  : _getProducts = getProducts,
        _searchProducts = searchProducts,
        _getCategories = getCategories,
        _getProductsByCategory = getProductsByCategory;

  final GetProducts _getProducts;
  final SearchProducts _searchProducts;
  final GetCategories _getCategories;
  final GetProductsByCategory _getProductsByCategory;

  final products = <Product>[];
  List<Category> categories = [];
  bool loading = false, loadingMore = false, noInternet = false;
  String? error, selectedCategory, paginationError;
  String query = '';

  int _skip = 0;
  bool _hasMore = true;
  bool _loadingCategories = false;

  /// Incremented for every fresh load. A response that comes back after a
  /// newer load has started is stale and must be ignored.
  int _requestId = 0;

  /// Fetches one page from the right source: search, category or all.
  Future<List<Product>> _fetch(int skip) {
    if (query.isNotEmpty) return _searchProducts(query, skip: skip);
    final category = selectedCategory;
    if (category != null) return _getProductsByCategory(category, skip: skip);
    return _getProducts(skip: skip);
  }

  Future<void> loadInitial() async {
    final id = ++_requestId;
    loading = true;
    loadingMore = false;
    error = null;
    noInternet = false;
    paginationError = null;
    _skip = 0;
    _hasMore = true;
    products.clear();
    notifyListeners();

    _loadCategories();
    try {
      final page = await _fetch(0);
      if (id != _requestId) return;
      products.addAll(page);
      _skip = page.length;
      _hasMore = page.length == AppConstants.pageSize;
    } catch (e) {
      if (id != _requestId) return;
      error = failureMessage(e);
      noInternet = isNoInternet(e);
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (loading || loadingMore || !_hasMore || error != null || paginationError != null) return;
    await _loadMore();
  }

  /// Retries a failed page only when the user explicitly taps Retry.
  Future<void> retryLoadMore() async {
    if (paginationError == null) return;
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (loading || loadingMore || !_hasMore || error != null) return;
    final id = _requestId;
    loadingMore = true;
    paginationError = null;
    notifyListeners();
    try {
      final next = await _fetch(_skip);
      if (id != _requestId) return;
      products.addAll(next);
      _skip += next.length;
      _hasMore = next.length == AppConstants.pageSize;
    } catch (e) {
      if (id != _requestId) return;
      paginationError = failureMessage(e);
    }
    loadingMore = false;
    notifyListeners();
  }

  Future<void> _loadCategories() async {
    if (categories.isNotEmpty || _loadingCategories) return;
    _loadingCategories = true;
    try {
      categories = await _getCategories();
      notifyListeners();
    } catch (_) {
      // Chips simply stay hidden; the next load tries again.
    } finally {
      _loadingCategories = false;
    }
  }

  /// Searching and filtering by category are mutually exclusive: typing a
  /// query switches the filter back to "All".
  void setQuery(String value) {
    if (value == query) return;
    query = value;
    if (value.isNotEmpty) selectedCategory = null;
    loadInitial();
  }

  void selectCategory(String? value) {
    if (value == selectedCategory && query.isEmpty) return;
    selectedCategory = value;
    query = '';
    loadInitial();
  }

  Future<void> refresh() => loadInitial();
}
