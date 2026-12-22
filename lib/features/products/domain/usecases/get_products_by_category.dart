import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductsByCategory {
  const GetProductsByCategory(this._repository);
  final ProductRepository _repository;
  Future<List<Product>> call(String slug, {int skip = 0}) =>
      _repository.getProductsByCategory(slug, skip: skip);
}
