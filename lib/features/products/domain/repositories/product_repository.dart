import '../entities/category.dart';
import '../entities/product.dart';

abstract interface class ProductRepository {
  Future<List<Product>> getProducts({int skip = 0});
  Future<List<Product>> searchProducts(String query, {int skip = 0});
  Future<List<Category>> getCategories();
  Future<List<Product>> getProductsByCategory(String slug, {int skip = 0});
  Future<Product> getProductDetail(int id);
}
