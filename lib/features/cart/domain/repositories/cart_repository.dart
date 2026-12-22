import '../entities/cart_item.dart';

abstract interface class CartRepository {
  Future<List<CartItem>> getCart();
  Future<void> saveCart(List<CartItem> items);
  Future<void> clearCart();
}
