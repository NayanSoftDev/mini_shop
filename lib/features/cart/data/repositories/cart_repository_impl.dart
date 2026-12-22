import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_datasource.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._local);
  final CartLocalDataSource _local;

  @override
  Future<List<CartItem>> getCart() async {
    try {
      return _local.readCart();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveCart(List<CartItem> items) => _local.writeCart(items);

  @override
  Future<void> clearCart() => _local.deleteCart();
}
