import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remote);
  final ProductRemoteDataSource _remote;

  @override
  Future<List<Product>> getProducts({int skip = 0}) =>
      _remote.products(skip: skip);

  @override
  Future<List<Product>> searchProducts(String query, {int skip = 0}) =>
      _remote.products(search: query, skip: skip);

  @override
  Future<List<Category>> getCategories() => _remote.categories();

  @override
  Future<List<Product>> getProductsByCategory(String slug, {int skip = 0}) =>
      _remote.products(category: slug, skip: skip);

  @override
  Future<Product> getProductDetail(int id) => _remote.detail(id);
}
