import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductDetail {
  const GetProductDetail(this._repository);
  final ProductRepository _repository;
  Future<Product> call(int id) => _repository.getProductDetail(id);
}
