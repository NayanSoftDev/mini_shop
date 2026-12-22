import '../entities/product.dart';
import '../repositories/product_repository.dart';

class SearchProducts {
  const SearchProducts(this._repository);
  final ProductRepository _repository;
  Future<List<Product>> call(String query, {int skip = 0}) =>
      _repository.searchProducts(query, skip: skip);
}
