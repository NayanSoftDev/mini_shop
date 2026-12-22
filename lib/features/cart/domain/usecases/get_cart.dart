import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

class GetCart {
  const GetCart(this._repository);
  final CartRepository _repository;
  Future<List<CartItem>> call() => _repository.getCart();
}
